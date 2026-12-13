--=============================================================================
-- Gruvbox Light — Neovim Colourscheme
-- Gruvbox's paper background with the darker half of the palette for text, so
-- it stays easy on the eyes in daylight. Green is the accent in both modes.
--
-- The colours live in lua/colorscheme/palette.lua (role-named, read from
-- ~/.dotfiles/look/colors when present) and the highlight mapping in
-- lua/colorscheme/highlights.lua, shared with gruvbox_dark — the syntax
-- mapping is therefore the same by day and by night.
--
-- Options (set before loading the colourscheme):
--   vim.g.gruvbox_transparent = 0   -- solid background (default: transparent)
--=============================================================================

local palette = require("colorscheme.palette")
local highlights = require("colorscheme.highlights")

highlights.apply(
    palette.get("light"),
    {
        name = "gruvbox_light",
        background = "light",
        transparent = highlights.transparent()
    }
)
