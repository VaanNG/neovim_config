# Vision — Neovim Config

## What this is

A personal Neovim configuration built for understanding, not accumulation.
Every plugin has a reason. Every change is intentional. The environment
reflects craft — not trends, not other people's configs.

This is the first sub-project of The Forge — Van's broader system for
building and learning with intention.

## The two-tier system

The core design decision: one config, two deployment modes.

### Minimal tier
- Runs on any machine — remote servers, fresh installs, low-resource environments
- No LSP by default. Zero assumptions about what language servers are available.
- Core editing only: navigation, search, git awareness, file management
- LSP is added manually when needed on a given machine

### Full tier
- Layers on top of minimal — never modifies or breaks it
- Richer UI, heavier plugins, AI tools
- Appropriate for Van's primary local machine only
- Loading is controlled in `init.lua` — explicit, not automatic

**The rule:** anything added to full must not touch minimal. If it does,
it belongs in minimal or it doesn't belong at all.

## Primary use context

- What nvim is for: reading and reviewing more than writing. Agents write most
  of the code now, so nvim is where Van reads it (diffs, Neogit, search) and
  reads markdown (READMEs, docs, the loom's notes); it is also the shell's
  editor. Code by hand is occasional: shell scripts, this config's Lua, Python
  for data jobs and scripts (once the main language), SQL mostly in DBeaver.
- Machines and terminals: vanpc (Linux) and the MacBook in kitty; the Fold in
  Termux; the office PC in Windows Terminal; servers over ssh. Inside tmux or
  not: nvim never needs to know which.
- One font everywhere: JetBrains Mono Nerd Font Mono. Every glyph nvim draws
  must be in it (Termux has no fallback font).
- Colours follow the dotfiles' `theme` command: dark, light, or `ansi` (the
  terminal's own 16 colours).
- Tiers in practice: the dotfiles set `NVIM_TIER=full` wherever they are
  installed (`shell/env`); minimal is what a machine without them gets.

## Design principles

1. **Understand before you add.** No plugin gets installed without knowing
   what problem it solves and roughly how it works.
2. **Minimal tier is sacred.** Changes to full must never break or bloat minimal.
3. **Changes are intentional and tracked.** Every meaningful change is logged.
   No drift.
4. **Learning is part of the work.** Speed is not the goal. Understanding is.
5. **The environment reflects personal taste.** Not trends, not other people's configs.
6. **Built-in first, then our own, then borrowed.** Use what nvim does
   natively. When a need is small and specific to us, write it ourselves in
   `own/`. Borrow a plugin when the problem is big and the plugin solves it
   well. Every borrowed plugin has a line in the README saying why.

## Our own plugins

Plugins we write live in `own/<name>/`, each shaped as a plugin and loaded by
lazy with `dir=`. Its spec file in `lua/plugins/core/` or `full/` sets its
tier. They are tested headless (`make test`). A core plugin of our own may
read a full-tier plugin when it is present, never require it.

## Exit condition

**Phase 1: the two tiers** is complete when:
- Minimal and full tiers are cleanly separated in the file structure
- Both tiers are documented and stable
- The process for adding an LSP to minimal is written down and tested

**Phase 2: our own look and plugins** is complete when:
- the terminal look reaches both tiers through our own `look` plugin, in dark,
  light and ansi, inside and outside tmux;
- every glyph is in the one font, checked by a script;
- every borrowed plugin is justified in the README or gone;
- our own plugins have headless tests that pass on a fresh clone.
