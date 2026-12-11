return {
    "hrsh7th/nvim-cmp",
    event = 'VeryLazy',
    dependencies = {
        "hrsh7th/cmp-buffer",
        "hrsh7th/cmp-path",
        "hrsh7th/cmp-nvim-lsp",
        "hrsh7th/cmp-cmdline"
    },
    config = function()
        -- Completion kinds as VS Code's codicons (nf-cod-*), one family drawn as
        -- a set. Every one is in JetBrains Mono Nerd Font Mono, the font on
        -- every machine; the old mix lost 12 icons when Nerd Fonts 3 dropped
        -- the nf-mdi range. As in VS Code, Method, Function and Constructor
        -- share one icon. Check with: nvim -l tests/glyphs.lua
        local kind_icons = {
            Text =          "", -- nf-cod-symbol_key
            Method =        "", -- nf-cod-symbol_method
            Function =      "", -- nf-cod-symbol_method
            Constructor =   "", -- nf-cod-symbol_method
            Field =         "", -- nf-cod-symbol_field
            Variable =      "", -- nf-cod-symbol_variable
            Class =         "", -- nf-cod-symbol_class
            Interface =     "", -- nf-cod-symbol_interface
            Module =        "", -- nf-cod-symbol_namespace
            Property =      "", -- nf-cod-symbol_property
            Unit =          "", -- nf-cod-symbol_ruler
            Value =         "", -- nf-cod-symbol_enum
            Enum =          "", -- nf-cod-symbol_enum
            Keyword =       "", -- nf-cod-symbol_keyword
            Snippet =       "", -- nf-cod-symbol_snippet
            Color =         "", -- nf-cod-symbol_color
            File =          "", -- nf-cod-symbol_file
            Reference =     "", -- nf-cod-references
            Folder =        "", -- nf-cod-folder
            EnumMember =    "", -- nf-cod-symbol_enum_member
            Constant =      "", -- nf-cod-symbol_constant
            Struct =        "", -- nf-cod-symbol_structure
            Event =         "", -- nf-cod-symbol_event
            Operator =      "", -- nf-cod-symbol_operator
            TypeParameter = "", -- nf-cod-symbol_parameter
            Copilot =       ""  -- nf-cod-copilot
        }

        local cmp_status_ok, cmp = pcall(require, "cmp")
        if not cmp_status_ok then
            return
        end
        cmp.setup {
            mapping = cmp.mapping.preset.insert(
                {
                    ["<C-b>"] = cmp.mapping.scroll_docs(-4),
                    ["<C-f>"] = cmp.mapping.scroll_docs(4),
                    ["<C-Space>"] = cmp.mapping.complete(),
                    ["<C-e>"] = cmp.mapping.abort(),
                    ["<CR>"] = cmp.mapping.confirm({select = false}),
                    ["<Tab>"] = cmp.mapping(
                        function(fallback)
                            if cmp.visible() then
                                -- elseif luasnip.expandable() then
                                --   luasnip.expand()
                                -- elseif luasnip.expand_or_jumpable() then
                                --   luasnip.expand_or_jump()
                                -- elseif check_backspace() then
                                --   fallback()
                                cmp.select_next_item(
                                    {
                                        behavior = cmp.SelectBehavior,
                                        select = false
                                    }
                                )
                            else
                                fallback()
                            end
                        end,
                        {
                            "i",
                            "s"
                        }
                    ),
                    ["<S-Tab>"] = cmp.mapping(
                        function(fallback)
                            if cmp.visible() then
                                -- elseif luasnip.jumpable(-1) then
                                --   luasnip.jump(-1)
                                cmp.select_prev_item(
                                    {
                                        behavior = cmp.SelectBehavior,
                                        select = false
                                    }
                                )
                            else
                                fallback()
                            end
                        end,
                        {
                            "i",
                            "s"
                        }
                    )
                }
            ),
            formatting = {
                fields = {"kind", "abbr", "menu"}, -- name ordered by kind, abbr, menu
                format = function(entry, vim_item)
                    -- Kind icons
                    vim_item.kind = string.format("%s", kind_icons[vim_item.kind])
                    -- Source
                    vim_item.menu =
                        ({
                        nvim_lsp = "[LSP]",
                        buffer = "[Buffer]",
                        path = "Path",
                        copilot = "[Copilot]"
                    })[entry.source.name]
                    return vim_item
                end
            },
            sources = {
                {name = "nvim_lsp"},
                {name = "buffer"},
                {name = "path"},
                {name = "copilot"}
            },
            sorting = {
                priority_weight = 2,
                comparators = {
                    cmp.config.compare.order,
                    cmp.config.compare.offset,
                    cmp.config.compare.exact,
                    cmp.config.compare.score,
                    cmp.config.compare.kind,
                    cmp.config.compare.sort_text,
                    cmp.config.compare.length
                }
            },
            window = {
                documentation = {
                    border = {"╭", "─", "╮", "│", "╯", "─", "╰", "│"}
                }
            }
        }

        -- Use buffer source for `/` and `?` (if you enabled `native_menu`, this won't work anymore).
        cmp.setup.cmdline(
            {"/", "?"},
            {
                mapping = cmp.mapping.preset.cmdline(),
                sources = {
                    {name = "buffer"}
                }
            }
        )

        -- Use cmdline & path source for ':' (if you enabled `native_menu`, this won't work anymore).
        cmp.setup.cmdline(
            ":",
            {
                mapping = cmp.mapping.preset.cmdline(),
                sources = cmp.config.sources(
                    {
                        {name = "path"}
                    },
                    {
                        {name = "cmdline"}
                    }
                ),
                matching = {disallow_symbol_nonprefix_matching = false}
            }
        )
    end
}
