--=============================================================================
-- look — nvim in the terminal look (our own plugin, core tier)
--
-- The shape of the screen, as approved in the loom ("Bring nvim into the
-- terminal look"): tmux says where, the prompt says what is happening in the
-- shell, nvim says what is happening in this file.
--
--   statusline  one line on paper for all splits (laststatus=3): the mode, the
--               file, git, diagnostics, filetype, position     look.statusline
--   buffer row  the open buffer as an ink stamp, the others plain names on
--               the dim strip, a yellow ● when modified; no lines, no ×
--                                                                look.tabline
--   :Bdelete    close a buffer and keep its window              look.buffers
--   splits      no lines; the split you are not in sits back on bg_dim
--   floats      square corners ('winborder'); quiet borders
--
-- Colours are not here. Every group this plugin draws with (Look*, NormalNC,
-- WinSeparator, TabLine*, FloatBorder ...) is set by the colourscheme from the
-- palette's roles (lua/colorscheme/highlights.lua). look.highlights only adds
-- fallback links, so another colourscheme still gives a readable screen.
--
-- Nothing here requires another plugin. gitsigns and diagnostics are read
-- when present (b:gitsigns_head, b:gitsigns_status_dict, vim.diagnostic).
-- Nothing changes inside or outside tmux: nvim never needs to know.
--=============================================================================

local M = {}

local function redraw_status()
    vim.cmd.redrawstatus()
end

local function redraw_tabline()
    vim.cmd.redrawtabline()
end

function M.setup()
    local o = vim.o

    -- One statusline for every split, and the buffer row always shown.
    o.laststatus = 3
    o.showtabline = 2
    o.statusline = "%!v:lua.require'look.statusline'.render()"
    o.tabline = "%!v:lua.require'look.tabline'.render()"

    -- Splits with no lines: the separator is a blank column on bg_dim, like
    -- tmux's gutters. eob hides the ~ after the last line.
    vim.opt.fillchars:append({
        eob = " ",
        vert = " ",
        horiz = " ",
        horizup = " ",
        horizdown = " ",
        vertleft = " ",
        vertright = " ",
        verthoriz = " "
    })

    -- Square corners on every float that does not choose its own border.
    o.winborder = "single"

    -- The line number of the cursor's line stands out (CursorLineNr), in the
    -- split you are in only; the line itself is not painted.
    o.cursorline = true
    o.cursorlineopt = "number"

    require("look.highlights").setup()
    require("look.buffers").setup()

    local group = vim.api.nvim_create_augroup("Look", {clear = true})
    local au = vim.api.nvim_create_autocmd

    -- The statusline is redrawn on most changes by nvim itself; these are the
    -- ones it does not see (or sees late with cmdheight=0).
    au({"ModeChanged", "RecordingEnter", "DiagnosticChanged", "BufModifiedSet"}, {
        group = group,
        callback = redraw_status
    })
    -- reg_recording() is still set while RecordingLeave runs.
    au("RecordingLeave", {
        group = group,
        callback = function()
            vim.schedule(redraw_status)
        end
    })
    au("User", {
        group = group,
        pattern = "GitSignsUpdate",
        callback = redraw_status
    })
    -- The split you are not in sits back: its cursor line number goes quiet.
    -- Only normal windows; floats and plugin windows keep their own setting.
    au({"WinEnter", "BufWinEnter"}, {
        group = group,
        callback = function()
            if vim.api.nvim_win_get_config(0).relative == "" and vim.w.look_cursorline_off then
                vim.wo.cursorline = true
                vim.w.look_cursorline_off = nil
            end
        end
    })
    au("WinLeave", {
        group = group,
        callback = function()
            if vim.api.nvim_win_get_config(0).relative == "" and vim.wo.cursorline
                and vim.wo.cursorlineopt == "number" then
                vim.wo.cursorline = false
                vim.w.look_cursorline_off = true
            end
        end
    })
    au({"BufAdd", "BufDelete", "BufWipeout", "BufModifiedSet", "BufFilePost", "TabNew", "TabClosed"}, {
        group = group,
        callback = function()
            vim.schedule(redraw_tabline)
        end
    })
end

return M
