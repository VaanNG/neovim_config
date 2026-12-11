-- Images in markdown, drawn where the terminal can draw them (Van, 2026-12-11:
-- "Inline where the terminal can draw them, nothing elsewhere").
--
-- snacks.nvim's image module, and only that module: it draws with kitty's
-- graphics protocol, in kitty (vanpc, the Mac) and inside tmux
-- (allow-passthrough is on in ~/.tmux.conf). Termux and Windows Terminal
-- cannot draw them, so nothing is drawn there. PNG needs nothing else; every
-- other format needs ImageMagick (`magick` or `convert` on PATH).
--
-- Images show under the line that names them, whether the markdown view
-- (<leader>m) is on or off: snacks has no switch per buffer.
--
-- In an Obsidian vault (the loom), own/vault finds what ![[...]] names, and
-- only embeds of pictures are drawn; ![[Nav]] or ![[view.base]] are left alone.
return {
    "folke/snacks.nvim",
    lazy = false,
    opts = {
        image = {
            enabled = true,
            resolve = function(file, src)
                return (require("vault").image(file, src))
            end
        }
    },
    config = function(_, opts)
        require("snacks").setup(opts)
        vim.treesitter.query.set("markdown_inline", "images", require("vault").embed_query())
    end
}
