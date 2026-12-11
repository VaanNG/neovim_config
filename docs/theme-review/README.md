# Theme review: screenshots and a contrast audit

How the light theme was reviewed on 2026-12-11 (task in the loom:
"Review the nvim light theme for visibility"), kept so the same check can be
run again after a palette or plugin change. macOS and kitty; nothing here is
loaded by the config.

## Two checks

**1. Look at it.** Drive a real nvim in a separate kitty window and photograph it.

```sh
docs/theme-review/launch.sh light        # or dark; a new kitty window on its own socket
docs/theme-review/keys.sh ':FzfLua files\r'      # printf escapes: \r Enter, \x1b Esc, \x0e Ctrl-n
docs/theme-review/shot.sh my-picker      # writes /tmp/shots/my-picker.png
```

`screencapture` needs Screen Recording permission for the terminal that runs
it. Surfaces worth a shot: fzf-lua (files, live_grep, git_commits), bufferline
with several buffers, completion with an item selected, which-key, Neogit with a
diff open, diagnostics, search and visual selection, `:Lazy`.

**2. Measure it.** The contrast of every highlight group, plugins loaded:

```sh
NVIM_THEME=light NVIM_TIER=full AUDIT_THR=3 \
  nvim --headless -c "luafile docs/theme-review/audit.lua" -c qa
```

Prints every group under `AUDIT_THR`:1 (default 3), worst first, and marks
`[non-palette]` the ones whose colour is not in the palette, which is how a
plugin's own dark-mode default shows up. A group with no background is measured
against the paper (`bg0`).

`dump.lua` writes every group, resolved, to `$HL_OUT` (with `AUDIT_MODE=dark` or
`light`). Dump before and after a change and diff the two to see exactly which
groups moved in each mode.

## Things that went wrong

- **A stale screenshot.** macOS returns the last frame of a window that is
  occluded or in the background. `shot.sh` raises the window first; if a shot
  looks unchanged, check with `kitty @ --to unix:/tmp/kt-review.sock get-text`.
- **Piled-up kitty processes.** `kitty @ close-window` closes the window, not
  the process. `launch.sh` stops the previous review window itself.
- **Transparent background.** nvim is transparent by default, so a dark nvim in
  the light kitty (`:Theme dark` inside it) shows cream behind it. Use
  `launch.sh dark`, which starts kitty in its dark theme.
- **The `Normal` background is `NONE`.** Plugins that read it (fzf-lua's `bg+`,
  Neogit's diff colours) get nothing and fall back to colours made for dark.
  That was the cause of most of the light-mode problems. Set the group in
  `lua/colorscheme/highlights.lua` instead of reading it from `Normal`.
