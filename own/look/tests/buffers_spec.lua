-- look.buffers: :Bdelete closes a buffer and keeps its windows
local buffers = require("look.buffers")
buffers.setup()

local function scratch(name)
    vim.cmd("enew")
    vim.api.nvim_buf_set_name(0, vim.fn.getcwd() .. "/" .. name)
    return vim.api.nvim_get_current_buf()
end

local function reset()
    vim.cmd("silent! only")
    vim.cmd("enew")
    local keep = vim.api.nvim_get_current_buf()
    for _, b in ipairs(vim.api.nvim_list_bufs()) do
        if b ~= keep then
            pcall(vim.cmd, "silent bwipeout! " .. b)
        end
    end
end

local function listed(buf)
    return vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].buflisted
end

-- quiet errors from the plugin while testing it
local notify = vim.notify
local messages = {}
vim.notify = function(msg)
    messages[#messages + 1] = msg
end

test("splits stay: every window showing it gets another buffer", function()
    reset()
    local a = scratch("bd-a")
    local b = scratch("bd-b")
    vim.cmd("vsplit")
    vim.api.nvim_win_set_buf(0, a)
    vim.cmd("wincmd l")
    vim.api.nvim_win_set_buf(0, a)
    ok(buffers.delete(a))
    eq(2, #vim.api.nvim_tabpage_list_wins(0))
    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
        eq(b, vim.api.nvim_win_get_buf(win))
    end
    ok(not listed(a))
end)

test("the alternate buffer comes back first", function()
    reset()
    local a = scratch("bd-alt-a")
    scratch("bd-alt-b")
    local c = scratch("bd-alt-c")
    vim.api.nvim_set_current_buf(a)
    vim.api.nvim_set_current_buf(c) -- # is a
    ok(buffers.delete(c))
    eq(a, vim.api.nvim_get_current_buf())
end)

test("the last listed buffer: the window stays with an empty buffer", function()
    reset()
    local only = vim.api.nvim_get_current_buf()
    vim.api.nvim_buf_set_name(only, vim.fn.getcwd() .. "/bd-last")
    ok(buffers.delete(only))
    eq(1, #vim.api.nvim_tabpage_list_wins(0))
    ok(vim.api.nvim_get_current_buf() ~= only)
    eq("", vim.api.nvim_buf_get_name(0))
end)

test("a modified buffer stays open without !, closes with it", function()
    reset()
    scratch("bd-keep")
    local m = scratch("bd-mod")
    vim.api.nvim_buf_set_lines(m, 0, -1, false, {"changed"})
    messages = {}
    ok(not buffers.delete(m, false))
    ok(listed(m))
    ok(messages[1] and messages[1]:find("E89", 1, true), vim.inspect(messages))
    ok(buffers.delete(m, true))
    ok(not listed(m))
end)

test(":Bdelete takes a number or a name", function()
    reset()
    local a = scratch("bd-cmd-a")
    local b = scratch("bd-cmd-b")
    vim.cmd("Bdelete " .. a)
    ok(not listed(a))
    vim.cmd("Bdelete bd-cmd-b")
    ok(not listed(b))
end)

vim.notify = notify
