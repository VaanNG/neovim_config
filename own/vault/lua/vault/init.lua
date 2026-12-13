--=============================================================================
-- vault — Obsidian's links in nvim (our own plugin, full tier)
--
-- For markdown files inside an Obsidian vault (a folder with .obsidian/ in
-- it, such as the loom), so notes can be read and followed where Obsidian is
-- not installed (Van, 2026-12-11: "some machines don't have obsidian
-- installed like a non graphical debian server").
--
--   gf          on a [[link]]: open the note (or file) it points to, at its
--               #heading if it names one; <C-o> comes back. Anywhere else gf
--               is nvim's own.
--   images      ![[picture.png]] embeds are found the way Obsidian finds them,
--               and snacks.nvim draws them (lua/plugins/full/images.lua calls
--               vault.image()).
--
-- How Obsidian resolves a link, and so how this does:
--   [[name]]            a note: name.md anywhere in the vault; the file next to
--                       the note first, then the shortest path
--   [[dir/name]]        that path from the vault root (or from the note)
--   [[name.png]]        a file with an extension: the same, without adding .md
--   [[name#Heading]]    the note, then that heading
--   [[name|shown]]      the alias is only what is shown
--
-- Nothing here requires another plugin.
--=============================================================================

local M = {}

-- Extensions that are files in their own right; any other name is a note.
M.files = {
    png = true, jpg = true, jpeg = true, gif = true, webp = true, svg = true,
    bmp = true, avif = true, heic = true, tiff = true, pdf = true,
    mp3 = true, mp4 = true, webm = true, mov = true, ogg = true, wav = true,
    md = true, base = true, canvas = true, txt = true, csv = true, json = true
}

-- Files gf opens in nvim; the others go to the system's viewer.
M.text = {md = true, txt = true, csv = true, json = true, base = true, canvas = true}

-- What snacks can draw (its own list, less video and pdf).
M.images = {
    png = true, jpg = true, jpeg = true, gif = true, webp = true, svg = true,
    bmp = true, avif = true, heic = true, tiff = true
}

--- The vault a path is in: the nearest folder holding .obsidian/, or nil.
function M.root(path)
    if not path or path == "" then
        return nil
    end
    return vim.fs.root(path, ".obsidian")
end

--- Split a link's inside into the target, the heading and the alias.
--- "note#Head|shown" -> "note", "Head", "shown"
function M.parse(inner)
    local target, alias = inner:match("^(.-)|(.*)$")
    target = target or inner
    local name, heading = target:match("^(.-)#(.*)$")
    name = name or target
    return vim.trim(name), heading and vim.trim(heading) or nil, alias
end

local function ext(name)
    return (name:match("%.([%w]+)$") or ""):lower()
end

-- Every file in a vault by lower-case base name, skipping dot folders
-- (.obsidian, .trash, .git). Built on first use and rebuilt on a miss.
local index = {}

function M.index(root, rebuild)
    if index[root] and not rebuild then
        return index[root]
    end
    local by_name = {}
    for rel, kind in vim.fs.dir(root, {
        depth = 20,
        skip = function(dir)
            return not vim.fs.basename(dir):match("^%.")
        end
    }) do
        if kind == "file" and not vim.fs.basename(rel):match("^%.") then
            local key = vim.fs.basename(rel):lower()
            by_name[key] = by_name[key] or {}
            table.insert(by_name[key], rel)
        end
    end
    index[root] = by_name
    return by_name
end

--- The file a link names, as an absolute path, or nil.
--- @param root string the vault
--- @param from string the note the link is in
--- @param name string the link's target, without #heading or |alias
function M.resolve(root, from, name)
    if not name or name == "" then
        return from -- [[#Heading]] is a heading in this note
    end
    local file = M.files[ext(name)] and name or (name .. ".md")
    -- a path, from the note's folder or from the vault root
    for _, base in ipairs({vim.fs.dirname(from), root}) do
        local path = vim.fs.joinpath(base, file)
        if vim.uv.fs_stat(path) then
            return vim.fs.normalize(path)
        end
    end
    -- a name anywhere in the vault: the shortest path wins, as in Obsidian
    local key = vim.fs.basename(file):lower()
    local function find(rebuild)
        local hits = M.index(root, rebuild)[key]
        if not hits then
            return nil
        end
        local want = file:lower()
        local best
        for _, rel in ipairs(hits) do
            -- a link with a folder in it must match that folder
            if rel:lower():sub(-#want) == want and (not best or #rel < #best) then
                best = rel
            end
        end
        return best and vim.fs.joinpath(root, best)
    end
    return find(false) or find(true)
end

--- The [[link]] (or ![[embed]]) under column `col` (1-based) of `line`.
--- Returns its inside ("note#Head|shown"), or nil.
function M.link_at(line, col)
    local start = 1
    while true do
        local s, e, inner = line:find("%[%[(.-)%]%]", start)
        if not s then
            return nil
        end
        if line:sub(s - 1, s - 1) == "!" then
            s = s - 1
        end
        if col >= s and col <= e then
            return inner
        end
        start = e + 1
    end
end

--- Jump to a heading in the current buffer, matched as Obsidian does (the
--- heading's text, case-insensitive).
function M.goto_heading(heading)
    local want = heading:lower()
    for n, l in ipairs(vim.api.nvim_buf_get_lines(0, 0, -1, false)) do
        local text = l:match("^#+%s+(.-)%s*$")
        if text and text:lower() == want then
            vim.api.nvim_win_set_cursor(0, {n, 0})
            return true
        end
    end
    return false
end

--- gf: follow the link under the cursor, else nvim's own gf.
function M.follow()
    local from = vim.api.nvim_buf_get_name(0)
    local root = M.root(from)
    local inner = root and M.link_at(vim.api.nvim_get_current_line(), vim.fn.col("."))
    if not inner then
        local ok, err = pcall(vim.cmd, "normal! gf")
        if not ok then
            vim.notify(tostring(err):gsub("^Vim%(normal%):", ""), vim.log.levels.ERROR)
        end
        return
    end
    local name, heading = M.parse(inner)
    local path = M.resolve(root, from, name)
    if not path then
        vim.notify(("vault: no note or file named %q"):format(name), vim.log.levels.WARN)
        return
    end
    -- text opens here; a picture, a pdf or a video goes to the system's viewer
    if not M.text[ext(path)] then
        vim.ui.open(path)
        return
    end
    -- m' first, so <C-o> comes back here
    vim.cmd("normal! m'")
    if path ~= from then
        vim.cmd.edit(vim.fn.fnameescape(path))
    end
    if heading and heading ~= "" and not M.goto_heading(heading) then
        vim.notify(("vault: no heading %q in %s"):format(heading, vim.fs.basename(path)), vim.log.levels.WARN)
    end
end

--- For snacks.nvim's image.resolve: the picture an embed names, when the note
--- is in a vault. Anything else (a note, an Obsidian view, a file that is not
--- there) gives nil, so nothing is drawn for it.
--- @param file string the note
--- @param src string the embed's inside, as snacks read it
--- @return string|nil path, boolean in_vault
function M.image(file, src)
    local root = M.root(file)
    if not root then
        return nil, false
    end
    local name = M.parse(src)
    if not M.images[ext(name)] then
        return nil, true
    end
    return M.resolve(root, file, name), true
end

--- The treesitter query snacks.nvim uses to find images in markdown
--- (markdown_inline/images), with one change: a ![[...]] embed counts only
--- when it names a picture. The vault embeds notes and Obsidian views the
--- same way (![[Nav]], ![[loom.base#...]]), and snacks would draw an error
--- for each. Kept in step with snacks' own queries/markdown_inline/images.scm.
function M.embed_query()
    local exts = vim.tbl_keys(M.images)
    table.sort(exts)
    -- The name ends in a picture's extension, maybe with |size after. nvim
    -- reads #match? patterns as very magic (\v), so groups are plain ( | ).
    local re = [[\c\.(]] .. table.concat(exts, "|") .. [[)(\|.*)?$]]
    return ([[
(image
  (image_description (shortcut_link ((link_text) @image.src)))
  (#match? @image.src "%s")
  (#gsub! @image.src "|.*" "")
) @image

(image
  (link_destination) @image.src
  (#gsub! @image.src "^<" "")
  (#gsub! @image.src ">$" "")
) @image
]]):format(re:gsub("\\", "\\\\"))
end

function M.setup()
    vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("Vault", {clear = true}),
        pattern = "markdown",
        callback = function(ev)
            if M.root(vim.api.nvim_buf_get_name(ev.buf)) then
                vim.keymap.set("n", "gf", M.follow, {buffer = ev.buf, desc = "Follow [[link]]"})
            end
        end
    })
end

return M
