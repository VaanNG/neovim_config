-- The markdown view, toggled like Obsidian's (Van, 2026-12-11: "the markdown
-- mode should work like a toggle on and off. Like in Obsidian.").
--
--   <leader>m   toggle the view for this buffer (on when a markdown file opens)
--
-- On is like Obsidian's Live Preview: headings, lists, checkboxes, tables, code
-- blocks, quotes, callouts and [[links]] are drawn, and the line under the
-- cursor shows the raw text, also while typing. Off is the plain text.
--
-- Borrowed (VISION principle 6): drawing markdown is a big problem and
-- render-markdown.nvim solves it well. Its colours come from our palette
-- (RenderMarkdown* in lua/colorscheme/highlights.lua). Full tier only.
return {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = {"markdown"},
    keys = {
        {
            "<leader>m",
            function()
                require("render-markdown").buf_toggle()
            end,
            desc = "Markdown view",
            ft = "markdown"
        }
    },
    opts = {
        -- On when a file opens; <leader>m toggles the buffer you are in.
        enabled = true,
        -- Live Preview: drawn in every mode, insert too, while anti_conceal (on
        -- by default) shows the line under the cursor raw. This is what the
        -- plugin's "obsidian" preset sets; the default ({n, c, t}) would turn
        -- the whole note raw while typing.
        render_modes = true,
        heading = {
            -- The sign column is for state (git, diagnostics), not decoration.
            sign = false,
            -- No coloured bars behind headings, as in Obsidian; the level icon
            -- and the heading colour tell the levels apart.
            backgrounds = {},
            width = "block"
        },
        code = {
            sign = false,
            -- A code block is a card sized to its content, like the floats.
            width = "block",
            left_pad = 1,
            right_pad = 1,
            border = "thin"
        },
        bullet = {
            -- the list marker's colour, as in the plain text
            highlight = "RenderMarkdownBullet"
        },
        -- Off is the plain text, as Obsidian's source mode: no markup hidden.
        -- (The global conceallevel=1 would leave a blank where each ` or * is.)
        win_options = {
            conceallevel = {default = 0, rendered = 3}
        },
        -- Both need a parser we do not install: html only hides <!-- comments
        -- --> (none of the loom's 1035 notes has one), latex draws formulas.
        html = {enabled = false},
        latex = {enabled = false}
    }
}
