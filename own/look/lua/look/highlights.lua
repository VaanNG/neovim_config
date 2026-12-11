--=============================================================================
-- look.highlights — the groups the look draws with, and their fallbacks
--
-- Our colourscheme (lua/colorscheme/highlights.lua) sets every group below
-- from the palette's roles. These links are `default = true`, so they apply
-- only when a colourscheme has not set the group: another colourscheme still
-- gives a readable statusline and buffer row.
--=============================================================================

local M = {}

M.links = {
    -- statusline
    LookModeNormal = "StatusLine",
    LookModeInsert = "StatusLine",
    LookModeVisual = "Visual",
    LookModeCommand = "Search",
    LookModeReplace = "ErrorMsg",
    LookModeTerminal = "TabLineSel",
    LookRecording = "WarningMsg",
    LookPath = "StatusLineNC",
    LookFile = "StatusLine",
    LookModified = "WarningMsg",
    LookReadonly = "ErrorMsg",
    LookGitOn = "StatusLineNC",
    LookGitBranch = "StatusLine",
    LookGitAdded = "DiffAdd",
    LookGitChanged = "DiffChange",
    LookGitRemoved = "DiffChange",
    LookError = "DiagnosticError",
    LookWarn = "DiagnosticWarn",
    LookFiletype = "StatusLineNC",
    LookEncoding = "StatusLineNC",
    LookPosition = "StatusLine",
    LookPercent = "StatusLineNC",
    -- buffer row
    LookTabFill = "TabLineFill",
    LookTab = "TabLine",
    LookTabSel = "TabLineSel",
    LookTabModified = "TabLine",
    LookTabMore = "TabLine",
    LookTabPage = "TabLine",
    LookTabPageSel = "TabLineSel"
}

function M.apply()
    for group, target in pairs(M.links) do
        vim.api.nvim_set_hl(0, group, {link = target, default = true})
    end
end

function M.setup()
    M.apply()
    -- :colorscheme clears every group, so add the fallbacks again after it.
    vim.api.nvim_create_autocmd("ColorScheme", {
        group = vim.api.nvim_create_augroup("LookHighlights", {clear = true}),
        callback = M.apply
    })
end

return M
