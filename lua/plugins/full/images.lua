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
--
-- SVG goes through rsvg-convert (librsvg) when it is on PATH. snacks hands SVG
-- to ImageMagick, whose own renderer (MSVG) fails on any <text> when it knows
-- no fonts ("unable to read font ''", the Mac's Homebrew build) and places
-- monospace glyphs badly even with one; it never calls rsvg-convert itself.
-- So resolve() hands snacks a PNG made by rsvg-convert instead, cached by the
-- SVG's path, size and mtime: the first sight of an SVG costs 0.2-0.4 s, then
-- nothing. Without rsvg-convert, snacks gets the SVG as before.

-- The PNG rsvg-convert makes of an SVG, or the SVG itself if that fails.
local function svg_png(svg)
    if vim.fn.executable("rsvg-convert") == 0 then
        return svg
    end
    local stat = vim.uv.fs_stat(svg)
    if not stat then
        return svg
    end
    local dir = vim.fn.stdpath("cache") .. "/svg"
    local key = vim.fn.sha256(svg .. ":" .. stat.size .. ":" .. stat.mtime.sec):sub(1, 16)
    local png = ("%s/%s-%s.png"):format(dir, key, vim.fn.fnamemodify(svg, ":t:r"):gsub("[^%w%.]+", "-"))
    if vim.uv.fs_stat(png) then
        return png
    end
    vim.fn.mkdir(dir, "p")
    -- -z 2: twice the SVG's size, as snacks renders vectors at 192 dpi.
    local done = vim.system({"rsvg-convert", "-z", "2", "-o", png, svg}):wait()
    if done.code ~= 0 then
        vim.notify("images: rsvg-convert failed on " .. svg .. ": " .. vim.trim(done.stderr or ""),
            vim.log.levels.WARN)
        os.remove(png)
        return svg
    end
    return png
end

-- For snacks' image.resolve: the vault's answer for ![[...]] embeds; outside a
-- vault, a local SVG is found next to the note (snacks' own lookup is left for
-- everything else). An SVG either way becomes rsvg-convert's PNG.
local function resolve(file, src)
    local path, in_vault = require("vault").image(file, src)
    if not path and not in_vault and src:lower():match("%.svg$") and not src:match("^%w%w+://") then
        local p = src:sub(1, 1) == "/" and src or vim.fs.dirname(file) .. "/" .. src
        path = vim.uv.fs_stat(p) and vim.fs.normalize(p) or nil
    end
    if path and path:lower():match("%.svg$") then
        return svg_png(path)
    end
    return path
end

return {
    "folke/snacks.nvim",
    lazy = false,
    opts = {
        image = {
            enabled = true,
            resolve = resolve
        }
    },
    config = function(_, opts)
        require("snacks").setup(opts)
        vim.treesitter.query.set("markdown_inline", "images", require("vault").embed_query())
    end
}
