--=============================================================================
-- Highlights — the one highlight table, shared by gruvbox dark and light
--
-- Written entirely against the roles in lua/colorscheme/palette.lua. Because
-- both palettes define every role, the syntax mapping is identical in both
-- modes by construction: there is no second table to keep in step.
--
-- `opts.bg` and `opts.float_bg` are passed in so the colourscheme files can
-- honour transparency.
--=============================================================================

local M = {}

--- Transparency is on unless switched off. One flag for both modes;
--- g:gruvbox_dark_transparent still works for configs that set it.
function M.transparent()
    local v = vim.g.gruvbox_transparent
    if v == nil then
        v = vim.g.gruvbox_dark_transparent
    end
    return v ~= 0 and v ~= false
end

--- Mix two #rrggbb colours: `t` is the share of `a` (1 is all a, 0 is all b).
--- Used where a group should be a quieter version of a palette colour.
local function blend(a, b, t)
    local function ch(hex, i)
        return tonumber(hex:sub(i, i + 1), 16)
    end
    local out = "#"
    for _, i in ipairs({2, 4, 6}) do
        out = out .. string.format("%02x", math.floor(ch(a, i) * t + ch(b, i) * (1 - t) + 0.5))
    end
    return out
end

--- Build the highlight table for a palette.
--- @param P table role -> hex, from palette.get()
--- @param opts table { bg = string, float_bg = string }
local function build(P, opts)
    local bg = opts.bg
    local float_bg = opts.float_bg

    local groups = {
        -------------------------------------------------------------------------
        -- General UI
        -------------------------------------------------------------------------
        Normal        = { fg = P.fg0, bg = bg },
        EndOfBuffer   = { fg = P.bg0, bg = bg },
        NonText       = { fg = P.bg2, bg = bg },
        ColorColumn   = { bg = P.bg1 },
        Conceal       = { fg = P.bg3 },
        Cursor        = { fg = P.bg0, bg = P.fg0 },
        lCursor       = { fg = P.bg0, bg = P.fg0 },
        CursorIM      = { fg = P.bg0, bg = P.fg0 },
        CursorColumn  = { bg = P.cursorline },
        CursorLine    = { bg = P.cursorline },
        -- The cursor's line number in body text, bold; 'cursorlineopt' is
        -- "number", so the line itself is not painted (the terminal look).
        CursorLineNr  = { fg = P.fg0, bold = true },
        LineNr        = { fg = P.bg3 },
        SignColumn    = { bg = bg },
        FoldColumn    = { fg = P.fg3 },
        Folded        = { fg = P.fg3, bg = P.bg1 },
        -- The terminal look: splits have no lines. The split you are not in
        -- sits back on bg_dim, as tmux's inactive panes, and so does the blank
        -- separator column (fillchars), as tmux's gutters.
        NormalNC      = { fg = P.fg0, bg = P.bg_dim },
        VertSplit     = { fg = P.bg_dim, bg = P.bg_dim },
        WinSeparator  = { fg = P.bg_dim, bg = P.bg_dim },
        -- One statusline on paper, no fill: inside tmux the only bar is tmux's.
        StatusLine    = { fg = P.fg0, bg = bg },
        StatusLineNC  = { fg = P.fg2, bg = bg },
        WinBar        = { fg = P.fg1, bg = bg },
        WinBarNC      = { fg = P.bg3, bg = bg },
        -- The buffer row: names on the dim strip, the open one an ink stamp.
        TabLine       = { fg = P.fg1, bg = P.bg_dim },
        TabLineFill   = { fg = P.fg1, bg = P.bg_dim },
        TabLineSel    = { fg = P.bg0, bg = P.fg0, bold = true },
        Pmenu         = { fg = P.fg1, bg = P.bg1 },
        PmenuSel      = { fg = P.fg0, bg = P.selection, bold = true },
        PmenuSbar     = { bg = P.bg2 },
        PmenuThumb    = { bg = P.bg4 },
        PmenuKind     = { fg = P.purple, bg = P.bg1 },
        PmenuKindSel  = { fg = P.purple, bg = P.selection, bold = true },
        -- The source tag in the completion menu ([LSP], [buf]): quiet, but text,
        -- so it uses the faint text colour rather than a border tint (was 1.3 to 1.6:1).
        PmenuExtra    = { fg = P.fg3, bg = P.bg1 },
        PmenuExtraSel = { fg = P.fg2, bg = P.selection },
        -- Text that is not code but is meant to be read: inlay hints, code lens,
        -- ghost-text completion. These fell back to NonText (a guide tint, 1.5:1).
        LspInlayHint          = { fg = P.fg3, italic = true },
        LspCodeLens           = { fg = P.fg3 },
        LspCodeLensSeparator  = { fg = P.fg3 },
        ComplHint             = { fg = P.fg3, italic = true },
        NormalFloat   = { fg = P.fg0, bg = float_bg },
        FloatBorder   = { fg = P.bg4, bg = float_bg },
        FloatTitle    = { fg = P.orange, bg = float_bg, bold = true },
        Visual        = { bg = P.selection },
        VisualNOS     = { bg = P.selection },
        Search        = { fg = P.bg0, bg = P.yellow },
        IncSearch     = { fg = P.bg0, bg = P.orange },
        CurSearch     = { link = "IncSearch" },
        Substitute    = { fg = P.bg0, bg = P.yellow },
        MatchParen    = { bg = P.selection, bold = true },
        Directory     = { fg = P.blue },
        Title         = { fg = P.accent, bold = true },
        ErrorMsg      = { fg = P.red, bold = true },
        WarningMsg    = { fg = P.orange },
        ModeMsg       = { fg = P.fg2 },
        MoreMsg       = { fg = P.blue },
        Question      = { fg = P.aqua },
        MsgArea       = { fg = P.fg0, bg = bg },
        MsgSeparator  = { fg = P.bg4, bg = bg },
        WildMenu      = { fg = P.fg0, bg = P.selection },
        SpellBad      = { sp = P.red, undercurl = true },
        SpellCap      = { sp = P.yellow, undercurl = true },
        SpellLocal    = { sp = P.blue, undercurl = true },
        SpellRare     = { sp = P.purple, undercurl = true },
        SpecialKey    = { fg = P.bg3 },
        Whitespace    = { fg = P.bg2 },
        QuickFixLine  = { bg = P.bg1, bold = true },

        -------------------------------------------------------------------------
        -- Diff
        -------------------------------------------------------------------------
        DiffAdd       = { fg = P.green, bg = P.bg1 },
        DiffChange    = { fg = P.yellow, bg = P.bg1 },
        DiffDelete    = { fg = P.red, bg = P.bg1 },
        DiffText      = { fg = P.blue, bg = P.bg1, bold = true },
        diffAdded     = { fg = P.green },
        diffRemoved   = { fg = P.red },
        diffChanged   = { fg = P.yellow },
        diffOldFile   = { fg = P.red },
        diffNewFile   = { fg = P.green },
        diffFile      = { fg = P.blue },
        diffLine      = { fg = P.fg3 },

        -------------------------------------------------------------------------
        -- Syntax: General
        -------------------------------------------------------------------------
        Comment       = { fg = P.syn_comment, italic = true },
        Constant      = { fg = P.syn_constant },
        String        = { fg = P.syn_string },
        Character     = { fg = P.syn_string },
        Number        = { fg = P.syn_number },
        Boolean       = { fg = P.syn_number, bold = true },
        Float         = { fg = P.syn_number },
        Identifier    = { fg = P.syn_variable },
        Function      = { fg = P.syn_function, bold = true },
        Statement     = { fg = P.syn_keyword },
        Conditional   = { fg = P.syn_keyword },
        Repeat        = { fg = P.syn_keyword },
        Label         = { fg = P.yellow },
        Operator      = { fg = P.syn_operator, bold = true },
        Keyword       = { fg = P.syn_keyword },
        Exception     = { fg = P.syn_keyword },
        PreProc       = { fg = P.blue },
        Include       = { fg = P.blue },
        Define        = { fg = P.blue },
        Macro         = { fg = P.blue },
        PreCondit     = { fg = P.blue },
        Type          = { fg = P.syn_type, bold = true },
        StorageClass  = { fg = P.orange, bold = true },
        Structure     = { fg = P.orange, bold = true },
        Typedef       = { fg = P.aqua, bold = true },
        Special       = { fg = P.blue },
        SpecialChar   = { fg = P.purple },
        Tag           = { fg = P.green },
        Delimiter     = { fg = P.syn_punct },
        SpecialComment = { fg = P.syn_comment, italic = true, bold = true },
        Debug         = { fg = P.red },
        Underlined    = { fg = P.blue, underline = true },
        Ignore        = { fg = P.bg3 },
        Error         = { fg = P.red, bold = true },
        Todo          = { fg = P.purple, bold = true, italic = true },

        -------------------------------------------------------------------------
        -- LSP / Diagnostics
        -------------------------------------------------------------------------
        DiagnosticError = { fg = P.red },
        DiagnosticWarn  = { fg = P.yellow },
        DiagnosticInfo  = { fg = P.blue },
        DiagnosticHint  = { fg = P.aqua },
        DiagnosticOk    = { fg = P.green },
        DiagnosticUnderlineError = { sp = P.red, undercurl = true },
        DiagnosticUnderlineWarn  = { sp = P.yellow, undercurl = true },
        DiagnosticUnderlineInfo  = { sp = P.blue, undercurl = true },
        DiagnosticUnderlineHint  = { sp = P.aqua, undercurl = true },
        -- On the tints of their colour (the terminal look's sheets).
        DiagnosticVirtualTextError = { fg = P.red, bg = P.red_bg },
        DiagnosticVirtualTextWarn  = { fg = P.yellow, bg = P.yellow_bg },
        DiagnosticVirtualTextInfo  = { fg = P.blue, bg = P.blue_bg },
        DiagnosticVirtualTextHint  = { fg = P.aqua, bg = P.green_bg },
        DiagnosticFloatingError = { fg = P.red },
        DiagnosticFloatingWarn  = { fg = P.yellow },
        DiagnosticFloatingInfo  = { fg = P.blue },
        DiagnosticFloatingHint  = { fg = P.aqua },
        DiagnosticSignError = { fg = P.red },
        DiagnosticSignWarn  = { fg = P.yellow },
        DiagnosticSignInfo  = { fg = P.blue },
        DiagnosticSignHint  = { fg = P.aqua },
        LspReferenceText  = { bg = P.bg1 },
        LspReferenceRead  = { bg = P.bg1 },
        LspReferenceWrite = { bg = P.bg1 },

        -------------------------------------------------------------------------
        -- Treesitter (@ groups)
        -------------------------------------------------------------------------
        ["@annotation"]            = { fg = P.yellow },
        ["@attribute"]             = { fg = P.yellow },
        ["@boolean"]               = { fg = P.syn_number, bold = true },
        ["@character"]             = { fg = P.syn_string },
        ["@character.special"]     = { fg = P.purple },
        ["@comment"]               = { fg = P.syn_comment, italic = true },
        ["@comment.documentation"] = { fg = P.syn_comment, italic = true },
        ["@comment.error"]         = { fg = P.red, bold = true },
        ["@comment.note"]          = { fg = P.aqua, bold = true },
        ["@comment.todo"]          = { fg = P.purple, bold = true, italic = true },
        ["@comment.warning"]       = { fg = P.yellow, bold = true },
        ["@constant"]              = { fg = P.syn_constant },
        ["@constant.builtin"]      = { fg = P.blue, bold = true },
        ["@constant.macro"]        = { fg = P.blue, bold = true },
        ["@constructor"]           = { fg = P.yellow },
        ["@diff.plus"]             = { fg = P.green },
        ["@diff.minus"]            = { fg = P.red },
        ["@diff.delta"]            = { fg = P.yellow },
        ["@function"]              = { fg = P.syn_function, bold = true },
        ["@function.builtin"]      = { fg = P.aqua, bold = true },
        ["@function.call"]         = { fg = P.syn_function, bold = true },
        ["@function.macro"]        = { fg = P.red, bold = true },
        ["@function.method"]       = { fg = P.syn_function, bold = true },
        ["@function.method.call"]  = { fg = P.syn_function, bold = true },
        ["@keyword"]               = { fg = P.syn_keyword },
        ["@keyword.conditional"]   = { fg = P.syn_keyword },
        ["@keyword.coroutine"]     = { fg = P.syn_keyword },
        ["@keyword.debug"]         = { fg = P.syn_keyword },
        ["@keyword.directive"]     = { fg = P.blue },
        ["@keyword.exception"]     = { fg = P.syn_keyword },
        ["@keyword.function"]      = { fg = P.syn_keyword, bold = true },
        ["@keyword.import"]        = { fg = P.blue },
        ["@keyword.operator"]      = { fg = P.syn_keyword },
        ["@keyword.repeat"]        = { fg = P.syn_keyword },
        ["@keyword.return"]        = { fg = P.syn_keyword },
        ["@keyword.type"]          = { fg = P.syn_keyword },
        ["@label"]                 = { fg = P.yellow },
        ["@lsp.type.class"]        = { link = "@type" },
        ["@lsp.type.comment"]      = { link = "@comment" },
        ["@lsp.type.decorator"]    = { link = "@attribute" },
        ["@lsp.type.enum"]         = { link = "@type" },
        ["@lsp.type.enumMember"]   = { link = "@constant" },
        ["@lsp.type.function"]     = { link = "@function" },
        ["@lsp.type.interface"]    = { link = "@type" },
        ["@lsp.type.macro"]        = { link = "@function.macro" },
        ["@lsp.type.method"]       = { link = "@function.method" },
        ["@lsp.type.namespace"]    = { link = "@module" },
        ["@lsp.type.parameter"]    = { link = "@variable.parameter" },
        ["@lsp.type.property"]     = { link = "@property" },
        ["@lsp.type.struct"]       = { link = "@type" },
        ["@lsp.type.type"]         = { link = "@type" },
        ["@lsp.type.typeParameter"] = { link = "@type" },
        ["@lsp.type.variable"]     = { link = "@variable" },
        ["@markup.bold"]           = { bold = true },
        ["@markup.heading"]        = { fg = P.orange, bold = true },
        ["@markup.italic"]         = { italic = true },
        ["@markup.link"]           = { fg = P.blue, underline = true },
        ["@markup.link.label"]     = { fg = P.aqua },
        ["@markup.link.url"]       = { fg = P.url, underline = true },
        ["@markup.list"]           = { fg = P.purple },
        ["@markup.list.checked"]   = { fg = P.green },
        ["@markup.list.unchecked"] = { fg = P.fg3 },
        ["@markup.math"]           = { fg = P.blue, bold = true },
        ["@markup.quote"]          = { fg = P.quote, italic = true },
        ["@markup.raw"]            = { fg = P.aqua },
        ["@markup.strikethrough"]  = { strikethrough = true },
        ["@markup.underline"]      = { underline = true },
        ["@module"]                = { fg = P.blue },
        ["@namespace"]             = { fg = P.blue },
        ["@none"]                  = { fg = P.syn_variable },
        ["@number"]                = { fg = P.syn_number },
        ["@number.float"]          = { fg = P.syn_number },
        ["@operator"]              = { fg = P.syn_operator, bold = true },
        ["@property"]              = { fg = P.syn_variable },
        ["@punctuation.bracket"]   = { fg = P.syn_punct },
        ["@punctuation.delimiter"] = { fg = P.syn_punct },
        ["@punctuation.special"]   = { fg = P.purple },
        ["@string"]                = { fg = P.syn_string },
        ["@string.documentation"]  = { fg = P.green },
        ["@string.escape"]         = { fg = P.purple, bold = true },
        ["@string.regexp"]         = { fg = P.aqua, bold = true },
        ["@string.special"]        = { fg = P.blue },
        ["@string.special.path"]   = { fg = P.blue },
        ["@string.special.symbol"] = { fg = P.purple },
        ["@tag"]                   = { fg = P.red },
        ["@tag.attribute"]         = { fg = P.green },
        ["@tag.delimiter"]         = { fg = P.red },
        ["@type"]                  = { fg = P.syn_type, bold = true },
        ["@type.builtin"]          = { fg = P.orange, bold = true },
        ["@type.definition"]       = { fg = P.syn_type, bold = true },
        ["@type.qualifier"]        = { fg = P.syn_keyword },
        ["@variable"]              = { fg = P.syn_variable },
        ["@variable.builtin"]      = { fg = P.blue, bold = true },
        ["@variable.member"]       = { fg = P.syn_variable },
        ["@variable.parameter"]    = { fg = P.syn_variable },

        -- Legacy @text.* (older nvim-treesitter)
        ["@text"]                  = { fg = P.fg0 },
        ["@text.danger"]           = { fg = P.red, bold = true },
        ["@text.diff.add"]         = { fg = P.green },
        ["@text.diff.delete"]      = { fg = P.red },
        ["@text.emphasis"]         = { italic = true },
        ["@text.literal"]          = { fg = P.aqua },
        ["@text.note"]             = { fg = P.aqua, bold = true },
        ["@text.strike"]           = { strikethrough = true },
        ["@text.strong"]           = { bold = true },
        ["@text.title"]            = { fg = P.orange, bold = true },
        ["@text.todo"]             = { fg = P.purple, bold = true, italic = true },
        ["@text.uri"]              = { fg = P.blue, underline = true },
        ["@text.warning"]          = { fg = P.yellow, bold = true },

        -------------------------------------------------------------------------
        -- Plugins: Git Signs
        -------------------------------------------------------------------------
        GitSignsAdd    = { fg = P.green },
        GitSignsChange = { fg = P.yellow },
        GitSignsDelete = { fg = P.red },
        -- Staged hunks: the same colours, quieter. gitsigns works these out by
        -- blending towards the background, which is NONE here, so on the light
        -- paper they came out at 1.9:1. Nr/Cul variants link to these.
        GitSignsStagedAdd          = { fg = blend(P.green, P.bg0, 0.8) },
        GitSignsStagedChange       = { fg = blend(P.yellow, P.bg0, 0.8) },
        GitSignsStagedDelete       = { fg = blend(P.red, P.bg0, 0.8) },
        GitSignsStagedTopdelete    = { fg = blend(P.red, P.bg0, 0.8) },
        GitSignsStagedChangedelete = { fg = blend(P.yellow, P.bg0, 0.8) },
        GitSignsStagedUntracked    = { fg = blend(P.aqua, P.bg0, 0.8) },

        -------------------------------------------------------------------------
        -- Plugins: Neotree / File Explorers
        -------------------------------------------------------------------------
        NeoTreeDimText        = { fg = P.bg3 },
        NeoTreeDirectoryIcon  = { fg = P.blue },
        NeoTreeDirectoryName  = { fg = P.blue },
        NeoTreeFileName       = { fg = P.fg0 },
        NeoTreeGitAdded       = { fg = P.green },
        NeoTreeGitConflict    = { fg = P.red },
        NeoTreeGitDeleted     = { fg = P.red },
        NeoTreeGitIgnored     = { fg = P.fg3 },
        NeoTreeGitModified    = { fg = P.yellow },
        NeoTreeGitUntracked   = { fg = P.aqua },
        NeoTreeIndentMarker   = { fg = P.bg3 },
        NeoTreeNormal         = { fg = P.fg0, bg = bg },
        NeoTreeNormalNC       = { fg = P.fg0, bg = bg },
        NeoTreeRootName       = { fg = P.orange, bold = true },
        NeoTreeTabActive      = { fg = P.fg2, bg = P.bg1 },
        NeoTreeTabInactive    = { fg = P.bg3, bg = P.cursorline },

        -------------------------------------------------------------------------
        -- Plugins: Telescope / FzfLua
        -------------------------------------------------------------------------
        TelescopeBorder       = { fg = P.bg4 },
        TelescopePromptBorder = { fg = P.bg4 },
        TelescopeResultsBorder = { fg = P.bg4 },
        TelescopePreviewBorder = { fg = P.bg4 },
        TelescopeMatching     = { fg = P.yellow, bold = true },
        TelescopeSelection    = { fg = P.fg0, bg = P.bg1 },
        TelescopeTitle        = { fg = P.orange, bold = true },
        -- fzf-lua links its window to Normal, which is transparent; the look
        -- makes it a bg1 card like every float.
        FzfLuaNormal          = { fg = P.fg0, bg = float_bg },
        FzfLuaBorder          = { fg = P.bg4, bg = float_bg },
        FzfLuaTitle           = { fg = P.orange, bg = float_bg, bold = true },
        FzfLuaPreviewNormal   = { fg = P.fg0, bg = float_bg },
        FzfLuaPreviewBorder   = { fg = P.bg4, bg = float_bg },
        FzfLuaPreviewTitle    = { fg = P.orange, bg = float_bg, bold = true },
        -- the selected row; fzf-lua's window is a bg1 card, so one step more
        FzfLuaCursorLine      = { bg = P.selection },
        -- fzf-lua ships fixed neon colours made for a dark background (#00fa9a,
        -- #ff82ab, #66cdaa, #8b2323...) that are 1.2 to 2:1 on the light paper.
        -- Naming them here makes them follow the palette in both modes.
        FzfLuaHeaderBind      = { fg = P.green },            -- <ctrl-r> in the hint line
        FzfLuaHeaderText      = { fg = P.orange },           -- the words after it
        FzfLuaLivePrompt      = { fg = P.purple },           -- the live_grep query
        FzfLuaLiveSym         = { fg = P.purple },
        FzfLuaPathLineNr      = { fg = P.green },            -- file:LINE:col in grep
        FzfLuaPathColNr       = { fg = P.aqua },
        FzfLuaBufNr           = { fg = P.aqua },
        FzfLuaBufId           = { fg = P.fg3 },
        FzfLuaBufFlagCur      = { fg = P.red },
        FzfLuaBufFlagAlt      = { fg = P.blue },
        FzfLuaTabMarker       = { fg = P.green, bold = true },
        FzfLuaTabTitle        = { fg = P.aqua, bold = true },

        -------------------------------------------------------------------------
        -- Plugins: WhichKey / Noice
        -------------------------------------------------------------------------
        WhichKey          = { fg = P.blue },
        WhichKeyBorder    = { fg = P.bg4 },
        WhichKeyDesc      = { fg = P.fg0 },
        WhichKeyGroup     = { fg = P.accent },
        WhichKeySeparator = { fg = P.bg3 },
        -- noice links its popups to Normal (transparent): bg1 cards instead,
        -- with the quiet border for search too.
        NoiceCmdlinePopup       = { fg = P.fg0, bg = float_bg },
        NoiceCmdlinePopupBorder = { fg = P.bg4, bg = float_bg },
        NoiceCmdlinePopupBorderSearch = { fg = P.bg4, bg = float_bg },
        NoiceCmdlinePopupTitle  = { fg = P.orange, bg = float_bg, bold = true },
        NoiceConfirm            = { fg = P.fg0, bg = float_bg },
        NoiceConfirmBorder      = { fg = P.bg4, bg = float_bg },
        NoiceCmdlineIcon        = { fg = P.accent },

        -------------------------------------------------------------------------
        -- Plugins: Completion (nvim-cmp / blink)
        -------------------------------------------------------------------------
        CmpItemAbbr           = { fg = P.fg0 },
        CmpItemAbbrDeprecated = { fg = P.fg3, strikethrough = true },
        CmpItemAbbrMatch      = { fg = P.blue, bold = true },
        CmpItemAbbrMatchFuzzy = { fg = P.blue, underline = true },
        CmpItemKind           = { fg = P.purple },
        CmpItemMenu           = { fg = P.fg3 },
        BlinkCmpMenu          = { link = "Pmenu" },
        BlinkCmpMenuSelection = { link = "PmenuSel" },
        BlinkCmpLabelMatch    = { fg = P.blue, bold = true },
        BlinkCmpKind          = { fg = P.purple },

        -------------------------------------------------------------------------
        -- Plugins: Indent Blankline
        -------------------------------------------------------------------------
        IblIndent = { fg = P.bg1 },
        IblScope  = { fg = P.bg3 },
        IndentBlanklineChar        = { fg = P.bg1 },
        IndentBlanklineContextChar = { fg = P.bg3 },

        -------------------------------------------------------------------------
        -- Plugins: Neogit (diff view)
        -------------------------------------------------------------------------
        -- Neogit derives these from Normal, whose background is NONE here, so it
        -- fell back to neutral greys (cool slabs on the warm paper) and a 2.4 to
        -- 2.9:1 hunk header. Written from the palette instead; the tints are the
        -- same ones the diff-mode groups above use.
        NeogitDiffContext          = { bg = P.cursorline },
        NeogitDiffContextHighlight = { bg = P.bg1 },
        NeogitDiffContextCursor    = { bg = P.bg1 },
        NeogitDiffAdd              = { fg = P.green, bg = P.green_bg },
        NeogitDiffAddHighlight     = { fg = P.green, bg = P.green_bg },
        NeogitDiffAddCursor        = { fg = P.green, bg = P.bg1 },
        NeogitDiffDelete           = { fg = P.red, bg = P.red_bg },
        NeogitDiffDeleteHighlight  = { fg = P.red, bg = P.red_bg },
        NeogitDiffDeleteCursor     = { fg = P.red, bg = P.bg1 },
        NeogitDiffAddInline        = { fg = P.bg0, bg = P.green, bold = true },
        NeogitDiffDeleteInline     = { fg = P.bg0, bg = P.red, bold = true },
        NeogitHunkHeader           = { fg = P.fg0, bg = P.bg2, bold = true },
        NeogitHunkHeaderHighlight  = { fg = P.bg0, bg = P.blue, bold = true },
        NeogitHunkHeaderCursor     = { fg = P.bg0, bg = P.blue, bold = true },
        NeogitHunkMergeHeader          = { fg = P.fg0, bg = P.bg2, bold = true },
        NeogitHunkMergeHeaderHighlight = { fg = P.bg0, bg = P.purple, bold = true },
        NeogitHunkMergeHeaderCursor    = { fg = P.bg0, bg = P.purple, bold = true },
        NeogitGraphGray            = { fg = P.fg3 },
        NeogitGraphBoldGray        = { fg = P.fg3, bold = true },

        -------------------------------------------------------------------------
        -- Plugins: Notify
        -------------------------------------------------------------------------
        -- Quiet borders, as every float (Van's pick); the level shows in the
        -- icon and the title. Notifications stay transparent, not bg1 cards:
        -- nvim-notify sets NormalNC:NONE on its windows, so a card colour
        -- would cover only the cells with text.
        NotifyERRORBorder = { fg = P.bg4 },
        NotifyWARNBorder  = { fg = P.bg4 },
        NotifyINFOBorder  = { fg = P.bg4 },
        NotifyDEBUGBorder = { fg = P.bg4 },
        NotifyTRACEBorder = { fg = P.bg4 },
        NotifyERRORIcon   = { fg = P.red },
        NotifyWARNIcon    = { fg = P.yellow },
        NotifyINFOIcon    = { fg = P.blue },
        NotifyDEBUGIcon   = { fg = P.fg3 },
        NotifyTRACEIcon   = { fg = P.purple },
        NotifyERRORTitle  = { fg = P.red },
        NotifyWARNTitle   = { fg = P.yellow },
        NotifyINFOTitle   = { fg = P.blue },
        NotifyDEBUGTitle  = { fg = P.fg3 },
        NotifyTRACETitle  = { fg = P.purple },
        -- What notify fades from while the background is transparent. Its
        -- default was #000000: a dark flash on the light paper.
        NotifyBackground  = { bg = P.bg0 },

        -------------------------------------------------------------------------
        -- render-markdown (the markdown view). Headings, quotes, links and
        -- checkboxes fall back to the @markup groups above, so the view and
        -- the plain text use the same colours.
        -------------------------------------------------------------------------
        RenderMarkdownCode       = { bg = P.bg1 },             -- a card, as the floats
        RenderMarkdownCodeInline = { fg = P.aqua, bg = P.bg1 },
        RenderMarkdownBullet     = { fg = P.purple },          -- @markup.list
        -- Table lines quiet, as the float borders; the cells keep their colours.
        RenderMarkdownTableHead  = { fg = P.bg4 },
        RenderMarkdownTableRow   = { fg = P.bg4 },

        -------------------------------------------------------------------------
        -- look (own/look): the statusline and the buffer row
        -------------------------------------------------------------------------
        -- The mode: resting states as text, the others as stamps (reversed
        -- text, as tmux's): visual blue, command yellow, replace red, terminal ink.
        LookModeNormal   = { fg = P.fg2, bg = bg, bold = true },
        LookModeInsert   = { fg = P.accent, bg = bg, bold = true },
        LookModeVisual   = { fg = P.bg0, bg = P.blue, bold = true },
        LookModeCommand  = { fg = P.bg0, bg = P.yellow, bold = true },
        LookModeReplace  = { fg = P.bg0, bg = P.red, bold = true },
        LookModeTerminal = { fg = P.bg0, bg = P.fg0, bold = true },
        LookRecording    = { fg = P.orange, bg = bg, bold = true },
        -- The file, as the prompt shows a path.
        LookPath         = { fg = P.fg2, bg = bg },
        LookFile         = { fg = P.fg0, bg = bg, bold = true },
        LookModified     = { fg = P.yellow, bg = bg, bold = true },
        LookReadonly     = { fg = P.red, bg = bg },
        LookGitOn        = { fg = P.fg3, bg = bg },
        LookGitBranch    = { fg = P.fg1, bg = bg },
        LookGitAdded     = { fg = P.green, bg = bg },
        LookGitChanged   = { fg = P.yellow, bg = bg },
        LookGitRemoved   = { fg = P.yellow, bg = bg },
        LookError        = { fg = P.red, bg = bg, bold = true },
        LookWarn         = { fg = P.yellow, bg = bg, bold = true },
        LookFiletype     = { fg = P.fg2, bg = bg },
        LookEncoding     = { fg = P.fg2, bg = bg },
        LookPosition     = { fg = P.fg0, bg = bg, bold = true },
        LookPercent      = { fg = P.fg3, bg = bg },
        -- The buffer row on the dim strip; the open buffer is TabLineSel's stamp.
        LookTabFill      = { fg = P.fg1, bg = P.bg_dim },
        LookTab          = { fg = P.fg1, bg = P.bg_dim },
        LookTabSel       = { fg = P.bg0, bg = P.fg0, bold = true },
        LookTabModified  = { fg = P.yellow, bg = P.bg_dim, bold = true },
        LookTabMore      = { fg = P.fg3, bg = P.bg_dim },
        LookTabPage      = { fg = P.fg2, bg = P.bg_dim },
        LookTabPageSel   = { fg = P.fg0, bg = P.bg_dim, bold = true },
    }

    return groups
end

--- Apply a palette as the active colourscheme.
--- @param P table role -> hex, from palette.get()
--- @param opts table { name = string, background = string, transparent = boolean }
function M.apply(P, opts)
    vim.cmd("highlight clear")
    if vim.fn.exists("syntax_on") == 1 then
        vim.cmd("syntax reset")
    end

    vim.o.background = opts.background
    vim.o.termguicolors = true
    vim.g.colors_name = opts.name

    local transparent = opts.transparent
    local groups =
        build(
        P,
        {
            bg = transparent and "NONE" or P.bg0,
            -- Floats are cards, as tmux's popups (the terminal look), so they
            -- keep bg1 even when the editor is transparent.
            float_bg = P.bg1
        }
    )

    for group, attrs in pairs(groups) do
        vim.api.nvim_set_hl(0, group, attrs)
    end

    -- Terminal colours (:terminal), from the ansi roles so that a terminal
    -- buffer matches what kitty, tmux and fzf show.
    for i = 0, 15 do
        vim.g["terminal_color_" .. i] = P["ansi" .. i]
    end
end

return M
