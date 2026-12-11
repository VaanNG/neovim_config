# Backlog — Neovim Config

Prioritized. Top = next. Claude Code reads this at the start of every session.
Do not reorder without a reason. Do not add items without a reason.

---

## Active

Phase 2 (VISION.md): our own look and plugins. The order of 1 to 4 is Van's
(2026-12-11); the plan and his answers are in `docs/review-2026-12.md`.

### 1. Icons and emoji in the one font
**Why:** 18 icon uses (16 code points), noice's `✎` and three emoji are not in
JetBrains Mono NFM, the font on every machine, so they draw as boxes. Measured
with `fc-query`.
**Task:**
- cmp's 12 kinds, noice's help icon and `✎`, alpha's 3 buttons and `🟢`
  (until the dashboard is ours), fzf-lua's grep prompt; lualine is skipped
  (task 2 removes it)
- fzf-lua's git status in the prompt's symbols and colours (`+ ~ - ? ≠ »`)
- diagnostic icons through `vim.diagnostic.config` (`sign_define` is not read on 0.12)
- a script that checks every glyph against the font
**Done when:** the script finds nothing missing in `lua/`.

### 2. The terminal look: `own/look` in core
**Why:** the look approved in the loom ("Bring nvim into the terminal look")
reaches no tier today; lualine and bufferline are full-only.
**Task:** the `own/` layout and test runner; statusline (laststatus=3, the
mode colours, the macro in orange); the buffer row (ink stamp, yellow `●`, no
lines, no `×`) and buffer close; splits with no lines, inactive on `bg_dim`;
square floats with `bg4` borders; notify's background from the palette.
lualine, bufferline and vim-bbye to `lua/archive/`; pick and pin dropped.
**Done when:** the same look in minimal and full, dark and light, in and out of
tmux, with headless tests.

### 3. `theme ansi`, and the theme becomes `own/theme`
**Why:** `theme ansi` writes `ansi` to the state file and nvim falls back to
gruvbox dark, painting over the terminal's colours. The move: Van's decision 3.
**Task:** `ansi` turns `termguicolors` off and maps roles to the terminal's 16
(`~/.dotfiles/colors/ansi`); move the theme into `own/theme` keeping its module
names; `ROLE_FILES` to the dotfiles' `dark`/`light`.
**Done when:** `theme ansi` gives nvim the terminal's own colours.

### 4. The dashboard: `own/dashboard` in full
**Why:** alpha's art and emoji are being replaced (Van, in the loom).
**Task:** build once Van has picked the art in the loom task; the sky follows
tmux's rule; no emoji. alpha to `lua/archive/`.
**Done when:** the picked art, coloured, in dark and light.

### 5. Small decided changes
**Why:** Van's answers to the review (4, 8, 9).
**Task:** track `lazy-lock.json`; drop Comment.nvim for the built-in `gc`;
fzf-lua into core when `fzf` is installed, its config trimmed to the changes.
**Done when:** each is its own small branch, merged.

### 6. LSP on nvim's own `vim.lsp.enable`
**Why:** no server is installed on vanpc, so full warns on every Lua file;
lspconfig's `setup()` is the old way. Van: a server only when installed, no
Mason, LSP stays in full.
**Task:** enable a server only when its binary is on PATH; drop Mason.
**Done when:** no warning on a machine without servers; an installed server attaches.

### 7. Audit and clean up keymaps
**Why:** `whichkey.lua` contains deprecated Neovim API calls
(`vim.lsp.diagnostic.goto_next/prev`, `LspInstallInfo`), and every leader key
is defined inside which-key, so the minimal tier gets none of them.
**Task:**
- Audit `lua/plugins/full/whichkey.lua` for deprecated mappings
- Audit `lua/default/keymaps.lua` for anything unused or redundant
- Fix or remove deprecated calls
- Move the mappings to keymap files per tier; which-key only shows them
- Append CHANGELOG.md entry
**Done when:** No deprecated API calls remain, keymaps reflect actual usage,
and core's leader keys work in minimal.

### 8. Update README
**Why:** Currently just ASCII art and a plugin list. Should reflect
the two-tier structure, our own plugins, and point to docs/.
**Task:**
- Rewrite README to describe the project, the two tiers, `own/`, and the docs folder
- One line per borrowed plugin saying why (VISION principle 6)
**Done when:** README accurately describes the current state of the config.

---

## Future

### 9. Document LSP setup process for minimal tier
**Why:** Minimal is LSP-free by default, but adding one should be
repeatable and documented — not archaeology.
**Task:** Write a clear, tested process for adding a language server
to a minimal install. Location TBD. Builds on task 6.
**Done when:** Van can add an LSP to a fresh minimal install by following
the doc without referencing anything else.

### 10. Trim oil and gitsigns to their real changes
**Why:** both configs restate the defaults (oil: 290 lines).

### 11. Experiments: native completion, `ui2`
**Why:** nvim 0.12's `'autocomplete'` and `vim.lsp.completion` could replace
cmp and its four sources; `ui2` could replace noice. Both are worth a try on a
branch, not a switch (Van kept noice, 2026-12-11).

### 12. Better markdown and images
**Why:** Van, in the loom ("Better markdown and images in nvim"): open questions
for him there first. Full tier.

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
