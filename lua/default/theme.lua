--=============================================================================
-- Theme — gruvbox dark and light, following the dotfiles `theme` command
--
-- The `theme dark|light` command in the dotfiles writes the mode to
-- ~/.local/state/theme (a missing file means dark) and reloads kitty and
-- Termux. nvim follows that file, so one `theme light` in a shell switches
-- every open nvim at once.
--
--   Startup mode:  NVIM_THEME if set (NVIM_THEME=light nvim), else the state
--                  file, else dark.
--   While running: any change to the state file is applied. NVIM_THEME only
--                  chooses the starting mode; it does not pin the session.
--
-- By hand, for the current session only (nothing is written to the state
-- file, so kitty and other nvims are not affected; the next `theme` command
-- takes over again):
--
--   :Theme          show the active theme
--   :Theme dark     switch to gruvbox_dark
--   :Theme light    switch to gruvbox_light
--   :Theme toggle   switch to the other one
--   <leader>tt      toggle
--=============================================================================

local M = {}

M.schemes = {
    dark = "gruvbox_dark",
    light = "gruvbox_light"
}

local function state_file()
    return vim.fs.joinpath(vim.env.HOME or "", ".local", "state", "theme")
end

--- The mode in the dotfiles state file, or nil if it is missing or unreadable.
--- A missing file means dark to `theme`, so M.initial() falls back to dark.
function M.from_state()
    local f = io.open(state_file(), "r")
    if not f then
        return nil
    end
    local text = f:read("*l") or ""
    f:close()
    local mode = vim.trim(text):lower()
    return M.schemes[mode] and mode or nil
end

--- The mode nvim should start in: NVIM_THEME, else the state file, else dark.
function M.initial()
    local env = (vim.env.NVIM_THEME or ""):lower()
    if M.schemes[env] then
        return env
    end
    if env ~= "" then
        vim.notify(
            ("NVIM_THEME=%s is not 'dark' or 'light'; starting dark"):format(env),
            vim.log.levels.WARN
        )
    end
    return M.from_state() or "dark"
end

--- The active mode, read from the loaded colourscheme rather than tracked
--- separately, so :colorscheme by hand can never put the two out of step.
function M.current()
    if vim.g.colors_name == M.schemes.light then
        return "light"
    end
    return "dark"
end

--- @param mode string "dark", "light" or "toggle"
function M.set(mode)
    if mode == "toggle" then
        mode = M.current() == "dark" and "light" or "dark"
    end

    local scheme = M.schemes[mode]
    if not scheme then
        vim.notify("Theme: expected dark, light or toggle", vim.log.levels.ERROR)
        return
    end

    vim.cmd.colorscheme(scheme)
end

local watcher, timer

--- Apply the state file whenever it changes. The directory is watched, not the
--- file, so a rewrite by rename is still seen. Events are debounced: a
--- truncate-and-write can fire twice, and the first may see an empty file.
local function watch_state()
    local path = state_file()
    local dir, name = vim.fs.dirname(path), vim.fs.basename(path)
    if vim.fn.isdirectory(dir) == 0 then
        return
    end

    watcher = vim.uv.new_fs_event()
    timer = vim.uv.new_timer()
    if not (watcher and timer) then
        return
    end

    local function apply()
        local mode = M.from_state() or "dark"
        if mode ~= M.current() then
            M.set(mode)
        end
    end

    local ok = watcher:start(dir, {}, function(err, filename)
        if err or (filename and filename ~= name) then
            return
        end
        timer:stop()
        timer:start(50, 0, vim.schedule_wrap(apply))
    end)
    if not ok then
        return
    end

    vim.api.nvim_create_autocmd("VimLeavePre", {
        group = vim.api.nvim_create_augroup("ThemeStateWatcher", {clear = true}),
        callback = function()
            timer:stop()
            watcher:stop()
        end
    })
end

function M.setup()
    vim.api.nvim_create_user_command(
        "Theme",
        function(args)
            if args.args == "" then
                vim.notify("Theme: " .. M.current() .. " (" .. tostring(vim.g.colors_name) .. ")")
                return
            end
            M.set(args.args)
        end,
        {
            nargs = "?",
            desc = "Switch between the dark and light theme",
            complete = function(lead)
                return vim.tbl_filter(
                    function(c)
                        return c:find(lead, 1, true) == 1
                    end,
                    {"dark", "light", "toggle"}
                )
            end
        }
    )

    vim.keymap.set(
        "n",
        "<leader>tt",
        function()
            M.set("toggle")
        end,
        {noremap = true, silent = true, desc = "Toggle dark/light theme"}
    )

    M.set(M.initial())
    watch_state()
end

return M
