-- Use installed plugins without fetching, updating registries or modifying the user's config.
local root = vim.env.NVIM_TEST_ROOT
local data = vim.fn.stdpath("data")
vim.opt.rtp:prepend(data .. "/lazy/lazy.nvim")
local lazy = require("lazy")
local setup = lazy.setup
lazy.setup = function(opts)
  opts.install.missing = false
  opts.checker.enabled = false
  table.insert(opts.spec, { "mason-org/mason.nvim", config = function() end })
  return setup(opts)
end
require("config.lazy")

local function check()
  if not vim.g.did_very_lazy then vim.api.nvim_exec_autocmds("User", { pattern = "VeryLazy" }) end
  for _, file in ipairs(vim.fn.globpath(vim.fn.stdpath("config"), "lua/**/*.lua", false, true)) do
    assert(loadfile(file))
  end
  local function map(key) return vim.fn.maparg("<leader>" .. key, "n", false, true).desc end
  assert(map("tt"):match("Run File") and map("tr"):match("Nearest") and map("ft"):match("Terminal"))
  local calls = 0
  vim.lsp.buf.format = function() calls = calls + 1 end
  vim.g.autoformat = false
  vim.api.nvim_exec_autocmds("BufWritePre", { pattern = "audit.cpp", modeline = false })
  assert(calls == 0, "disabled formatting still ran")
  local servers = LazyVim.opts("nvim-lspconfig").servers
  assert(not table.concat(servers.clangd.cmd, " "):find("compile%-commands%-dir"))
  assert(servers.ansiblels and type(servers.arduino_language_server.cmd) == "function")
  assert(vim.filetype.match({ filename = root .. "/roles/demo/tasks/main.yml" }) == "yaml.ansible")
  local snippets = require("luasnip")
  require("luasnip.loaders.from_vscode").load({ paths = { vim.fn.stdpath("config") .. "/snippets" } })
  local found = {}
  for _, snip in ipairs(snippets.get_snippets("cpp")) do found[snip.name] = true end
  for _, name in ipairs({ "module", "import", "concepts", "ranges" }) do assert(found["cpp23_" .. name], name) end
  local embedded = require("config.embedded")
  assert(vim.tbl_contains(embedded.arduino_cmd(root), "-fqbn"))
  vim.fn.writefile({ "default_fqbn: arduino:avr:mega" }, root .. "/sketch.yaml")
  assert(not vim.tbl_contains(embedded.arduino_cmd(root), "-fqbn"))
  vim.fn.writefile({ "include($ENV{IDF_PATH}/tools/cmake/project.cmake)" }, root .. "/CMakeLists.txt")
  assert(embedded.project(root .. "/main/test.c") == "esp")
  vim.fn.mkdir(root .. "/board")
  vim.fn.writefile({}, root .. "/board/stm32l476.ld")
  assert(embedded.project(root .. "/board/src/test.c") == "stm32")
  local python = LazyVim.opts("conform.nvim").formatters_by_ft.python
  local buf = vim.api.nvim_create_buf(false, false)
  vim.api.nvim_buf_set_name(buf, root .. "/test.py")
  assert(python(buf)[2] == "black")
  vim.fn.writefile({ "[tool.ruff]" }, root .. "/pyproject.toml")
  assert(python(buf)[1] == "ruff_format")
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "ignored", "selected" })
  vim.diagnostic.set(vim.api.nvim_create_namespace("test"), buf, { { lnum = 1, col = 0, message = "example" } })
  local context = table.concat(require("config.codex").context(buf, 2, 2), "\n")
  assert(context:match("selected") and context:match("example") and not context:match("ignored"))
  assert(vim.fn.exists(":IdfBuild") == 2 and vim.fn.exists(":Stm32Debug") == 2)
  print("Editor regression checks passed")
end

vim.api.nvim_create_autocmd("VimEnter", { once = true, callback = function()
  vim.schedule(function()
    local ok, err = xpcall(check, debug.traceback)
    if not ok then print(err) end
    vim.cmd(ok and "qa!" or "cquit 1")
  end)
end })
