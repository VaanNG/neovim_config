# Changelog

## 2026-12-21 — SVGs through rsvg-convert
**Task:** Van: the loom's SVGs do not draw in nvim on the Mac after installing ImageMagick; "act as lead and try to make it work on this mac." Diagnosis in the loom: "2026-12-13 nvim - ImageMagick through the dotfiles".
**Changes:** `lua/plugins/full/images.lua`: snacks' `resolve` hook now turns an SVG into a PNG with `rsvg-convert -z 2`, cached in `stdpath("cache")/svg/` by the SVG's path, size and mtime, and gives snacks the PNG. Why: snacks hands SVG to ImageMagick, and Homebrew's ImageMagick 7.1.2 renders SVG with its own MSVG, which knows no fonts on the Mac and fails on any `<text>` ("unable to read font ''"). It never calls `rsvg-convert`, even when installed. With `-font` it converts, but monospace text overlaps. SVGs outside a vault, next to the note, go the same way. Without `rsvg-convert` on PATH nothing changes.
**Notes:**
- Measured on the Mac (headless): the loom's SVGs resolve to clean PNGs and snacks' convert pipeline takes them without error; first sight 0.2-0.4 s per SVG (synchronous), cached 0.3 ms. `make test` passes (58 specs, glyphs).
- Not yet seen in kitty by an agent: Van's check is in the loom conversation.
- `librsvg` (`rsvg-convert`) becomes an optional dependency: for the dotfiles' brew and apt lines. Not asked of them yet.
- Not covered: opening a `.svg` file itself in nvim (snacks' image buffer does not go through `resolve`), and remote SVG URLs.

## 2026-12-13 — Palettes from the dotfiles' new look/colors
**Task:** The dotfiles are moving their palettes from `~/.dotfiles/colors/` to `~/.dotfiles/look/colors/` (loom: "2026-12-13 dotfiles - projects inside the repo"). dotfiles asked over pi-teams that nvim read the new path, with the old one as a fallback; Van ticked "Go" in that conversation.
**Changes:** `lua/colorscheme/palette.lua`: `colors_dir()` became `shared_file(name)`, which looks for each palette file in `look/colors/` and then `colors/` (both under `$DOTFILES` or `~/.dotfiles`), so a machine before, during or after the move finds its palettes. Comments in `palette.lua` and `colors/gruvbox_{dark,light}.lua` name the new path.
**Notes:**
- Checked in a throwaway dotfiles folder: only `colors/`, only `look/colors/`, both (`look/colors` wins), neither (the built-in palette), and the `colors -> look/colors` link the dotfiles keep for one release. All read the right file.
- No change on screen: all 547 highlight groups, dark and light, are identical to `master` on vanpc (compared without the Lua table addresses `dump.lua` prints for `cterm`).
- nvim still reads only `gruvbox-dark` (`ROLE_FILES` unset); backlog step c moves it to the role files.
- Branch from `master`, separate from the five 2026-12-11 branches; when both are merged, the CHANGELOG's top will need its entries put in date order.

## 2026-12-11 — Markdown: a view that toggles like Obsidian's, images, and Obsidian's links
**Task:** Backlog "Better markdown and images", planned in the loom and ticked by Van: a toggle "like in Obsidian"; Live Preview; per note; on when a file opens; images inline where the terminal can draw them, with ImageMagick; and the loom's `[[links]]` and `![[embeds]]`, because Van reads the loom in nvim on machines without Obsidian ("a non graphical debian server").
**Changes:**
- `lua/plugins/full/markdown.lua` (new): render-markdown.nvim, lazy on markdown. `<leader>m` toggles the view for the buffer; on when a file opens. Live Preview: drawn in every mode while the cursor's line stays raw (`render_modes = true` with the plugin's anti-conceal; its default `{n, c, t}` turned the whole note raw while typing). Off is the plain text (`conceallevel` 0, not the global 1, which left a blank for each `` ` `` and `*`). No heading bars and no signs (as Obsidian; the sign column is for state); code blocks are cards sized to their content; html and latex off (they need parsers we do not install; none of the loom's 1035 notes has an HTML comment).
- `lua/colorscheme/highlights.lua`: `RenderMarkdownCode`/`CodeInline` on `bg1`, the bullet in the list colour, table lines `bg4`; everything else falls back to the `@markup` groups, so the view and the text share colours.
- `lua/default/autocommands.lua`: markdown wraps (with `breakindent`), Van's own commented-out block switched back on. Obsidian keeps a paragraph on one line (7% of the loom's lines are over 100 characters, and they are the paragraphs).
- `own/vault/` (new, our second own plugin, full tier, `lua/plugins/full/vault.lua`): for markdown in an Obsidian vault (a folder with `.obsidian/`). `gf` on a `[[link]]` opens the note at its `#heading`, `<C-o>` comes back; pictures, pdfs and videos go to the system viewer; elsewhere `gf` is nvim's. Resolution as Obsidian: a path from the note or the vault root, else the name anywhere in the vault, shortest path first, dot folders skipped. `vault.image()` and `vault.embed_query()` serve snacks (below). 13 specs on a vault built in a temp folder.
- `lua/plugins/full/images.lua` (new): snacks.nvim with only its image module (snacks enables a module only when its options name it). Its `resolve` is `vault.image()`, and its markdown image query is replaced (`vim.treesitter.query.set`) by `vault.embed_query()`: the same query, but a `![[...]]` counts only when it names a picture. The loom embeds 363 notes and Obsidian views that way (`![[Nav]]`, `![[loom.base#...]]`), and snacks would have drawn an error for each.
**Notes:**
- Not seen: an image actually drawn. My tmux has no kitty behind it, so snacks rightly finds no graphics support and draws nothing, which is the Termux and Windows Terminal case. Van to check in kitty, in and outside tmux.
- ImageMagick is not installed on vanpc: until it is, only PNG draws (47 of the loom's 104 image embeds; the rest are WebP 33, SVG 17, JPG 7). Installing it is a machine step (`sudo apt install imagemagick`, `brew install imagemagick`), for Van or the dotfiles' new-machine steps.
- Images do not follow `<leader>m`: snacks has no switch per buffer, so they show under their line in both views.
- `#match?` in a treesitter query is read as very magic (`\v`): nvim adds the prefix. Groups in `vault.embed_query()` are written `( | )` for that reason.
- 1865 of the loom's 1887 `[[links]]` resolve; the other 22 are examples in prose or notes that now exist only in Syncthing's `.stversions/`.
- render-markdown draws footnotes with superscript letters, which the font lacks; digits are there, so `[^1]` is fine.
- Startup in full is about 57–61 ms to the first screen, from about 52 before; snacks itself is under 1 ms.
- `make test`: 58 specs and the glyph check pass.

## 2026-12-11 — The terminal look: own/look, our first own plugin
**Task:** Step a of the review (Van: "You can go ahead and start."): nvim in the terminal look approved in the loom ("Bring nvim into the terminal look", "as drawn", quiet float borders), built as our own plugin in the core tier.
**Changes:**
- `own/look/` (new), loaded by `lua/plugins/core/look.lua` with lazy `dir=`:
  - `look.statusline`: one statusline (laststatus=3) on paper. The mode as text (normal muted, insert in the accent) or a stamp (visual blue, command yellow, replace red, terminal ink); `● rec @q` in orange while recording; the path faint and the file bold, `●` modified, `⊘` read-only; `on branch` and `+ ~ -` from gitsigns; `✗ n` and `! n` only when non-zero; filetype; the encoding only when not utf-8 or unix; `line:col` and `%`. Under 80 columns the directory, git counts and filetype go. `state()` reads nvim, `build(state)` is pure.
  - `look.tabline`: the buffer row. The open buffer an ink stamp, the others names on `bg_dim`, a yellow `●` when modified, no lines, no `×`; parent directory when two names clash; `…` when the row overflows (the open buffer stays visible); tab pages on the right when there are several; left click opens, middle click closes.
  - `look.buffers`: `:Bdelete[!] [N|name]` closes a buffer and keeps every window that showed it (alternate buffer, else the nearest listed, else an empty one). Replaces vim-bbye; `<leader>c` still calls it.
  - `look.init`: the options the look owns (laststatus, showtabline, blank fillchars, `winborder=single`, `cursorline` with `cursorlineopt=number`, moved out of `lua/default/options.lua`); the cursor's line number stands out only in the split you are in; redraws on mode, recording, diagnostics, gitsigns and buffer changes.
  - `look.highlights`: fallback links for every `Look*` group, so another colourscheme still draws a readable screen.
- `lua/colorscheme/highlights.lua`: the look's colours from palette roles. `Look*` groups; `NormalNC` on `bg_dim` and `WinSeparator` blank on `bg_dim` (tmux's inactive panes and gutters); `StatusLine` on paper; `TabLine*` the strip and the stamp; `CursorLineNr` body text bold; diagnostic virtual text on the `*_bg` tints (as drawn in the sheets); floats are `bg1` cards even when transparent (`NormalFloat`, fzf-lua's and noice's windows, which linked to the transparent `Normal`); fzf-lua's selected row is `selection` on the card; `NotifyBackground` is the paper (was `#000000` in noice.lua: a dark flash on light); notify's borders `bg4`.
- Square corners on every float: `winborder` plus oil (5 places), cmp's docs, fzf-lua, noice (cmdline popup, input, confirm, popup, popupmenu), the diagnostic float, which-key, and nvim-notify (its stage is wrapped, it has no option).
- lualine, bufferline (and with it vim-bbye) to `lua/archive/`; which-key loses `<leader>b` pick and pin (Van's decision 5).
- `tests/run.lua` and `Makefile`: `make test` runs every `own/*/tests/*_spec.lua` headless with no config (`-u NONE -i NONE`, the built-in palette), then the glyph check. 45 specs: statusline and buffer row rendered with `nvim_eval_statusline` (text and groups), `:Bdelete`, the options, the colours in dark and light, the fallback links.
**Notes:**
- Checked on screen in tmux on vanpc, rendered to pictures, dark and light, both tiers: splits, buffer row, statusline in normal, insert, command and recording, fzf-lua, which-key, noice's command line, a notification, oil, completion, the dashboard, Neogit's second tab, mouse clicks on the row. Not checked: kitty outside tmux (the look has no tmux branch, so nothing should differ), Termux, the Mac, a real LSP.
- Contrast: every text colour added is at least 3.85:1 in both modes. The quiet borders on the new `bg1` cards are 2.38:1 (dark) and 2.68:1 (light), quieter than on the paper (3.03 and 3.24): Van's pick, flagged in the loom.
- Notifications stay transparent, not `bg1` cards: nvim-notify sets `NormalNC:NONE` on its windows, so a card colour would cover only the cells with text. The spec's list of cards did not include them.
- While fzf-lua is open the statusline shows the ink TERMINAL stamp and `fzf`, because fzf runs in a terminal buffer.
- Two things in the sheets that the task note did not list and are built "as drawn": the bold line number of the cursor's line, and virtual text on the tints.
- `:Lazy` will list lualine, bufferline and vim-bbye as unused until `:Lazy clean`.

## 2026-12-11 — What nvim is for now: reading and reviewing
**Task:** Van, in the session: "I'm actually stilll not sure whatto use mason for. :D these days I don't code all that much, so i mainly use shells and reading markdowns." "I used to code a lot of python for data jobs and scriptings. These days AI write most of the codes". He agreed to moving markdown up and shrinking the LSP work.
**Changes:**
- `docs/VISION.md`: the use context says nvim is for reading and reviewing (the code agents write: diffs, Neogit, search; markdown) more than writing; hand-written code is occasional.
- `docs/BACKLOG.md`: "Better markdown and images" moves from Future to Active, right after the look; the LSP item becomes "no Mason, no warnings"; items renumbered.
- `docs/review-2026-12.md`: his words and what follows from them.
**Notes:**
- Branch `docs/use-context` sits on top of `fix/icons`, which sits on `docs/holistic-review`: merging `docs/use-context` brings all three.
- The markdown task's open questions (which markdown; images inline or on demand) are still Van's, in the loom.

## 2026-12-11 — Icons and emoji in the one font
**Task:** Step b of the review (Van's order: b, a, c, d): icons missing from JetBrains Mono Nerd Font Mono, the font on every machine, and the emoji; fzf-lua's git status in the prompt's symbols and colours.
**Changes:**
- `tests/glyphs.lua` (new): `nvim -l tests/glyphs.lua` checks every non-ASCII character in `init.lua`, `lua/` (not `lua/archive/`), `colors/` and `own/` against the font's charset (`fc-match`, `fc-query`); skips when fontconfig or the font is absent; exit 1 when something is missing. On master it finds 30 (the 18 icon uses, `✎`, the three emoji and glyphs in comments); on this branch 0.
- `lua/plugins/full/lsp.lua`: diagnostic signs through `vim.diagnostic.config({signs = {text = …}})`. The old `sign_define` loop was not read by nvim 0.12, so the sign column showed `E W I H`; it now shows the icons the file meant, with Hint as nf-md-lightbulb_outline (its old icon is gone from the font).
- `lua/plugins/full/cmp.lua`: every completion kind as a VS Code codicon (nf-cod-*), one family, all in the font. 12 of the old mixed set were missing; patching only those would have kept three families in one column. Method, Function and Constructor share one icon, as in VS Code.
- `lua/plugins/full/noice.lua`: help icon nf-md-help_circle; TRACE `✎` to nf-md-pencil.
- `lua/plugins/full/alpha.lua`: Find file, Find text and Quit as nf-md-file_search, text_search, exit_to_app; `🟢` removed from the footer.
- `lua/plugins/full/lualine.lua`: the file icon (nf-md-file_document_outline). The plan skipped it because step a archives lualine; one character made the check pass now.
- `lua/plugins/full/fzf-lua.lua`: grep prompt `Grep❯ ` (was `🕵🔍`); git status as the prompt's symbols, `~` modified, `-` deleted, `»` renamed or copied, `+` added, `≠` conflicted, `?` untracked, in the terminal's own colours by name (yellow, green, red, grey), so they follow `theme` and will work under `ansi`. fzf-lua paints a staged change green itself. Dropped a commented-out `★` block.
**Notes:**
- Checked on screen (tmux on vanpc, light mode, `-i NONE`): the dashboard buttons and footer, all four diagnostic signs (set by hand; vanpc has no LSP server), the completion menu's Text icon, noice's help popup, fzf-lua git status and the grep prompt. Not checked: Termux, the Mac, a real LSP's completion kinds.
- The sheets in the loom show the sign column as `E`, which is what nvim drew while the signs were broken. If Van prefers letters, or the look's `✗` and `!`, that is a four-line change.
- `fix/icons` sits on top of `docs/holistic-review` (both add CHANGELOG entries at the top; stacking avoids a conflict). Backlog item 1 moved to the Archive.
## 2026-12-11 — Van's answers to the review; VISION and backlog for phase 2
**Task:** Record Van's answers to the review's twelve decisions (ticked in the loom task) and apply the two that change docs: VISION.md as proposed and the backlog in his order.
**Changes:**
- `docs/review-2026-12.md`: his answers. Build order b → a → c → d; own plugins in `own/<name>/` with lazy `dir=`; Comment.nvim, pick and pin dropped; noice kept; LSP on `vim.lsp.enable`; fzf-lua into core; `lazy-lock.json` tracked.
- `docs/VISION.md`: the machines, terminals, font and `theme` as they are; principle 6 (built-in first, then our own, then borrowed); a section on our own plugins; a phase 2 exit condition next to phase 1.
- `docs/BACKLOG.md`: icons, look, ansi with the theme move, dashboard on top in that order, then the other decided items; the keymap audit and README kept, widened.
**Notes:**
- Decision 3 (the theme): Van wrote "Moving it is fine as long as it makes sense long term for managging and consistency." I judged that it does and planned the move into step c; the module names stay, so nothing that uses them changes.
- Decision 7: Mason and "core may enable" were left unticked, read as no Mason and LSP in full only. Van to correct if that is wrong.
- Decision 11 (where minimal runs) is open.

## 2026-12-11 — Holistic review and the plan for our own plugins
**Task:** Van: "now that it is easy to develop our own custom plugin for nvim. We can start maintaining our own plugins inside nvim to make it do exactly what we want. [...] That would require a hollistic review of the whole current setup". Step 1 of the loom's brief: review every plugin and file and plan, show Van before building. Tracked in the loom: task "Review the whole nvim setup and plan our own plugins", thread `nvim`.
**Changes:** `docs/review-2026-12.md` (new): every plugin and file in core and full with its cost, use and a verdict; the own plugins (`look` in core replacing lualine, bufferline and vim-bbye; `dashboard` in full replacing alpha; the theme already ours); where they live (this repo, plugin-shaped, lazy `dir=`), how they are tested (headless, `nvim_eval_statusline`, a glyph check) and how they fit the tiers; the build order; a proposed VISION.md update; twelve decisions for Van. No config file changed.
**Notes:**
- Measured on vanpc, nvim 0.12.5: ~40 ms to first screen in minimal, ~52 ms in full; no plugin over 9 ms.
- Found broken: no LSP server is installed on vanpc, so full warns on every Lua file; `lsp.lua`'s `sign_define` icons are not read by `vim.diagnostic` on 0.12; the yank flash uses the non-existent group `vim.apiisual`; 18 icon uses (16 code points) plus `✎` and three emoji are missing from JetBrains Mono NFM (`fc-query`).
- The dotfiles' role files `colors/dark` and `colors/light` match today's palette role for role, so `ROLE_FILES` can point at them with no change on screen.
- `lazy-lock.json` is gitignored, so machines can differ in plugin versions (decision 9).
- My first test runs used the normal shada and added a few `:` history entries on vanpc; later runs used `-i NONE`.
- VISION.md and BACKLOG.md are unchanged until Van decides.

## 2026-12-11 — Light theme visibility review and fixes
**Task:** Van: "review the light theme on nvim. I'm noticing a few places where visibility is still not great like when using fzf lua window, the highlight FG is obscured inside the dark BG for example. Do a hollistic review and check visual using a way to screenshot." Tracked in the loom: task "Review the nvim light theme for visibility", thread `color-themes`.
**Changes:**
- `lua/plugins/full/fzf-lua.lua` — `fzf_colors["bg+"]` (the selected row) now reads `FzfLuaCursorLine` instead of `Normal`'s background. `Normal.bg` is `NONE` while the theme is transparent, so fzf-lua dropped the colour and fzf painted its own `#303030` bar under the dark light-mode text. Dark only worked because its text is light.
- `lua/colorscheme/highlights.lua` — fzf-lua ships fixed neon colours made for dark (`#00fa9a`, `#ff82ab`, `#66cdaa`, `#8b2323`: 1.2 to 2:1 on the paper). Twelve `FzfLua*` groups (hint keys and text, live-grep query, `file:line:col`, buffer and tab markers) now come from palette roles.
- `lua/plugins/full/bufferline.lua` — `highlights` is a function over the palette, re-run on every `ColorScheme`. It was two fixed hex values (`#c2df83` pale lime for the open buffer, `#bebebe` for the rest). The open buffer is now body-coloured, bold italic, with the accent green on its indicator.
- `lua/colorscheme/highlights.lua` — `GitSignsStaged*` (plugin blended towards a background that is `NONE`: 1.9:1), `LspInlayHint`, `LspCodeLens(Separator)`, `ComplHint` and `PmenuExtra(Sel)` (fell back to the guide tint, 1.3 to 1.6:1) now use `fg3`/`fg2`; a small `blend()` helper makes the staged signs a quieter version of the unstaged ones.
- `lua/colorscheme/highlights.lua` — Neogit's diff view is written from the palette (`green_bg`/`red_bg` tints, `blue`/`purple` for the focused hunk header). It derived from `Normal` too and fell back to neutral greys with a 2.4 to 2.9:1 hunk header.
- `docs/theme-review/` — the screenshot driver (`launch.sh`, `keys.sh`, `shot.sh`) and the contrast audit (`audit.lua`, `dump.lua`), with a README, so the check can be repeated.
**Notes:**
- **Measured:** 804 groups with all plugins loaded; under 3:1 in light went from 76 to 47, in dark from 74 to 58. What is left is faint on purpose (`LineNr`, `NonText`, `Whitespace`, indent guides, `Conceal`, about 1.5 to 1.9:1, the same ratio as dark); Van, 2026-12-11: "Yes keep as is for now." or not shown (`EndOfBuffer`, `Nvim*` error groups, `FzfLuaBackdrop`, `GitSignsStaged*Ln/Nr/Cul` while `linehl`/`numhl` are off).
- **Dark changes.** The earlier theme work held dark byte-identical; this does not, by 48 of 848 groups, all in plugin-owned or faint-text groups (bufferline 5, fzf-lua 12, gitsigns 6, Neogit 19, `Pmenu`/LSP faint text 6), none in syntax or core editor groups. Examples: fzf-lua's `#8b2323` hint text (about 2:1 on dark) becomes `orange`; the selected fzf row in dark is `bg1` (`#3c3836`) instead of fzf's `#303030`. **Decided (Van, 2026-12-11, in the loom task): shared by both modes**, "That's fine. Shared is best yes." Keeping dark exact would have meant gating each fix on the mode, which gives up the one-table design. Reverting is still one `git revert` per commit.
- The `red_bg`/`green_bg` tints, unused in nvim until now, are used by the Neogit block.
- Checked on screen in light and dark: fzf-lua (files, live_grep, git_commits), bufferline, which-key, completion (idle and selected), Noice command line, search, visual, diagnostics, Neogit status and diff, Oil, Lazy, diff mode, notifications. Not checked: the staged-sign colours with a real staged hunk, `StatusLineNC` in a split (lualine owns it), Mason.
- `GitSignsStaged*Ln/Nr/Cul` are separate groups from the signs and are left alone; `git.lua` has `numhl = false` and `linehl = false`.

## 2026-12-10 — Gruvbox light theme and a manual dark/light switch
**Task:** Add a light variant of the gruvbox dark colourscheme from the palette Van and the loom agent designed, keep the syntax mapping the same in both modes, read role-named palettes from the dotfiles when they exist, and add a manual switch. Dark must look as it does today.
**Changes:**
- `lua/colorscheme/palette.lua` — role-named colours (`bg0`-`bg4`, `fg0`-`fg3`, the seven accents, `accent`, `cursorline`/`selection`, the `*_bg` tints, `syn_*`, `ansi0`-`ansi15`) for both modes, 52 roles each. Built-in tables are the fallback, so machines without the dotfiles get the full theme. `M.get(mode)` prefers a role-named file in `~/.dotfiles/colors/`, falls back to the legacy official-name `gruvbox-dark` file that dark has read since 2026-09-26, then the built-in table. A partial shared file can only override the roles it names.
- `lua/colorscheme/highlights.lua` — the ~290 highlight groups, written once against roles and shared by both colourschemes. This is what makes "code reads the same day and night" structural rather than a thing to maintain twice.
- `colors/gruvbox_dark.lua` — now a twelve-line file over the shared modules.
- `colors/gruvbox_light.lua` — new, same mapping, light palette, `background=light`.
- `lua/default/theme.lua` — `:Theme dark|light|toggle` (with completion; bare `:Theme` reports the active one) and `<leader>tt`. Lives in `default/` so it works in the minimal tier; whichkey only contributes the `<leader>t` group label. Startup mode comes from `NVIM_THEME`, mirroring `NVIM_TIER`; an unrecognised value warns and starts dark. No state file — what nvim starts with is always explained by the environment.
- `lua/plugins/full/lualine.lua` — reads the active palette instead of its own hardcoded colours, and re-themes on `ColorScheme`. Its cream `#e2cca9` was invisible on paper.
- `init.lua` — the fixed `colorscheme gruvbox_dark` call became `require("default.theme").setup()`. Tier-loading logic untouched.
**Notes:**
- **Dark is byte-identical** across all 510 highlight groups, verified with and without the dotfiles palette present, with one deliberate exception: `terminal_color_1`-`6` now use the agreed palette's dark `ansi1`-`ansi6` (the neutral set, `#cc241d #98971a #d79921 #458588 #b16286 #689d6a`) where the old file used the bright set for both halves. This affects `:terminal` buffers only, not the editing surface, and makes nvim agree with kitty, tmux and fzf. Reverting is a six-value change in the palette.
- **One role added beyond the agreed list: `bg4`,** for splits and float borders. The list's `bg3` (`#665c54`) is one step darker than the `#7c6f64` today's borders use, so without `bg4` every border in dark would have shifted. The dotfiles role palettes should carry it too.
- **Light's `bg4` is `#928374`, not the mirror `#a89984`.** Paper needs a darker line for the same perceived weight: `#928374` gives borders 3.24:1 against dark's 3.03:1, where the mirror shade managed only 2.45:1.
- Two colours the role list does not cover kept literals so dark stayed exact: `quote` (`@markup.quote`) and `url` (`@markup.link.url`). In light, `url` is aqua so it stays distinct from the blue of `@markup.link`.
- **The `red_bg`/`yellow_bg`/`green_bg`/`blue_bg` tints are unused in nvim.** Diffs and diagnostic virtual text keep `bg1`, because switching them would have changed dark. One line per group to adopt later if you want them.
- `bg_dim` is also unused: nvim's statusline uses `bg1` today, and restyling it would have changed dark.
- Contrast checked on every group: in light, nothing is worse than dark at the 3:1 line, and all text-carrying colours are at least 4.72:1 on paper. Five secondary groups — `CursorLineNr`, `DiffAdd`, `DiffChange`, warning and hint virtual text — sit at 3.9-4.1:1, below AA for body text but fine for decoration; fixing them would mean departing from the palette you approved.
- Transparency is still on by default and now honours one flag, `g:gruvbox_transparent`, for both modes; `g:gruvbox_dark_transparent` still works. In light this means nvim inherits kitty's background, so switch kitty too — a light nvim in a dark kitty will read dark-on-dark.
- Still open: the `ROLE_FILES` names in `palette.lua` are `nil` until you pass the dotfiles paths; set them and nothing else changes. README still describes an archived colourscheme plugin and does not mention `:Theme` — that belongs to backlog item 2.

## 2026-09-26 — Read the shared gruvbox palette from dotfiles
**Task:** Manage one colour palette across kitty, pi and Neovim
**Changes:** `colors/gruvbox_dark.lua` now overrides its palette table with `~/.dotfiles/colors/gruvbox-dark` (or `$DOTFILES/colors/gruvbox-dark`) when that file exists. The file uses official gruvbox names; this colorscheme's light names are one step off, so a small map translates them. The built-in table stays as the fallback, so the minimal tier works on machines without the dotfiles.
**Notes:** Verified with a dump of all 584 highlight groups: identical with the shared file, identical without it, and changing `light1` in the palette changes `Normal`. Palette changes apply on the next start or `:colorscheme gruvbox_dark`.

## 2026-09-26 — Add Neogit as in-editor git interface
**Task:** Replace gitui with git tooling inside Neovim
**Changes:** Added `lua/plugins/full/neogit.lua` (Neogit with plenary, diffview and the fzf-lua integration), loaded only on `:Neogit` / `:DiffviewOpen` / `:DiffviewFileHistory`. New which-key mappings in the Git group: `<leader>gg` Neogit, `<leader>gS` stage buffer, `<leader>gD` repo diff, `<leader>gh` current file history, `<leader>gf` fzf-lua changed files. Existing `<leader>g` mappings are unchanged. README plugin list updated.
**Notes:** Full tier only; verified the minimal tier does not load Neogit. `<leader>gu` still calls gitsigns `undo_stage_hunk()`, which newer gitsigns deprecates in favour of toggling with `stage_hunk()` (belongs to backlog item 3, keymap audit).

## 2026-09-26 — Fix tree-sitter startup error on Neovim 0.12.5
**Task:** Neovim failed at startup with `module 'nvim-treesitter.config' not found` after upgrading to 0.12.5
**Changes:** The installed plugin was still the archived `master` branch; lazy.nvim only switches to `branch = "main"` on update, so `:Lazy update nvim-treesitter` fixed the error. `treesitter.lua` now sets `lazy = false` and `build = ":TSUpdate"` as the plugin README requires, skips parser install with a warning when the `tree-sitter` CLI is missing (so minimal-tier machines still start cleanly), and only sets the treesitter `indentexpr` when a parser started for the buffer.
**Notes:** On every other machine run `:Lazy update nvim-treesitter` once and install `tree-sitter-cli` 0.26.1+ from the package manager (not npm) plus a C compiler, or parsers will not build. The `nvim-treesitter/bin` PATH entry in `init.lua` points to a directory the main branch does not have.

## 2026-09-03 — Default to local Gruvbox Dark
**Task:** Load the custom colorscheme in `colors/` by default
**Changes:** Archived the Catppuccin plugin configuration and configured `init.lua` to load the local `gruvbox_dark` colorscheme before plugin initialization.
**Notes:** The colorscheme applies to both minimal and full tiers and was verified with a headless Neovim launch.

## 2026-03-20

### Archived

- **obsidian.nvim** — moved `lua/plugins/obsidian.lua` → `lua/archive/obsidian.lua`.
  Workspace-specific plugin (hardcoded zettelkasten path); not appropriate for a general config.

- **indent-blankline.nvim** — moved `lua/plugins/indentline.lua` → `lua/archive/indentline.lua`.
  Cosmetic plugin with no material benefit; removed to keep the config lean.

README plugin list updated to remove both entries.

## 2025-07-15 — Minimal/Full tier split
**Task:** Implement the two-tier plugin system (exit condition for the project)
**Changes:**
- Created `lua/plugins/core/` — 6 minimal-tier plugins (autopairs, colorscheme, comment, git, oil, treesitter)
- Created `lua/plugins/full/` — 8 full-tier plugins (alpha, bufferline, cmp, fzf-lua, lsp, lualine, noice, whichkey)
- Added `lua/plugins/init.lua` — tier loader that reads `NVIM_TIER` env var
- `init.lua` unchanged except for the lazy setup path
**Notes:**
- Default is minimal — `nvim` loads core only
- Full tier layers on top: `NVIM_TIER=full nvim`
- Add `export NVIM_TIER=full` to `~/.zshrc` for permanent full mode on primary machine

## 2026-12-10 — nvim follows the dotfiles theme command
**Task:** nvim should change with `theme dark|light` from the dotfiles.
**Changes:** `lua/default/theme.lua` now starts from `NVIM_THEME`, else `~/.local/state/theme`, else dark, and watches `~/.local/state/` with `vim.uv.new_fs_event` (debounced 50 ms, applied only if the mode differs) so every open nvim follows the file. `NVIM_THEME` sets the startup mode only and does not pin the session, per Van. `:Theme` and `<leader>tt` remain session-only and do not write the file. Header comment rewritten.
**Notes:** Tested headless on Linux with a temporary HOME: startup with no file, light, garbage, env override; live truncate-write and rename-write; `:Theme` then file rewrite. Not tested: the real `theme` command, Mac, Termux, Debian proot (inotify under proot is the likely weak point; if the watch fails, only live following is lost). Open question for Van: should `:Theme`/`<leader>tt` run `theme <mode>` so they also switch kitty and Termux?
