# Backlog — Neovim Config

Prioritized. Top = next. Claude Code reads this at the start of every session.
Do not reorder without a reason. Do not add items without a reason.

---

## Active

### 1. Audit and clean up keymaps
**Why:** `whichkey.lua` contains deprecated Neovim API calls
(`vim.lsp.diagnostic.goto_next/prev`, `LspInstallInfo`). Should be
addressed after tier split stabilizes the config.
**Task:**
- Audit `lua/plugins/whichkey.lua` for deprecated mappings
- Audit `lua/default/keymaps.lua` for anything unused or redundant
- Fix or remove deprecated calls
- Append CHANGELOG.md entry
**Done when:** No deprecated API calls remain, keymaps reflect actual usage.

---

### 2. Update README
**Why:** Currently just ASCII art and a plugin list. Should reflect
the two-tier structure and point to docs/.
**Task:**
- Rewrite README to describe the project, the two tiers, and the docs folder
- Can be done standalone or appended to another session
**Done when:** README accurately describes the current state of the config.

---

## Future

### 3. Document LSP setup process for minimal tier
**Why:** Minimal is LSP-free by default, but adding one should be
repeatable and documented — not archaeology.
**Task:** Write a clear, tested process for adding a language server
to a minimal install. Location TBD.
**Done when:** Van can add an LSP to a fresh minimal install by following
the doc without referencing anything else.

---

## Archive

*Completed tasks move here with a completion date.*

### Light theme visibility review — 2026-12-11
Screenshot review of the light theme plus a contrast audit of all 804 highlight
groups. Fixed: the fzf-lua selected row (dark text on fzf's own black bar),
fzf-lua's neon dark defaults, bufferline's two dark-only hex values, staged git
signs, faint LSP/completion text and Neogit's diff colours. Light 76 to 47
groups under 3:1. Dark now differs in 48 plugin or faint-text groups (not
byte-identical any more): Van to decide whether dark shares the fixes. Tooling
in `docs/theme-review/`. Tracked in the loom (thread `color-themes`).

### nvim follows the dotfiles `theme` command — 2026-12-10
Startup mode is `NVIM_THEME`, else `~/.local/state/theme`, else dark. A
`vim.uv.new_fs_event` watch on `~/.local/state/` applies later changes, so
`theme light` switches every open nvim. `:Theme` / `<leader>tt` stay
session-only; whether they should run `theme` too is left open (Van).

### Light theme to go with gruvbox dark — 2026-12-10
Role-named palette (`lua/colorscheme/palette.lua`) and one shared highlight
table (`lua/colorscheme/highlights.lua`) behind both `colors/gruvbox_dark.lua`
and the new `colors/gruvbox_light.lua`, so the syntax mapping is identical in
both modes by construction. Manual switch: `:Theme dark|light|toggle`,
`<leader>tt`, startup mode from `NVIM_THEME`. lualine now follows the palette.
Dark verified byte-identical across all 510 highlight groups, except the six
`:terminal` colours that the agreed palette redefines.

### Implement minimal / full tier split — 2025-07-15
`lua/plugins/core/` and `lua/plugins/full/` with the `NVIM_TIER` loader in
`lua/plugins/init.lua`. Default is minimal; `NVIM_TIER=full` layers on top.

### Archive obsidian.nvim and indent-blankline — 2026-03-20
Both moved to `lua/archive/`. README plugin list updated.
