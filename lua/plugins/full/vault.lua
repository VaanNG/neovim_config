-- Obsidian's [[links]] in nvim: our own plugin in own/vault. gf follows a
-- link inside a vault (a folder with .obsidian/, such as the loom), and
-- ![[picture]] embeds are found the way Obsidian finds them (images.lua).
return {
    dir = vim.fn.stdpath("config") .. "/own/vault",
    name = "vault",
    ft = "markdown",
    config = function()
        require("vault").setup()
    end
}
