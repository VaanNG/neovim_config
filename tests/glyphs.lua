--=============================================================================
-- Every glyph nvim draws must be in the one font
--
--   nvim -l tests/glyphs.lua              (from the repo root)
--
-- JetBrains Mono Nerd Font Mono is the font on every machine (VISION.md), and
-- Termux has no fallback font, so a character missing from it draws as a box.
-- This reads the font's character set with fontconfig and checks every
-- non-ASCII character in the files nvim loads: init.lua, lua/ (not
-- lua/archive/, which is never loaded), colors/ and own/. Comments are
-- checked too: they are where a missing icon gets copied from next.
--
-- The font file is found with fc-match; GLYPHS_FONT=/path/to/font.ttf picks
-- another. Without fontconfig or the font it says so and passes, so it can run
-- on any machine. Exit code 1 when something is missing.
--=============================================================================

local function run(cmd)
    local ok, res = pcall(function()
        return vim.system(cmd, {text = true}):wait()
    end)
    if not ok or res.code ~= 0 then
        return nil
    end
    return vim.trim(res.stdout)
end

local function skip(why)
    io.write("glyphs: skipped, " .. why .. "\n")
    os.exit(0)
end

local font = vim.env.GLYPHS_FONT
if not font or font == "" then
    if vim.fn.executable("fc-match") ~= 1 then
        skip("fc-match not found (fontconfig)")
    end
    font = run({"fc-match", "-f", "%{file}", "JetBrainsMono Nerd Font Mono:style=Regular"})
end
if not font or not font:find("JetBrainsMono") or vim.fn.filereadable(font) ~= 1 then
    skip("JetBrains Mono Nerd Font Mono not found (fc-match gave " .. tostring(font) .. ")")
end
if vim.fn.executable("fc-query") ~= 1 then
    skip("fc-query not found (fontconfig)")
end

-- fontconfig prints the charset as hex ranges: "20-7e a0-17f ..."
local charset = run({"fc-query", "--format=%{charset}", font})
if not charset or charset == "" then
    skip("fc-query could not read " .. font)
end
local ranges = {}
for token in charset:gmatch("%S+") do
    local a, b = token:match("^(%x+)%-(%x+)$")
    a = tonumber(a or token, 16)
    b = tonumber(b or token, 16)
    if a and b then
        ranges[#ranges + 1] = {a, b}
    end
end

local function in_font(cp)
    for _, r in ipairs(ranges) do
        if cp >= r[1] and cp <= r[2] then
            return true
        end
    end
    return false
end

-- The files nvim loads
local root = vim.fn.getcwd()
local files = {}
local function add(path)
    if vim.fn.filereadable(path) == 1 then
        files[#files + 1] = path
    end
end
add(root .. "/init.lua")
for _, dir in ipairs({"lua", "colors", "own"}) do
    for _, path in ipairs(vim.fn.globpath(root .. "/" .. dir, "**/*.lua", false, true)) do
        if not path:find("/lua/archive/", 1, true) then
            add(path)
        end
    end
end
if #files == 0 then
    skip("no files found; run it from the repo root")
end
table.sort(files)

local missing = 0
for _, path in ipairs(files) do
    for n, line in ipairs(vim.fn.readfile(path)) do
        if line:find("[\128-\255]") then
            local bad = {}
            for _, cp in ipairs(vim.fn.str2list(line)) do
                if cp > 0x7f and not in_font(cp) then
                    bad[#bad + 1] = ("U+%04X %s"):format(cp, vim.fn.nr2char(cp))
                end
            end
            if #bad > 0 then
                missing = missing + #bad
                io.write(("%s:%d: %s\n"):format(path:sub(#root + 2), n, table.concat(bad, ", ")))
            end
        end
    end
end

io.write(("glyphs: %d files, %d missing from %s\n"):format(#files, missing, vim.fs.basename(font)))
os.exit(missing == 0 and 0 or 1)
