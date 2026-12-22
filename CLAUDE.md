# lzvim-config

This checkout configures the user's daily Neovim environment for software and embedded development. On this workstation, `~/.config/nvim` links here. Editing this checkout changes what the next editor session loads.

## Stack

- `init.lua` loads `lua/config/lazy.lua`, where LazyVim extras are imported before the plugin overrides in `lua/plugins/`.
- `lua/config/` owns editor options, file detection, mappings, embedded commands and Codex drafts. `after/syntax/asm.vim` handles GNU ARM assembly highlighting.
- `lazy-lock.json` records plugin revisions. LuaSnip discovers the C++ snippets through `snippets/package.json`.

## Run & test

Run `./tests/run.sh` from this checkout. It starts headless Neovim with temporary configuration and state, using the installed plugins. If those plugins are missing, follow [installation](README.md#installation) first. Use `:Lazy restore` when intentionally restoring locked revisions.

For a manual check, open a project with `nvim .`. Use `Ctrl+/` to toggle the terminal, `<leader>ft` for the project root and `<leader>fT` for the working directory. The leader is Space. Use `:ConformInfo` to inspect formatter selection.

## Conventions

- Check effective mappings after LazyVim's `VeryLazy` event. Keep `<leader>tt` for running tests in the current file.
- Route save formatting through LazyVim and Conform. Verify that disabling autoformat prevents formatting.
- Keep Codex drafts editable and require confirmation before sending. Opening a source file must never flash a board.
- When changing language behavior, extend `tests/init.lua` and distinguish simulated checks from tests with physical hardware.
- Present a plan and wait for approval before making changes. Work on a feature branch and run the relevant tests before reporting completion.
- Git: never add AI attribution to commits or PRs — no `Co-Authored-By: Claude …` trailers, no
  "Generated with Claude Code" footers. The user is the sole author in the contributor history.

## Project notes

Use the [glossary](agents/CONTEXT.md) for project terms, the [decision log](agents/decisions.md) for trade-offs and the [roadmap](agents/roadmap.md) for progress. Update them as terms, decisions and milestones are settled.

## Session handoff

Read `agents/handoff.md` first if it exists. When the user ends a session with “let’s continue tomorrow” or a similar request, overwrite that file with the date, what changed, current branch and outstanding work, then the first concrete step for next time. Keep it under 25 lines.
