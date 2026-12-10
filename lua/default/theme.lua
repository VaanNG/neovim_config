--=============================================================================
-- Theme — the manual switch between gruvbox dark and light
--
-- Switching is deliberate, not automatic: kitty, nvim and pi are all switched
-- by hand, so nvim does not try to guess the time of day or read the terminal.
--
--   :Theme          show the active theme
--   :Theme dark     switch to gruvbox_dark
--   :Theme light    switch to gruvbox_light
--   :Theme toggle   switch to the other one
--   <leader>tt      toggle
--
-- The theme at startup is dark, unless NVIM_THEME says otherwise:
--   NVIM_THEME=light nvim
-- which mirrors how NVIM_TIER selects the plugin tier. A toggle lasts for the
-- session only — there is no state file, so what nvim starts with is always
-- explained by the environment.
--=============================================================================

local M = {}

M.schemes = {
    dark = "gruvbox_dark",
    light = "gruvbox_light"
}

--- The mode nvim should start in: NVIM_THEME if it names one, else dark.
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
    return "dark"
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
end

return M
