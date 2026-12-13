--=============================================================================
-- Gruvbox Dark — Neovim Colourscheme
-- Warm earthy tones on a deep brown background with vibrant earthy accents.
-- Based on Gruvbox Dark (Medium Contrast).
--
-- The colours live in lua/colorscheme/palette.lua (role-named, read from
-- ~/.dotfiles/look/colors when present) and the highlight mapping in
-- lua/colorscheme/highlights.lua, shared with gruvbox_light.
--
-- Options (set before loading the colourscheme):
--   vim.g.gruvbox_transparent = 0   -- solid background (default: transparent)
--=============================================================================

local palette = require("colorscheme.palette")
local highlights = require("colorscheme.highlights")

highlights.apply(
    palette.get("dark"),
    {
        name = "gruvbox_dark",
        background = "dark",
        transparent = highlights.transparent()
    }
)
