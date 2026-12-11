-- The look's colours: our theme sets every group from the palette's roles,
-- in both modes; another colourscheme still gets the fallback links.
local look_hl = require("look.highlights")
local palette = require("colorscheme.palette")
look_hl.setup()

local function get(name)
    return vim.api.nvim_get_hl(0, {name = name, link = false})
end

local function hex(n)
    return n and ("#%06x"):format(n) or nil
end

for _, mode in ipairs({"dark", "light"}) do
    local P = palette.get(mode)

    test(mode .. ": every Look group is set by the theme, not a fallback link", function()
        vim.cmd.colorscheme("gruvbox_" .. mode)
        for group in pairs(look_hl.links) do
            local h = vim.api.nvim_get_hl(0, {name = group})
            ok(h.link == nil, group .. " is still a link to " .. tostring(h.link))
            ok(h.fg or h.bg, group .. " has no colour")
        end
    end)

    test(mode .. ": splits with no lines, the inactive one on bg_dim", function()
        vim.cmd.colorscheme("gruvbox_" .. mode)
        eq(P.bg_dim, hex(get("NormalNC").bg), "NormalNC")
        eq(P.bg_dim, hex(get("WinSeparator").fg), "WinSeparator fg")
        eq(P.bg_dim, hex(get("WinSeparator").bg), "WinSeparator bg")
    end)

    test(mode .. ": floats are bg1 cards with quiet bg4 borders", function()
        vim.cmd.colorscheme("gruvbox_" .. mode)
        eq(P.bg1, hex(get("NormalFloat").bg), "NormalFloat")
        eq(P.bg4, hex(get("FloatBorder").fg), "FloatBorder fg")
        eq(P.bg1, hex(get("FloatBorder").bg), "FloatBorder bg")
    end)

    test(mode .. ": the stamps and the strip", function()
        vim.cmd.colorscheme("gruvbox_" .. mode)
        eq({P.bg0, P.fg0}, {hex(get("LookTabSel").fg), hex(get("LookTabSel").bg)}, "LookTabSel")
        eq(P.bg_dim, hex(get("LookTabFill").bg), "LookTabFill")
        eq(P.yellow, hex(get("LookTabModified").fg), "LookTabModified")
        eq(P.accent, hex(get("LookModeInsert").fg), "insert in the accent")
        eq({P.bg0, P.blue}, {hex(get("LookModeVisual").fg), hex(get("LookModeVisual").bg)}, "visual")
        eq({P.bg0, P.yellow}, {hex(get("LookModeCommand").fg), hex(get("LookModeCommand").bg)}, "command")
        eq({P.bg0, P.red}, {hex(get("LookModeReplace").fg), hex(get("LookModeReplace").bg)}, "replace")
        eq({P.bg0, P.fg0}, {hex(get("LookModeTerminal").fg), hex(get("LookModeTerminal").bg)}, "terminal")
        eq(P.orange, hex(get("LookRecording").fg), "recording")
        eq(P.bg0, hex(get("NotifyBackground").bg), "NotifyBackground")
    end)
end

test("another colourscheme: the Look groups fall back to links", function()
    vim.cmd.colorscheme("default")
    eq("TabLineSel", vim.api.nvim_get_hl(0, {name = "LookTabSel"}).link)
    eq("StatusLine", vim.api.nvim_get_hl(0, {name = "LookModeNormal"}).link)
    vim.cmd.colorscheme("gruvbox_dark")
end)
