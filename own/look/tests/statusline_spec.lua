-- look.statusline: build(state) as nvim draws it
local sl = require("look.statusline")

local function state(over)
    local s = {
        mode = "n",
        recording = "",
        name = "/w/lua/default/theme.lua",
        cwd = "/w",
        home = "/h",
        buftype = "",
        filetype = "lua",
        modified = false,
        readonly = false,
        fileencoding = "utf-8",
        fileformat = "unix",
        errors = 0,
        warnings = 0,
        columns = 120
    }
    for k, v in pairs(over or {}) do
        s[k] = v
    end
    return s
end

local function show(over)
    return render(sl.build(state(over)), {width = (over and over.columns) or 120})
end

local function has_group(r, group)
    for _, h in ipairs(r.hl) do
        if h[2] == group then
            return true
        end
    end
    return false
end

test("normal mode, a file: mode, path faint, name bold, position", function()
    local r = show()
    eq(" NORMAL ", r.text:sub(1, 8))
    eq("LookModeNormal", group_at(r, "NORMAL"))
    eq("LookPath", group_at(r, "lua/default/"))
    eq("LookFile", group_at(r, "theme.lua"))
    eq("LookFiletype", group_at(r, "lua", r.text:find("theme.lua", 1, true) + #"theme.lua"))
    ok(r.text:match("%d+:[%d%-]+ %d+%% $"), "ends with line:col % : " .. r.text)
end)

test("each mode has its label and group", function()
    local cases = {
        {"n", "NORMAL", "LookModeNormal"},
        {"no", "NORMAL", "LookModeNormal"},
        {"nt", "NORMAL", "LookModeNormal"},
        {"i", "INSERT", "LookModeInsert"},
        {"v", "VISUAL", "LookModeVisual"},
        {"V", "V-LINE", "LookModeVisual"},
        {"\22", "V-BLOCK", "LookModeVisual"},
        {"s", "SELECT", "LookModeVisual"},
        {"c", "COMMAND", "LookModeCommand"},
        {"R", "REPLACE", "LookModeReplace"},
        {"Rv", "REPLACE", "LookModeReplace"},
        {"t", "TERMINAL", "LookModeTerminal"},
        {"r", "PROMPT", "LookModeCommand"}
    }
    for _, c in ipairs(cases) do
        local r = show({mode = c[1]})
        eq(" " .. c[2] .. " ", r.text:sub(1, #c[2] + 2), c[1])
        eq(c[3], group_at(r, c[2]), c[1])
    end
end)

test("a macro being recorded: orange ● rec @q after the mode", function()
    local r = show({recording = "q"})
    ok(r.text:find(" NORMAL  ● rec @q ", 1, true), r.text)
    eq("LookRecording", group_at(r, "● rec @q"))
end)

test("modified ● in yellow, read-only ⊘ in red", function()
    local r = show({modified = true, readonly = true})
    ok(r.text:find("theme.lua ● ⊘", 1, true), r.text)
    eq("LookModified", group_at(r, "●"))
    eq("LookReadonly", group_at(r, "⊘"))
end)

test("help and terminal buffers are read-only by nature: no ⊘", function()
    ok(not show({readonly = true, buftype = "help", name = "/rt/doc/options.txt"}).text:find("⊘", 1, true))
    local r = show({readonly = true, buftype = "terminal", name = "term://~//1234:/usr/bin/fish"})
    ok(not r.text:find("⊘", 1, true))
    eq("LookFile", group_at(r, "fish"))
end)

test("git: on branch, counts in the prompt's colours, zero counts hidden", function()
    local r = show({branch = "main", added = 3, changed = 2, removed = 0})
    ok(r.text:find("theme.lua  on main +3 ~2", 1, true), r.text)
    ok(not r.text:find("-0", 1, true), r.text)
    eq("LookGitOn", group_at(r, " on "))
    eq("LookGitBranch", group_at(r, "main"))
    eq("LookGitAdded", group_at(r, "+3"))
    eq("LookGitChanged", group_at(r, "~2"))
    eq("LookGitRemoved", group_at(show({branch = "main", removed = 4}), "-4"))
end)

test("no git: no 'on'", function()
    ok(not show().text:find(" on ", 1, true))
end)

test("diagnostics only when there are some", function()
    local r = show({errors = 1, warnings = 2})
    ok(r.text:find("✗ 1  ! 2  lua", 1, true), r.text)
    eq("LookError", group_at(r, "✗ 1"))
    eq("LookWarn", group_at(r, "! 2"))
    local clean = show()
    ok(not clean.text:find("✗", 1, true) and not clean.text:find("! ", 1, true), clean.text)
end)

test("encoding only when it is not utf-8 or not unix", function()
    ok(not show().text:find("utf-8", 1, true))
    eq("LookEncoding", group_at(show({fileencoding = "latin1"}), "latin1"))
    ok(show({fileformat = "dos"}).text:find("dos", 1, true))
    ok(show({fileencoding = "latin1", fileformat = "mac"}).text:find("latin1 mac", 1, true))
end)

test("under 80 columns: no directory, no git counts, no filetype", function()
    local r = show({columns = 60, branch = "main", added = 3})
    ok(not r.text:find("lua/default/", 1, true), r.text)
    ok(not r.text:find("+3", 1, true), r.text)
    ok(not has_group(r, "LookFiletype"), r.text)
    ok(r.text:find("theme.lua  on main", 1, true), r.text)
end)

test("paths: relative to cwd, else ~, else as they are", function()
    ok(show({name = "/h/notes/a.md"}).text:find("~/notes/a.md", 1, true))
    ok(show({name = "/etc/hosts"}).text:find("/etc/hosts", 1, true))
    ok(show({name = "/w/top.md"}).text:find(" top.md", 1, true))
end)

test("a % in a file name is shown, not read as a statusline item", function()
    ok(show({name = "/w/100%.md"}).text:find("100%.md", 1, true))
end)

test("a buffer with no name", function()
    eq("LookFile", group_at(show({name = ""}), "[No Name]"))
end)

test("an oil directory ends in /", function()
    ok(show({name = "/w/lua/", filetype = "oil"}).text:find(" lua/", 1, true))
end)

test("the dashboard shows only the mode; plugin windows their name", function()
    eq("NORMAL", vim.trim(show({filetype = "alpha"}).text))
    ok(show({filetype = "lazy"}).text:find("NORMAL  lazy", 1, true))
end)

test("render() reads the real buffer", function()
    vim.cmd("enew")
    vim.api.nvim_buf_set_name(0, vim.fn.getcwd() .. "/look-test.txt")
    vim.api.nvim_buf_set_lines(0, 0, -1, false, {"hello"})
    local r = render(sl.render())
    ok(r.text:find("look-test.txt ●", 1, true), r.text)
    vim.bo.modified = false
    vim.cmd("bwipeout!")
end)

test("no lines and no rounded corners in what it draws", function()
    local r = show({branch = "main", added = 1, errors = 1, warnings = 1, modified = true, recording = "a"})
    for _, ch in ipairs({"│", "|", "╭", "╮", "╯", "╰", "×"}) do
        ok(not r.text:find(ch, 1, true), ch .. " in " .. r.text)
    end
end)
