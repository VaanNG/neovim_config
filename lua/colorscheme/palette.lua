--=============================================================================
-- Palette — role-named colours for the gruvbox dark and light colourschemes
--
-- Every colour is named by what it is for, not what it looks like. Both modes
-- define every role, which is what makes the two colourschemes share one
-- highlight table (lua/colorscheme/highlights.lua): code reads the same by day
-- and by night because the mapping is written once.
--
-- Roles
--   bg_dim   bars and sidebars            fg0  body text
--   bg0      main background              fg1  secondary (labels, operators)
--   bg1      panels, cursor line          fg2  muted (punctuation, status)
--   bg2      selection, popups            fg3  faint (comments, line numbers)
--   bg3      borders, guides
--   bg4      splits and float borders (one step past bg3)
--   red orange yellow green aqua blue purple   accents, readable on bg0
--   accent   the colour that marks the palette (green in both modes)
--   cursorline, selection                 background tints for state
--   red_bg yellow_bg green_bg blue_bg     tints behind coloured text
--   syn_*    syntax roles, mapped identically in both modes
--   ansi0-15 the terminal's 16 colours (:terminal follows them)
--   quote, url   two markup colours the role list does not cover
--
-- The tables below are the fallback, so a machine without the dotfiles still
-- gets the full theme. When the dotfiles' colors folder (~/.dotfiles/look/colors,
-- or ~/.dotfiles/colors before the dotfiles moved it) has a role-named palette it
-- wins; see ROLE_FILES.
--=============================================================================

local M = {}

M.fallback = {
    dark = {
        bg_dim = "#1d2021",
        bg0 = "#282828",
        bg1 = "#3c3836",
        bg2 = "#504945",
        bg3 = "#665c54",
        bg4 = "#7c6f64",

        fg0 = "#ebdbb2",
        fg1 = "#d5c4a1",
        fg2 = "#a89984",
        fg3 = "#928374",

        red = "#fb4934",
        orange = "#fe8019",
        yellow = "#fabd2f",
        green = "#b8bb26",
        aqua = "#8ec07c",
        blue = "#83a598",
        purple = "#d3869b",
        accent = "#b8bb26",

        cursorline = "#32302f",
        selection = "#504945",
        red_bg = "#342e2e",
        yellow_bg = "#4a4029",
        green_bg = "#2e3424",
        blue_bg = "#373c3a",

        syn_comment = "#928374",
        syn_keyword = "#d3869b",
        syn_function = "#83a598",
        syn_string = "#8ec07c",
        syn_number = "#fabd2f",
        syn_type = "#83a598",
        syn_constant = "#fb4934",
        syn_operator = "#fe8019",
        syn_punct = "#a89984",
        syn_variable = "#d5c4a1",

        quote = "#bdae93",
        url = "#076678",

        ansi0 = "#282828",
        ansi1 = "#cc241d",
        ansi2 = "#98971a",
        ansi3 = "#d79921",
        ansi4 = "#458588",
        ansi5 = "#b16286",
        ansi6 = "#689d6a",
        ansi7 = "#a89984",
        ansi8 = "#928374",
        ansi9 = "#fb4934",
        ansi10 = "#b8bb26",
        ansi11 = "#fabd2f",
        ansi12 = "#83a598",
        ansi13 = "#d3869b",
        ansi14 = "#8ec07c",
        ansi15 = "#ebdbb2",
    },

    light = {
        bg_dim = "#f2e5bc",
        bg0 = "#fbf1c7",
        bg1 = "#ebdbb2",
        bg2 = "#d5c4a1",
        bg3 = "#bdae93",
        -- Not the pure mirror of dark's bg4 (#a89984, gruvbox light4): paper needs
        -- a darker line for the same perceived weight. #928374 gives borders a
        -- 3.24:1 contrast here against dark's 3.03:1, where light4 managed 2.45.
        bg4 = "#928374",

        fg0 = "#3c3836",
        fg1 = "#504945",
        fg2 = "#665c54",
        fg3 = "#7c6f64",

        red = "#9d0006",
        orange = "#af3a03",
        yellow = "#8f620a",
        green = "#4b7323",
        aqua = "#3a7354",
        blue = "#076678",
        purple = "#8f3f71",
        accent = "#4b7323",

        cursorline = "#f2e5bc",
        selection = "#d5c4a1",
        red_bg = "#eccaa8",
        yellow_bg = "#eadaa9",
        green_bg = "#dfddad",
        blue_bg = "#d4dbba",

        syn_comment = "#7c6f64",
        syn_keyword = "#8f3f71",
        syn_function = "#076678",
        syn_string = "#3a7354",
        syn_number = "#8f620a",
        syn_type = "#076678",
        syn_constant = "#9d0006",
        syn_operator = "#af3a03",
        syn_punct = "#665c54",
        syn_variable = "#504945",

        quote = "#665c54",
        url = "#3a7354",

        ansi0 = "#fbf1c7",
        ansi1 = "#9d0006",
        ansi2 = "#4b7323",
        ansi3 = "#8f620a",
        ansi4 = "#076678",
        ansi5 = "#8f3f71",
        ansi6 = "#3a7354",
        ansi7 = "#7c6f64",
        ansi8 = "#928374",
        ansi9 = "#cc241d",
        ansi10 = "#98971a",
        ansi11 = "#d79921",
        ansi12 = "#458588",
        ansi13 = "#b16286",
        ansi14 = "#689d6a",
        ansi15 = "#3c3836",
    },
}

-----------------------------------------------------------------------------
-- Shared palettes in ~/.dotfiles/look/colors (or the old ~/.dotfiles/colors)
-----------------------------------------------------------------------------
-- Role-named files, once the dotfiles repo has them. Set these to the real
-- names and nothing else here has to change.
M.ROLE_FILES = {
    dark = nil, -- e.g. "dark" or "gruvbox-dark-roles"
    light = nil, -- e.g. "light"
}

-- The existing shared file, which uses the official gruvbox colour names.
-- Dark has read this since 2026-09-26; keep doing so until a role file exists.
M.LEGACY_FILES = {
    dark = "gruvbox-dark",
}

-- role -> official gruvbox name in the legacy file. The legacy file's light
-- names sit one step off the names this config used, which is why fg0 is
-- light1 and not light0.
local LEGACY_MAP = {
    bg_dim = "dark0_hard",
    bg0 = "dark0",
    bg1 = "dark1",
    bg2 = "dark2",
    bg3 = "dark3",
    bg4 = "dark4",
    fg0 = "light1",
    fg1 = "light2",
    fg2 = "light4",
    fg3 = "gray",
    red = "red",
    orange = "orange",
    yellow = "yellow",
    green = "green",
    aqua = "aqua",
    blue = "blue",
    purple = "purple",
    accent = "green",
    cursorline = "dark0_soft",
    selection = "dark2",
    syn_comment = "gray",
    syn_keyword = "purple",
    syn_function = "blue",
    syn_string = "aqua",
    syn_number = "yellow",
    syn_type = "blue",
    syn_constant = "red",
    syn_operator = "orange",
    syn_punct = "light4",
    syn_variable = "light2",
    quote = "light3",
    url = "faded_blue",
    ansi0 = "dark0",
    ansi1 = "neutral_red",
    ansi2 = "neutral_green",
    ansi3 = "neutral_yellow",
    ansi4 = "neutral_blue",
    ansi5 = "neutral_purple",
    ansi6 = "neutral_aqua",
    ansi7 = "light4",
    ansi8 = "gray",
    ansi9 = "red",
    ansi10 = "green",
    ansi11 = "yellow",
    ansi12 = "blue",
    ansi13 = "purple",
    ansi14 = "aqua",
    ansi15 = "light1",
}

-- Where the dotfiles keep their palettes: look/colors since the dotfiles were
-- organised into projects (2026-12-13), colors before. Each file is looked
-- for in both, newest first, so a machine that has not pulled the move yet,
-- or one halfway through it, still finds its palettes. $DOTFILES moves both.
local COLORS_DIRS = {"/look/colors/", "/colors/"}

--- The path of a palette file in the dotfiles, or nil if neither has it.
local function shared_file(name)
    local root = vim.env.DOTFILES or vim.fn.expand("~/.dotfiles")
    for _, dir in ipairs(COLORS_DIRS) do
        local path = root .. dir .. name
        if vim.fn.filereadable(path) == 1 then
            return path
        end
    end
    return nil
end

-- Parse a `name=#hex` file, ignoring comments and blank lines.
local function read_pairs(path)
    if not path or vim.fn.filereadable(path) ~= 1 then
        return nil
    end
    local out = {}
    for _, line in ipairs(vim.fn.readfile(path)) do
        local name, hex = line:match("^%s*([%w_]+)%s*=%s*(#%x+)%s*$")
        if name then
            out[name] = hex
        end
    end
    return out
end

--- The palette for a mode: the shared file if there is one, else the fallback.
--- Unknown roles in a shared file are ignored; missing ones keep the fallback,
--- so a partial shared file can never produce a half-applied theme.
--- @param mode string "dark" or "light"
function M.get(mode)
    local base = M.fallback[mode]
    if not base then
        error("colorscheme/palette: unknown mode " .. tostring(mode))
    end

    local p = vim.deepcopy(base)

    local role_file = M.ROLE_FILES[mode]
    local shared = role_file and read_pairs(shared_file(role_file))
    if shared then
        for role in pairs(p) do
            p[role] = shared[role] or p[role]
        end
        return p
    end

    local legacy_file = M.LEGACY_FILES[mode]
    local legacy = legacy_file and read_pairs(shared_file(legacy_file))
    if legacy then
        for role in pairs(p) do
            local official = LEGACY_MAP[role]
            p[role] = (official and legacy[official]) or p[role]
        end
    end

    return p
end

return M
