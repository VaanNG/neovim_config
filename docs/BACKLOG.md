# Backlog — Neovim Config

Prioritized. Top = next. Claude Code reads this at the start of every session.
Do not reorder without a reason. Do not add items without a reason.

---

## Active

Phase 2 (VISION.md): our own look and plugins. The order of icons (done), the
look, markdown, ansi and the dashboard is Van's (2026-12-11; markdown moved up
the same day). The plan and his answers are in `docs/review-2026-12.md`.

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

### 3. Better markdown and images
**Why:** reading markdown is most of what nvim is used for (Van, 2026-12-11:
"these days I don't code all that much, so i mainly use shells and reading
markdowns"). After the look, so it takes the look's colours.
**Task:** plan first and show Van; the loom task "Better markdown and images in
nvim" has his open questions (which markdown: repos or the loom's notes; images
inline or on demand). Full tier. marksman (a markdown language server that
follows `[[wikilinks]]`) is one option to weigh.
**Done when:** decided in the plan.

### 4. `theme ansi`, and the theme becomes `own/theme`
**Why:** `theme ansi` writes `ansi` to the state file and nvim falls back to
gruvbox dark, painting over the terminal's colours. The move: Van's decision 3.
**Task:** `ansi` turns `termguicolors` off and maps roles to the terminal's 16
(`~/.dotfiles/colors/ansi`); move the theme into `own/theme` keeping its module
names; `ROLE_FILES` to the dotfiles' `dark`/`light`.
**Done when:** `theme ansi` gives nvim the terminal's own colours.

### 5. The dashboard: `own/dashboard` in full
**Why:** alpha's art and emoji are being replaced (Van, in the loom).
**Task:** build once Van has picked the art in the loom task; the sky follows
tmux's rule; no emoji. alpha to `lua/archive/`.
**Done when:** the picked art, coloured, in dark and light.

### 6. Small decided changes
**Why:** Van's answers to the review (4, 8, 9).
**Task:** track `lazy-lock.json`; drop Comment.nvim for the built-in `gc`;
fzf-lua into core when `fzf` is installed, its config trimmed to the changes.
**Done when:** each is its own small branch, merged.

### 7. LSP: no Mason, no warnings
**Why:** no server is installed on vanpc, so full warns on every Lua file, and
Van codes little now (Python and SQL rarely; SQL mostly in DBeaver). Mason has
installed nothing; mise already installs tools on every machine. Van: "I'm
actually stilll not sure whatto use mason for."
**Task:** drop Mason; `vim.lsp.enable` a server only when its binary is on
PATH, so nothing warns. A server, if ever wanted, comes from mise like any
other tool.
**Done when:** no warning on a machine without servers.

### 8. Audit and clean up keymaps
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

### 9. Update README
**Why:** Currently just ASCII art and a plugin list. Should reflect
the two-tier structure, our own plugins, and point to docs/.
**Task:**
- Rewrite README to describe the project, the two tiers, `own/`, and the docs folder
- One line per borrowed plugin saying why (VISION principle 6)
**Done when:** README accurately describes the current state of the config.

---

## Future

### 10. Document LSP setup process for minimal tier
**Why:** Minimal is LSP-free by default, but adding one should be
repeatable and documented — not archaeology.
**Task:** Write a clear, tested process for adding a language server
to a minimal install. Location TBD. Builds on task 7.
**Done when:** Van can add an LSP to a fresh minimal install by following
the doc without referencing anything else.

### 11. Trim oil and gitsigns to their real changes
**Why:** both configs restate the defaults (oil: 290 lines).

### 12. Experiments: native completion, `ui2`
**Why:** nvim 0.12's `'autocomplete'` and `vim.lsp.completion` could replace
cmp and its four sources; `ui2` could replace noice. Both are worth a try on a
branch, not a switch (Van kept noice, 2026-12-11).

---

## Archive

*Completed tasks move here with a completion date.*

### Icons and emoji in the one font — 2026-12-11
`nvim -l tests/glyphs.lua` checks every glyph against JetBrains Mono NFM (30
missing on master, 0 after). cmp's kinds are VS Code's codicons; diagnostic
signs go through `vim.diagnostic.config` (they never showed on 0.12); noice,
alpha and lualine icons replaced; emoji gone; fzf-lua's git status uses the
prompt's symbols. Branch `fix/icons`.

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
