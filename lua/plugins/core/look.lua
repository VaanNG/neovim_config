-- The terminal look: our own plugin in own/look (statusline, buffer row,
-- :Bdelete, splits, floats). Core tier, so every machine looks the same.
-- It replaced lualine, bufferline and vim-bbye (lua/archive/).
return {
    dir = vim.fn.stdpath("config") .. "/own/look",
    name = "look",
    lazy = false,
    config = function()
        require("look").setup()
    end
}
