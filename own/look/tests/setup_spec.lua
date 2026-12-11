-- look.setup(): the options the look owns, and the split you are not in
require("look").setup()

test("one statusline, the buffer row always, square floats", function()
    eq(3, vim.o.laststatus)
    eq(2, vim.o.showtabline)
    eq("single", vim.o.winborder)
    ok(vim.o.statusline:find("look.statusline", 1, true), vim.o.statusline)
    ok(vim.o.tabline:find("look.tabline", 1, true), vim.o.tabline)
end)

test("splits with no lines: every separator character is blank", function()
    local fc = vim.opt.fillchars:get()
    for _, key in ipairs({"vert", "horiz", "horizup", "horizdown", "vertleft", "vertright", "verthoriz", "eob"}) do
        eq(" ", fc[key], key)
    end
end)

test("the cursor's line number stands out only in the split you are in", function()
    vim.cmd("silent! only")
    vim.cmd("enew")
    local left = vim.api.nvim_get_current_win()
    vim.cmd("vsplit")
    local right = vim.api.nvim_get_current_win() -- the new split, where the cursor is
    eq(true, vim.wo[right].cursorline, "right, current")
    eq(false, vim.wo[left].cursorline, "left, left behind")
    eq("number", vim.wo[right].cursorlineopt)
    vim.api.nvim_set_current_win(left) -- by id: without a config, splitright is off
    eq(true, vim.wo[left].cursorline, "left, back in it")
    eq(false, vim.wo[right].cursorline, "right, left behind")
    vim.cmd("silent! only")
end)

test(":Bdelete exists", function()
    eq(2, vim.fn.exists(":Bdelete"))
end)
