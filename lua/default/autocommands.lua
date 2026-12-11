-- General settings
vim.api.nvim_create_augroup("_general_settings", { clear = true })
vim.api.nvim_create_autocmd("FileType", {
    group = "_general_settings",
    pattern = { "qf", "help", "man", "lspinfo" },
    callback = function()
        vim.api.nvim_buf_set_keymap(0, "n", "q", ":close<CR>", { silent = true })
    end,
})
vim.api.nvim_create_autocmd("TextYankPost", {
    group = "_general_settings",
    callback = function()
        vim.highlight.on_yank({ higroup = "vim.apiisual", timeout = 200 })
    end,
})
vim.api.nvim_create_autocmd("BufWinEnter", {
    group = "_general_settings",
    callback = function()
        vim.opt_local.formatoptions:remove("cro")
    end,
})
vim.api.nvim_create_autocmd("FileType", {
    group = "_general_settings",
    pattern = "qf",
    callback = function()
        vim.opt_local.buflisted = false
    end,
})

-- Git settings
vim.api.nvim_create_augroup("_git", { clear = true })
vim.api.nvim_create_autocmd("FileType", {
    group = "_git",
    pattern = "gitcommit",
    callback = function()
        vim.opt_local.wrap = true
        vim.opt_local.spell = true
    end,
})

-- Markdown settings: wrap, as Obsidian does. Notes written in Obsidian keep a
-- paragraph on one line (the loom: 7% of lines over 100 characters, and they
-- are the paragraphs), so without wrap they run off the screen. breakindent
-- keeps a wrapped list item under its text. linebreak (options.lua) breaks
-- at words.
vim.api.nvim_create_augroup("_markdown", { clear = true })
vim.api.nvim_create_autocmd("FileType", {
    group = "_markdown",
    pattern = "markdown",
    callback = function()
        vim.opt_local.wrap = true
        vim.opt_local.breakindent = true
    end,
})

-- Auto resize
vim.api.nvim_create_augroup("_auto_resize", { clear = true })
vim.api.nvim_create_autocmd("VimResized", {
    group = "_auto_resize",
    callback = function()
        vim.cmd("tabdo wincmd =")
    end,
})

-- [BUG] On SQL files when INSERT mode using left right navigation, it triggers sqlcomplete#dril... repeatedly.
vim.api.nvim_create_autocmd("Filetype", {
    pattern = "sql",
    callback = function()
        vim.keymap.del('i','<left>',{buffer = true})
        vim.keymap.del('i','<right>',{buffer = true})
    end
})

-- No Line Number when in Terminal Mode
vim.api.nvim_create_autocmd("TermOpen", {
  pattern = "*",
  command = "setlocal nonumber norelativenumber"
})
