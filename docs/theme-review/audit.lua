-- Contrast audit of every highlight group in the active theme, plugins loaded.
local mode = vim.env.AUDIT_MODE or "light"
pcall(function()
  local lz = require("lazy")
  local names = {}
  for _, p in ipairs(lz.plugins()) do table.insert(names, p.name) end
  pcall(lz.load, {plugins = names})
end)
pcall(function() require("fzf-lua").setup_highlights() end)
pcall(function() require("noice") end)
vim.cmd("colorscheme gruvbox_" .. mode)
pcall(function() require("fzf-lua").setup_highlights() end)
vim.cmd("redraw")
local P = require("colorscheme.palette").get(mode)
local function rgb(n) return {math.floor(n/65536)%256, math.floor(n/256)%256, n%256} end
local function lin(c) c=c/255; return c<=0.03928 and c/12.92 or ((c+0.055)/1.055)^2.4 end
local function L(n) local r=rgb(n); return 0.2126*lin(r[1])+0.7152*lin(r[2])+0.0722*lin(r[3]) end
local function cr(a,b) local la,lb=L(a),L(b); if la<lb then la,lb=lb,la end; return (la+0.05)/(lb+0.05) end
local hexn = function(h) return tonumber(h:sub(2),16) end
local base_bg = hexn(P.bg0)
local base_fg = hexn(P.fg0)
local inpal = {}
for _, v in pairs(P) do inpal[hexn(v)] = true end
local rows = {}
for _, g in ipairs(vim.fn.getcompletion("", "highlight")) do
  local h = vim.api.nvim_get_hl(0, {name=g, link=false})
  if h.fg or h.bg or h.reverse then
    local fg, bg = h.fg, h.bg
    if h.reverse then fg, bg = bg or base_bg, fg or base_fg end
    local efg, ebg = fg or base_fg, bg or base_bg
    local ratio = cr(efg, ebg)
    table.insert(rows, {g=g, fg=fg, bg=bg, ratio=ratio, hard = (fg and not inpal[fg]) or (bg and not inpal[bg])})
  end
end
table.sort(rows, function(a,b) return a.ratio < b.ratio end)
local thr = tonumber(vim.env.AUDIT_THR or "3")
local f = function(x) return x and string.format("#%06x", x) or "   -   " end
local n = 0
for _, r in ipairs(rows) do
  if r.ratio < thr then
    n = n + 1
    print(string.format("%5.2f  %-34s fg=%s bg=%s %s", r.ratio, r.g, f(r.fg), f(r.bg), r.hard and "[non-palette]" or ""))
  end
end
print("-- groups checked: " .. #rows .. ", below " .. thr .. ":1 = " .. n)
