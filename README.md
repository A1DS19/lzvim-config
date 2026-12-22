# lzvim-config

A personal [LazyVim](https://www.lazyvim.org/) configuration with a Dracula theme, a curated set of language extras, and custom plugin overrides.

## Requirements

| Dependency | Version | Notes |
|---|---|---|
| [Neovim](https://neovim.io/) | >= 0.11.2 (LuaJIT build) | Required |
| [Git](https://git-scm.com/) | >= 2.19.0 | Required |
| [Nerd Font](https://www.nerdfonts.com/) | v3.0+ | Required for icons |
| [ripgrep](https://github.com/BurntSushi/ripgrep) | latest | Required for grep |
| [fd](https://github.com/sharkdp/fd) | latest | Required for file search |
| [lazygit](https://github.com/jesseduffield/lazygit) | latest | Required for LazyGit |
| [fzf](https://github.com/junegunn/fzf) | latest | Required for fzf-lua |
| A true-color terminal | — | kitty / wezterm / ghostty (recommended) |

> **Terminal recommendation:** [Ghostty](https://ghostty.org) unlocks Snacks image preview (kitty graphics protocol), proper undercurl rendering, and the best Nerd Font support. WarpTerminal is supported but lacks these features.

Optional — only needed for specific language servers / formatters:

| Tool | For |
|---|---|
| `clangd`, `clang-format` | C / C++ / GLSL |
| `dotnet` SDK | C# / F# |
| `node`, `npm` | TypeScript, Tailwind, HTML/CSS |
| `python`, `pip` | Python |
| `cargo`, `rustup` | Rust |
| `cmake`, `cmake-format`, `cmake-lint` | CMake |
| `biome` | JS/TS/JSON/CSS in projects with a `biome.json` (Mason installs it) |
| `prettier` | HTML/YAML/Markdown, and JS/TS/JSON/CSS in projects without Biome |
| `black`, `isort` | Python formatting |
| `stylua` | Lua formatting |
| `shfmt` | Shell formatting |
| `yamlfmt`, `yamllint` | YAML formatting / linting |
| `hadolint` | Dockerfile linting |
| `arduino-cli` | Arduino language server |
| `asm-lsp` | Assembly (AVR / x86 / ARM) |
| `arm-none-eabi-gcc` | ARM assembly error checking |

Install most of these directly from Neovim with `:MasonInstall <tool>`.

---

## Installation

### 1. Backup your existing Neovim config

```sh
mv ~/.config/nvim{,.bak}
mv ~/.local/share/nvim{,.bak}
mv ~/.local/state/nvim{,.bak}
mv ~/.cache/nvim{,.bak}
```

### 2. Link the checkout to Neovim

```sh
mkdir -p ~/projects ~/.config
git clone https://github.com/A1DS19/lzvim-config.git ~/projects/lzvim-config
ln -s ~/projects/lzvim-config ~/.config/nvim
```

### 3. Launch Neovim

```sh
nvim
```

Skip the clone if the checkout already exists. On first launch [lazy.nvim](https://github.com/folke/lazy.nvim) bootstraps itself automatically, then installs all plugins and language servers. This takes a minute or two.

Once the UI settles, run `:LazyHealth` to verify everything loaded correctly.

---

## Post-install: fix remaining health warnings

After `:LazyHealth` you will likely see a few expected warnings. Here is how to clear them:

### Missing formatters / linters

```sh
# via Mason (inside Neovim)
:MasonInstall prettier stylua shfmt yamllint black isort ansible-language-server ansible-lint

```

### tree-sitter-cli version mismatch

nvim-treesitter requires an exact version. Install it via Mason:

```
:MasonInstall tree-sitter-cli
```

or with Cargo:

```sh
cargo install tree-sitter-cli --version 0.26.1
```

### luarocks (needed by Neorg)

Neorg's parsers are installed through luarocks, which lazy.nvim builds for itself with hererocks. Without the readline headers that build fails, and every startup then reports `Too many rounds of missing plugins`. Either install the headers (`sudo dnf install readline-devel`) and run `:Lazy build hererocks`, or build it without readline:

```sh
python3 ~/.local/share/nvim/lazy/hererocks/hererocks.py -l 5.1 -r latest --no-readline ~/.local/share/nvim/lazy-rocks/hererocks
```

Then run `:Lazy build tree-sitter-norg tree-sitter-norg-meta neorg`.

### Neorg keybind conflicts

These are cosmetic — Neorg skips conflicting keys automatically. If you want Neorg's full keybind set, resolve the conflicts in your `keymaps.lua`.

---

## What's Included

### Theme

- **Dracula** — active colorscheme with italic comments

### Language Support

| Language | Extra / LSP |
|---|---|
| Rust | `lang.rust` + rustaceanvim |
| C / C++ | `lang.clangd` (custom flags, C++23, inlay hints) |
| TypeScript / JavaScript | `lang.typescript` (TypeScript 7 native `tsc`) |
| Python | `lang.python` + venv-selector |
| C# / .NET | `lang.dotnet` + Roslyn (`roslyn_ls`) |
| F# | fantomas formatter |
| Tailwind CSS | `lang.tailwind` |
| YAML | `lang.yaml` + SchemaStore |
| JSON | `lang.json` + SchemaStore |
| Markdown | `lang.markdown` + render-markdown |
| Docker | `lang.docker` + hadolint linter |
| TOML | `lang.toml` |
| CMake | `lang.cmake` + cmake-tools |
| HTML / CSS | `htmlls` / `cssls` |
| Bash | `bashls` + shfmt |
| Lua | `lua_ls` + stylua |
| GLSL | `glsl_analyzer` + clang-format |
| Assembly | `asm_lsp` (x86-64 by default; other targets need a project config, see [ARM assembly](#arm-assembly)) |
| Arduino | `arduino-language-server` |
| Nushell | `nvim-nu` (syntax + indent) |

### Plugins

| Plugin | Role |
|---|---|
| **blink.cmp** | Rust-native completion engine (faster than nvim-cmp) |
| **conform.nvim** | Async formatter (replaces none-ls) |
| **nvim-lint** | Async linter (replaces none-ls diagnostics) |
| **LuaSnip** | Snippet engine + friendly-snippets + user snippets |
| **nvim-tree** | Sidebar file explorer (auto-opens on launch) |
| **oil.nvim** | Edit the filesystem like a buffer (opens on `-`; `nvim <dir>` opens in nvim-tree) |
| **fzf-lua** | Fuzzy finder (faster than Telescope) |
| **LazyGit** | Git TUI inside Neovim |
| **neotest** | Inline test runner (Rust / Python / .NET / Jest) |
| **cmake-tools** | Build / run CMake projects |
| **mini.pairs** | Auto-close brackets / quotes |
| **nvim-ts-autotag** | Auto-close HTML / JSX tags |
| **DAP** | Debug adapter protocol (codelldb / debugpy / netcoredbg / js-debug) |
| **Neorg** | Org-mode for Neovim (loads on `.norg` files) |

### Key Bindings

#### File navigation

| Key | Action |
|---|---|
| `<C-t>` / `<leader>e` | Toggle nvim-tree |
| `-` | Open parent directory in oil.nvim |
| `<leader>ff` | Find files (fzf-lua) |
| `<leader>fg` | Live grep (fzf-lua) |
| `<leader>fb` | Buffers (fzf-lua) |
| `<leader>fh` | Help tags (fzf-lua) |
| `<leader>fgf` | Live grep in current file |

#### Git

| Key | Action |
|---|---|
| `<leader>gg` | Open LazyGit |

#### Tests (neotest)

| Key | Action |
|---|---|
| `<leader>tt` | Run tests in the current file |
| `<leader>tT` | Run all test files |
| `<leader>tr` | Run nearest test |
| `<leader>tl` | Re-run last test |
| `<leader>ft` | Terminal at project root |
| `<leader>ts` | Toggle test summary panel |
| `<leader>to` | Open test output |

#### Completion (blink.cmp)

| Key | Action |
|---|---|
| `<C-j>` / `<C-k>` | Navigate completion menu |
| `<CR>` | Accept completion |
| `<C-e>` | Cancel completion |

#### Window navigation (works inside nvim-tree too)

| Key | Action |
|---|---|
| `<C-h/j/k/l>` | Move between windows |
| `v` (in nvim-tree) | Open file in vertical split |

All other key bindings follow the [LazyVim defaults](https://www.lazyvim.org/keymaps).

---

## Project workflows

- Use `<leader>uf` to toggle formatting. Conform uses Biome in configured projects and falls back to Prettier. Python uses Ruff with a Ruff configuration, otherwise isort and Black. Use `:ConformInfo` to check the active formatter.
- Generate compile commands with CMake. Keep the active database linked at the root when switching presets. Clangd discovers it from source files.
- Ansible playbooks and role YAML use `yaml.ansible`, ansible-language-server and ansible-lint. Put an `ansible.cfg` or `.ansible-lint` at the project root.
- Select lines and press `<leader>ar`, or run `:CodexReview` on the current line. Check the file path, lines and diagnostics in the editable draft. Use `q` to discard it or `<leader>as` to confirm and launch the installed Codex CLI. The prompt is passed as a process argument. Redact secrets first.

## Embedded development

Run commands from a project source buffer. `:EmbeddedProject` shows the detected root for ESP-IDF and STM32 projects. Opening a project never flashes a device.

- **Arduino** uses the sketch's `sketch.yaml` with `default_fqbn`. Without that file, set `ARDUINO_FQBN` or use the Uno default. Install the matching core with Arduino CLI and restart the language server when switching boards.
- **ESP-IDF** uses the active `idf.py` or loads `~/esp/esp-idf/export.sh` inside a child shell. Run `:IdfBuild`, `:IdfFlash /dev/ttyUSB0` or `:IdfMonitor /dev/ttyUSB0`. The port is optional. Flash requests confirmation.
- **STM32** detection looks for a CubeMX .ioc file or an STM32 linker script. Start `:Stm32Server` with ST-Link connected. Hide the terminal with Ctrl-\ Ctrl-N then `:hide`. Use `:Stm32Debug` to select a build ELF or supply its path. ARM GDB connects to localhost port 4242. Set breakpoints and continue in GDB. Use `load` only when you intend to write firmware. Stop the server when finished.

## Verification

Run `tests/run.sh` with the locked plugins installed. It uses a temporary configuration, disables plugin downloads and checks keymaps, formatting, snippets, project detection and Codex draft scope. Use `:Lazy restore` to return to locked plugin versions.

## ARM assembly

`asm-lsp` assumes x86-64 unless the project says otherwise, so add a `.asm-lsp.toml` at the project root. For a Cortex-M4F:

```toml
[default_config]
version = "0.10.1"
assembler = "gas"
instruction_set = "arm"

[default_config.opts]
compiler = "arm-none-eabi-gcc"
compile_flags_txt = ["-x", "assembler-with-cpp", "-mcpu=cortex-m4", "-mfpu=fpv4-sp-d16", "-mfloat-abi=hard", "-mthumb", "-c", "-o", "/dev/null"]
diagnostics = true
default_diagnostics = false
```

- **Errors** come from `arm-none-eabi-gcc`, which must be on `PATH`. Match the flags to your build.
- **Highlighting:** files with `.thumb`, `.syntax unified`, `.cpu cortex-*` or `.arch armv*` get ARM comment rules, so `#45` isn't shown as a comment. Run `:e` on a new file after typing its directives.
- **Docs:** asm-lsp's hover, completion and signature help are off in these projects, because its `arm` docs cover AArch64 rather than Cortex-M. `K` reports that hover isn't supported. Go-to-definition, references and symbols still work.

---

## Updating

```
:Lazy update
:MasonUpdate
```

---

## Useful Commands

| Command | Description |
|---|---|
| `:Lazy` | Plugin manager UI |
| `:LazyHealth` | Health check for all plugins |
| `:Mason` | LSP / tool installer UI |
| `:MasonUpdate` | Refresh Mason registries |
| `:LazyGit` | Open LazyGit TUI |
| `:Oil` | Open current directory as a buffer |
| `:CMakeGenerate` | Generate CMake build files |
| `:CMakeBuild` | Build the CMake project |
| `:Neotest run` | Run nearest test |
| `:Neotest summary` | Open test summary panel |

---

## References

- [LazyVim documentation](https://www.lazyvim.org/)
- [lazy.nvim documentation](https://lazy.folke.io/)
- [LazyVim extras](https://www.lazyvim.org/extras)
- [blink.cmp](https://github.com/Saghen/blink.cmp)
- [conform.nvim](https://github.com/stevearc/conform.nvim)
- [oil.nvim](https://github.com/stevearc/oil.nvim)
- [fzf-lua](https://github.com/ibhagwan/fzf-lua)
- [neotest](https://github.com/nvim-neotest/neotest)
