-- asm-lsp's `arm` instruction set documents AArch64, which contradicts Cortex-M code.
-- Keep its compiler diagnostics and label navigation, and drop the docs.
local function drop_aarch64_docs(client)
  if not client.root_dir then return end

  local config = vim.fs.joinpath(client.root_dir, ".asm-lsp.toml")
  if vim.fn.filereadable(config) == 0 then return end

  local declares_arm = vim.iter(vim.fn.readfile(config)):any(function(line)
    return line:find('^%s*instruction_set%s*=%s*"arm"') ~= nil
  end)
  if not declares_arm then return end

  local capabilities = client.server_capabilities
  capabilities.hoverProvider = nil
  capabilities.completionProvider = nil
  capabilities.signatureHelpProvider = nil
end

return {
  -- ── LSP server overrides & custom servers ─────────────────────────────
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {

        -- ── clangd (override LazyVim's clangd extra defaults) ──────────
        clangd = {
          cmd = {
            "clangd",
            "--background-index",
            "--clang-tidy",
            "--header-insertion=iwyu",
            "--completion-style=detailed",
            "--function-arg-placeholders",
            "--fallback-style=llvm",
            "--pch-storage=memory",
            "--offset-encoding=utf-16",
            -- clangd's routine logging goes to stderr, which Neovim appends to lsp.log
            "--log=error",
          },
          init_options = {
            usePlaceholders    = true,
            completeUnimported = true,
            clangdFileStatus   = true,
          },
          settings = {
            clangd = {
              InlayHints = {
                Designators  = true,
                Enabled      = true,
                ParameterNames = true,
                DeducedTypes = true,
              },
              fallbackFlags = { "-std=c++23" },
            },
          },
        },

        -- ── C#: Roslyn replaces the OmniSharp server from lang.dotnet ───
        -- lspconfig's roslyn_ls defaults already enable inlay hints and
        -- completion from unimported namespaces.
        omnisharp = { enabled = false },
        roslyn_ls = {
          settings = {
            ["csharp|formatting"] = {
              dotnet_organize_imports_on_format = true,
            },
          },
        },

        -- ── GLSL (no official LazyVim extra) ───────────────────────────
        glsl_analyzer = {},

        -- ── Assembly LSP (AVR / x86 / ARM) ────────────────────────────
        asm_lsp = {
          filetypes = { "asm", "vmasm" },
          on_init = drop_aarch64_docs,
        },

        -- ── HTML / CSS (covered by tailwind extra, kept explicit) ──────
        html  = {},
        cssls = {},

        -- ── Bash (no dedicated LazyVim extra) ─────────────────────────
        bashls = {},
        ansiblels = {},
        arduino_language_server = {
          cmd = function(dispatchers, config)
            return vim.lsp.rpc.start(require("config.embedded").arduino_cmd(config.root_dir), dispatchers, {
              cwd = config.root_dir,
            })
          end,
        },

        -- ── Lua (lazydev.nvim is already set up by LazyVim) ───────────
        lua_ls = {
          settings = {
            Lua = {
              diagnostics = { globals = { "vim" } },
            },
          },
        },
      },
    },
  },
}
