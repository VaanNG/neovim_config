-- plugins/lsp.lua
return {
  {
    "neovim/nvim-lspconfig",
    version = "v2.5.0",
    event = "VeryLazy",
    config = function()
      -- Diagnostic signs. nvim 0.12 reads them only from here; signs defined
      -- with sign_define() are ignored (the old loop left nvim's E W I H).
      -- All four are in JetBrains Mono NFM (nvim -l tests/glyphs.lua).
      local sev = vim.diagnostic.severity

      vim.diagnostic.config({
        virtual_text = true,
        signs = {
          text = {
            [sev.ERROR] = "", -- nf-fa-times_circle
            [sev.WARN] = "",  -- nf-fa-exclamation_triangle
            [sev.INFO] = "",  -- nf-fa-info_circle
            [sev.HINT] = "󰌶", -- nf-md-lightbulb_outline
          },
        },
        update_in_insert = true,
        underline = true,
        severity_sort = true,
        float = {
          border = "rounded",
          source = "always",
        },
      })

      -- Manual LSP server setup (example: Lua and Python)
      local lspconfig = require("lspconfig")

      lspconfig.lua_ls.setup({
        settings = {
          Lua = {
            diagnostics = { globals = { "vim" } }
          }
        }
      })

      lspconfig.pyright.setup({})

    end
  },
  {
    "williamboman/mason.nvim",
    event = "VeryLazy",
    version = "*",
    build = ":MasonUpdate", -- optional
    config = function()
      require("mason").setup()
    end
  }
}

