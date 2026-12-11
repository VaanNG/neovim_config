-- look.tabline: build(items, cols, tabs) as nvim draws it
local tl = require("look.tabline")

local function items(list)
    local out = {}
    for i, it in ipairs(list) do
        out[i] = {
            buf = it.buf or i,
            name = it.name,
            current = it.current or false,
            modified = it.modified or false
        }
    end
    return out
end

local function show(list, cols, tabs)
    cols = cols or 120
    return render(tl.build(items(list), cols, tabs or {count = 1, current = 1}), {tabline = true, width = cols})
end

test("the open buffer is the ink stamp, the others plain names", function()
    local r = show({{name = "/p/init.lua"}, {name = "/p/theme.lua", current = true}, {name = "/p/CHANGELOG.md"}})
    -- the sheet's spacing: a lead cell, names with two spaces after, the stamp padded
    eq("  init.lua   theme.lua   CHANGELOG.md  ", r.text:sub(1, 40))
    eq("LookTab", group_at(r, "init.lua"))
    eq("LookTabSel", group_at(r, " theme.lua "))
    eq("LookTab", group_at(r, "CHANGELOG.md"))
end)

test("a modified buffer gets a yellow ●, the open one after its stamp", function()
    local r = show({{name = "/p/palette.lua", modified = true}, {name = "/p/theme.lua", current = true, modified = true}})
    ok(r.text:find(" palette.lua ●", 1, true), r.text)
    ok(r.text:find(" theme.lua  ●", 1, true), r.text)
    eq("LookTabModified", group_at(r, "●"))
    local second = r.text:find("●", r.text:find("theme.lua", 1, true), true)
    local group
    for _, h in ipairs(r.hl) do
        if h[1] <= second - 1 then
            group = h[2]
        end
    end
    eq("LookTabModified", group)
end)

test("no dividing lines and no ×", function()
    local r = show({{name = "/p/a.lua", modified = true}, {name = "/p/b.lua", current = true}, {name = "/p/c.lua"}})
    for _, ch in ipairs({"│", "|", "▎", "▏", "×"}) do
        ok(not r.text:find(ch, 1, true), ch .. " in " .. r.text)
    end
end)

test("two buffers with one name show their parent directory", function()
    local r = show({{name = "/a/nvim/init.lua"}, {name = "/b/pi/init.lua", current = true}, {name = "/b/x.md"}})
    ok(r.text:find("nvim/init.lua", 1, true), r.text)
    ok(r.text:find("pi/init.lua", 1, true), r.text)
    ok(r.text:find(" x.md", 1, true), r.text)
end)

test("a buffer with no name", function()
    ok(show({{name = "", current = true}}).text:find("[No Name]", 1, true))
end)

test("too many buffers: the open one stays visible, … marks what is hidden", function()
    local list = {}
    for i = 1, 30 do
        list[i] = {name = ("/p/file%02d.lua"):format(i), current = i == 15}
    end
    local r = show(list, 60)
    ok(r.width <= 60, "width " .. r.width)
    ok(r.text:find(" file15.lua ", 1, true), r.text)
    ok(r.text:find("^ … "), r.text)
    ok(r.text:find("…%s*$"), r.text)
    eq("LookTabMore", group_at(r, "…"))
end)

test("the first buffer open and the row too long: … only on the right", function()
    local list = {}
    for i = 1, 30 do
        list[i] = {name = ("/p/file%02d.lua"):format(i), current = i == 1}
    end
    local r = show(list, 60)
    ok(r.text:find(" file01.lua ", 1, true), r.text)
    ok(not r.text:find("^ … "), r.text)
end)

test("tab pages on the right when there is more than one", function()
    local r = show({{name = "/p/a.lua", current = true}}, 80, {count = 2, current = 2})
    ok(r.text:find(" 1  2 %s*$"), r.text)
    eq("LookTabPage", group_at(r, " 1 "))
    eq("LookTabPageSel", group_at(r, " 2 "))
    ok(not show({{name = "/p/a.lua", current = true}}).text:find(" 1 ", 1, true))
end)

test("the strip fills the row", function()
    local r = show({{name = "/p/a.lua", current = true}}, 40)
    eq("LookTabFill", r.hl[#r.hl][2])
end)

test("render() lists the real listed buffers", function()
    vim.cmd("enew")
    vim.api.nvim_buf_set_name(0, vim.fn.getcwd() .. "/look-tab-a.txt")
    local a = vim.api.nvim_get_current_buf()
    vim.cmd("enew")
    vim.api.nvim_buf_set_name(0, vim.fn.getcwd() .. "/look-tab-b.txt")
    local b = vim.api.nvim_get_current_buf()
    local r = render(tl.render(), {tabline = true})
    ok(r.text:find(" look-tab-a.txt", 1, true), r.text)
    eq("LookTabSel", group_at(r, " look-tab-b.txt "))
    vim.cmd("silent bwipeout! " .. a .. " " .. b)
end)
