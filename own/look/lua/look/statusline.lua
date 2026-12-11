--=============================================================================
-- look.statusline — one line on paper for every split (laststatus=3)
--
--   left   the mode · path/file ● ⊘ · on branch +3 ~2 -1
--   right  ✗ 1  ! 2  filetype  [encoding]  line:col  %
--
-- The mode, with tmux's meanings: normal is muted text and insert is text in
-- the accent (resting states, so no block); visual is a blue stamp (selecting,
-- as tmux's copy mode), command a yellow stamp (waiting for input, as tmux's
-- prefix), replace a red stamp (overwriting), terminal an ink stamp. A macro
-- being recorded shows as an orange ● rec @q, like a tmux window that rang.
--
-- Colours as the prompt: the path faint and the file bold; ● yellow (changed),
-- ⊘ red (read-only); "on" faint and the branch muted; + green, ~ and - yellow.
-- Errors and warnings appear only when there are some. The encoding appears
-- only when it is not utf-8 or not unix. Under 80 columns (the closed Fold)
-- the directory, git counts and filetype go.
--
-- state() reads nvim; build(state) is a pure function from that table to a
-- statusline string, so the tests can feed it any state.
--=============================================================================

local M = {}

-- mode() first letters -> label and group. Stamps carry their own padding.
M.modes = {
    n = {"NORMAL", "LookModeNormal"},
    i = {"INSERT", "LookModeInsert"},
    v = {"VISUAL", "LookModeVisual"},
    V = {"V-LINE", "LookModeVisual"},
    ["\22"] = {"V-BLOCK", "LookModeVisual"},
    s = {"SELECT", "LookModeVisual"},
    S = {"S-LINE", "LookModeVisual"},
    ["\19"] = {"S-BLOCK", "LookModeVisual"},
    R = {"REPLACE", "LookModeReplace"},
    c = {"COMMAND", "LookModeCommand"},
    r = {"PROMPT", "LookModeCommand"},
    ["!"] = {"SHELL", "LookModeTerminal"},
    t = {"TERMINAL", "LookModeTerminal"}
}

-- Plugin buffers that have no file to show: the statusline gives the mode and
-- a name for what is open.
M.special = {
    alpha = "",
    dashboard = "",
    lazy = "lazy",
    mason = "mason",
    NeogitStatus = "neogit",
    fzf = "fzf",
    TelescopePrompt = "telescope",
    ["noice"] = "noice"
}

local function esc(s)
    return (s:gsub("%%", "%%%%"))
end

local function hl(group, text)
    return "%#" .. group .. "#" .. text
end

--- Everything the statusline shows, read from nvim.
function M.state()
    local buf = vim.api.nvim_get_current_buf()
    local bo = vim.bo[buf]
    local git = vim.b[buf].gitsigns_status_dict or {}
    local counts = {}
    if vim.diagnostic and vim.diagnostic.count then
        counts = vim.diagnostic.count(buf) or {}
    end
    local name = vim.api.nvim_buf_get_name(buf)
    if bo.filetype == "oil" then
        local ok, oil = pcall(require, "oil")
        name = (ok and oil.get_current_dir(buf)) or name:gsub("^oil://", "")
    end
    return {
        mode = vim.api.nvim_get_mode().mode,
        recording = vim.fn.reg_recording(),
        name = name,
        cwd = vim.fn.getcwd(),
        home = vim.env.HOME,
        buftype = bo.buftype,
        filetype = bo.filetype,
        modified = bo.modified,
        readonly = bo.readonly or not bo.modifiable,
        fileencoding = bo.fileencoding,
        fileformat = bo.fileformat,
        branch = vim.b[buf].gitsigns_head or git.head,
        added = git.added,
        changed = git.changed,
        removed = git.removed,
        errors = counts[vim.diagnostic.severity.ERROR] or 0,
        warnings = counts[vim.diagnostic.severity.WARN] or 0,
        columns = vim.o.columns
    }
end

--- The mode segment: label and group for a mode() string.
function M.mode(mode)
    local m = M.modes[mode:sub(1, 1)] or M.modes.n
    -- normal in a terminal buffer (nt) is normal
    return m[1], m[2]
end

--- Split a buffer name into the directory (relative to cwd, or ~) and the
--- file name.
function M.path(s)
    local name = s.name or ""
    if name == "" then
        return "", "[No Name]"
    end
    if s.buftype == "terminal" then
        -- term://~/dir//1234:/usr/bin/fish -> fish
        return "", vim.fs.basename(name:match(":([^:]*)$") or name)
    end
    if s.buftype == "help" then
        return "", vim.fs.basename(name)
    end
    local is_dir = name:sub(-1) == "/"
    name = name:gsub("/$", "")
    local rel = name
    local cwd = s.cwd and s.cwd:gsub("/$", "")
    if cwd and cwd ~= "" and rel:sub(1, #cwd + 1) == cwd .. "/" then
        rel = rel:sub(#cwd + 2)
    elseif s.home and rel:sub(1, #s.home + 1) == s.home .. "/" then
        rel = "~/" .. rel:sub(#s.home + 2)
    end
    local dir, file = rel:match("^(.*/)([^/]+)$")
    if not dir then
        dir, file = "", rel
    end
    if is_dir then
        file = file .. "/"
    end
    return dir, file
end

--- The statusline for a state table.
function M.build(s)
    local narrow = (s.columns or 80) < 80
    local left, right = {}, {}

    local label, group = M.mode(s.mode or "n")
    left[#left + 1] = hl(group, " " .. label .. " ")
    if s.recording and s.recording ~= "" then
        left[#left + 1] = hl("LookRecording", " ● rec @" .. s.recording .. " ")
    end

    local special = M.special[s.filetype or ""]
    if special then
        if special ~= "" then
            left[#left + 1] = hl("LookFile", " " .. special)
        end
        return table.concat(left) .. hl("StatusLine", "%=")
    end

    -- the file
    local dir, file = M.path(s)
    left[#left + 1] = hl("StatusLine", " %<")
    if dir ~= "" and not narrow then
        left[#left + 1] = hl("LookPath", esc(dir))
    end
    left[#left + 1] = hl("LookFile", esc(file))
    if s.modified then
        left[#left + 1] = hl("LookModified", " ●")
    end
    if s.readonly and s.buftype ~= "terminal" and s.buftype ~= "help" then
        left[#left + 1] = hl("LookReadonly", " ⊘")
    end

    -- git, in the prompt's words and colours
    if s.branch and s.branch ~= "" then
        left[#left + 1] = hl("LookGitOn", "  on ") .. hl("LookGitBranch", esc(s.branch))
        if not narrow then
            local counts = {}
            if (s.added or 0) > 0 then
                counts[#counts + 1] = hl("LookGitAdded", "+" .. s.added)
            end
            if (s.changed or 0) > 0 then
                counts[#counts + 1] = hl("LookGitChanged", "~" .. s.changed)
            end
            if (s.removed or 0) > 0 then
                counts[#counts + 1] = hl("LookGitRemoved", "-" .. s.removed)
            end
            if #counts > 0 then
                left[#left + 1] = hl("StatusLine", " ") .. table.concat(counts, hl("StatusLine", " "))
            end
        end
    end

    -- diagnostics, only when there are some
    if (s.errors or 0) > 0 then
        right[#right + 1] = hl("LookError", "✗ " .. s.errors)
    end
    if (s.warnings or 0) > 0 then
        right[#right + 1] = hl("LookWarn", "! " .. s.warnings)
    end
    if not narrow and s.filetype and s.filetype ~= "" then
        right[#right + 1] = hl("LookFiletype", esc(s.filetype))
    end
    local enc = s.fileencoding or ""
    local odd = {}
    if enc ~= "" and enc ~= "utf-8" then
        odd[#odd + 1] = enc
    end
    if s.fileformat and s.fileformat ~= "" and s.fileformat ~= "unix" then
        odd[#odd + 1] = s.fileformat
    end
    if #odd > 0 then
        right[#right + 1] = hl("LookEncoding", table.concat(odd, " "))
    end
    right[#right + 1] = hl("LookPosition", "%l:%c") .. hl("StatusLine", " ") .. hl("LookPercent", "%p%%")

    return table.concat(left) .. hl("StatusLine", "%=") .. table.concat(right, hl("StatusLine", "  ")) ..
        hl("StatusLine", " ")
end

function M.render()
    local ok, out = pcall(function()
        return M.build(M.state())
    end)
    if ok then
        return out
    end
    -- never let a statusline error take the screen over
    return " " .. esc(tostring(out))
end

return M
