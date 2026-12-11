-- vault: Obsidian's links, resolved and followed, in a small vault on disk
local vault = require("vault")
vault.setup()

local root = vim.fn.tempname() .. "-vault"
local function write(rel, lines)
    local path = root .. "/" .. rel
    vim.fn.mkdir(vim.fs.dirname(path), "p")
    vim.fn.writefile(lines or {}, path)
    return path
end
vim.fn.mkdir(root .. "/.obsidian", "p")
local note = write("tasks/A note.md", {"# A note", "", "## Heading One", "text"})
local here = write("tasks/Here.md", {"See [[A note#Heading One|the note]] and [[Missing]].", "![[pic.png|300]] ![[Nav]]"})
local thread = write("threads/nvim.md", {"# nvim"})
write("deep/old/nvim.md", {"# an older nvim"})
local pic = write("captures/x/pic.png")
local pasted = write("Pasted image 1.png")
write(".trash/A note.md", {"# deleted"})
root = vim.uv.fs_realpath(root)
note, here, thread = vim.uv.fs_realpath(note), vim.uv.fs_realpath(here), vim.uv.fs_realpath(thread)
pic, pasted = vim.uv.fs_realpath(pic), vim.uv.fs_realpath(pasted)

test("the vault is the folder with .obsidian/; outside one there is none", function()
    eq(root, vault.root(here))
    eq(nil, vault.root(vim.fn.tempname()))
end)

test("a link's inside: target, heading, alias", function()
    eq({"note", "Head", "shown"}, {vault.parse("note#Head|shown")})
    eq({"note", nil, nil}, {vault.parse("note")})
    eq({"dir/pic.png", nil, "300"}, {vault.parse("dir/pic.png|300")})
    eq({"", "Only a heading", nil}, {vault.parse("#Only a heading")})
end)

test("a bare name: anywhere in the vault, the shortest path, never .trash", function()
    eq(note, vault.resolve(root, here, "A note"))
    eq(thread, vault.resolve(root, here, "nvim"))
    eq(thread, vault.resolve(root, here, "NVIM"), "case does not matter")
end)

test("a path: from the vault root or from the note", function()
    eq(pic, vault.resolve(root, here, "captures/x/pic.png"))
    eq(note, vault.resolve(root, here, "A note"))
    eq(vim.uv.fs_realpath(root .. "/deep/old/nvim.md"), vault.resolve(root, here, "old/nvim"))
end)

test("files with an extension, and pictures by name", function()
    eq(pic, vault.resolve(root, here, "pic.png"))
    eq(pasted, vault.resolve(root, here, "Pasted image 1.png"))
end)

test("nothing there: nil", function()
    eq(nil, vault.resolve(root, here, "Missing"))
end)

test("a file made after the first lookup is still found", function()
    vault.resolve(root, here, "nvim")
    local later = vim.uv.fs_realpath(write("threads/later.md", {"# later"})) or ""
    eq(vim.uv.fs_realpath(later), vault.resolve(root, here, "later"))
end)

test("the link under the cursor", function()
    local line = "See [[A note#Heading One|the note]] and ![[pic.png]]."
    eq(nil, vault.link_at(line, 1))
    eq("A note#Heading One|the note", vault.link_at(line, 5))
    eq("A note#Heading One|the note", vault.link_at(line, 35))
    eq(nil, vault.link_at(line, 37))
    eq("pic.png", vault.link_at(line, 41), "the ! of an embed counts")
end)

test("gf follows a link to its heading, and <C-o> comes back", function()
    vim.cmd.edit(vim.fn.fnameescape(here))
    vim.api.nvim_win_set_cursor(0, {1, 6})
    vault.follow()
    eq(note, vim.api.nvim_buf_get_name(0))
    eq(3, vim.api.nvim_win_get_cursor(0)[1], "at ## Heading One")
    vim.cmd("execute \"normal! \\<C-o>\"")
    eq(here, vim.api.nvim_buf_get_name(0))
end)

test("gf on a missing note says so and stays", function()
    local said = {}
    local notify = vim.notify
    vim.notify = function(m)
        said[#said + 1] = m
    end
    vim.cmd.edit(vim.fn.fnameescape(here))
    local col = vim.api.nvim_get_current_line():find("Missing", 1, true)
    vim.api.nvim_win_set_cursor(0, {1, col})
    vault.follow()
    vim.notify = notify
    eq(here, vim.api.nvim_buf_get_name(0))
    ok(said[1] and said[1]:find("Missing", 1, true), vim.inspect(said))
end)

test("gf is mapped in a vault's markdown, not elsewhere", function()
    vim.cmd.edit(vim.fn.fnameescape(here))
    vim.bo.filetype = "markdown"
    ok(vim.fn.maparg("gf", "n", false, true).buffer == 1)
    local outside = vim.fn.tempname() .. ".md"
    vim.fn.writefile({"[[x]]"}, outside)
    vim.cmd.edit(vim.fn.fnameescape(outside))
    vim.bo.filetype = "markdown"
    ok(vim.tbl_isempty(vim.fn.maparg("gf", "n", false, true)))
end)

test("images for snacks: pictures in a vault, nothing for notes or views", function()
    eq(pic, (vault.image(here, "pic.png")))
    eq(pic, (vault.image(here, "pic.png|300")))
    eq({nil, true}, {vault.image(here, "Nav")})
    eq({nil, true}, {vault.image(here, "loom.base#Thread header")})
    eq({nil, false}, {vault.image(vim.fn.tempname() .. ".md", "pic.png")})
end)

test("snacks' image query: ![[pictures]] and ![](paths), not ![[notes]]", function()
    if not pcall(vim.treesitter.language.add, "markdown_inline") then
        io.write("[skipped: no markdown_inline parser] ")
        return
    end
    local buf = vim.api.nvim_create_buf(false, true)
    vim.bo[buf].filetype = "markdown"
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, {
        "- ![[captures/a b.png]] ![[Nav]] ![[loom.base#Thread header]] ![[x.WEBP|300]] ![alt](img/y.jpg) [[note]]"
    })
    local parser = vim.treesitter.get_parser(buf, "markdown")
    parser:parse(true)
    local query = vim.treesitter.query.parse("markdown_inline", vault.embed_query())
    local found = {}
    parser:for_each_tree(function(tree, ltree)
        if ltree:lang() == "markdown_inline" then
            for _, match, meta in query:iter_matches(tree:root(), buf) do
                for id, nodes in pairs(match) do
                    if query.captures[id] == "image.src" then
                        found[#found + 1] = vim.treesitter.get_node_text(nodes[1], buf, {metadata = meta[id]})
                    end
                end
            end
        end
    end)
    table.sort(found)
    eq({"captures/a b.png", "img/y.jpg", "x.WEBP"}, found)
end)

vim.fn.delete(root, "rf")
