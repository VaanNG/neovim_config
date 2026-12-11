return {
    "akinsho/bufferline.nvim",
    event = "VeryLazy",
    version = "*",
    dependencies = {
        "nvim-tree/nvim-web-devicons",
        "moll/vim-bbye" -- close current buffer
    },
    config = function()
        local status_ok, bufferline = pcall(require, "bufferline")
        if not status_ok then
            return
        end
        bufferline.setup {
            -- A function, so the colours come from the active palette and are
            -- worked out again on every :colorscheme (bufferline calls it on
            -- ColorScheme). They were two fixed hex values picked for the dark
            -- background: a pale lime that all but vanished on the light paper.
            -- What this returns is merged over bufferline's own derived colours.
            highlights = function()
                local p = require("colorscheme.palette").get(require("default.theme").current())
                return {
                    -- the open buffer: body text colour, strongest on the bar
                    buffer_selected = {fg = p.fg0, bold = true, italic = true},
                    -- buffers not open, and ones showing in another split
                    background = {fg = p.fg2},
                    buffer_visible = {fg = p.fg1},
                    -- the green marks the open buffer instead of colouring its name
                    indicator_selected = {fg = p.accent},
                    tab_selected = {fg = p.fg0, bold = true}
                }
            end,
            options = {
                mode = "buffers",
                truncate_names = true,
                separator_style = "thin",
                enforce_regular_tabs = true,
                always_show_bufferline = false,
                max_name_length = 30,
                max_prefix_length = 30,
                offsets = {
                    {
                        filetype = "NvimTree",
                        text = function()
                            return vim.fn.getcwd()
                        end,
                        highlight = "Directory",
                        separator = true
                    }
                }
            }
        }
    end
}
