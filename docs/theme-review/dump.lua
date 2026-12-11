-- dump every highlight group, resolved, plugins loaded -> file in $HL_OUT
pcall(function()
  local lz = require("lazy"); local names = {}
  for _, p in ipairs(lz.plugins()) do table.insert(names, p.name) end
  pcall(lz.load, {plugins = names})
end)
local mode = vim.env.AUDIT_MODE
vim.cmd("colorscheme gruvbox_" .. mode)
pcall(function() require("fzf-lua").setup_highlights() end)
vim.cmd("doautocmd ColorScheme")
local out = {}
for _, g in ipairs(vim.fn.getcompletion("", "highlight")) do
  local h = vim.api.nvim_get_hl(0, {name=g, link=false})
  local keys = {}
  for k, v in pairs(h) do table.insert(keys, k .. "=" .. tostring(v)) end
  table.sort(keys)
  table.insert(out, g .. " " .. table.concat(keys, ","))
end
table.sort(out)
vim.fn.writefile(out, vim.env.HL_OUT)
