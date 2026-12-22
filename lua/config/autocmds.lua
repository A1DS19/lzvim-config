-- ── Custom filetype detection ─────────────────────────────────────────────

vim.filetype.add({
  extension = {
    -- GLSL shaders
    vert = "glsl",
    frag = "glsl",
    -- Arduino
    ino = "arduino",
    -- Assembly
    asm = "asm",
    s   = "asm",
    S   = "asm",
    inc = "asm",
  },
  pattern = {
    [".*%.asm"] = "asm",
    [".*%.s"]   = "asm",
    [".*%.S"]   = "asm",
  },
})

-- ── Custom file icons ──────────────────────────────────────────────────────
vim.api.nvim_create_autocmd("VimEnter", {
  once = true,
  callback = function()
    local ok, devicons = pcall(require, "nvim-web-devicons")
    if not ok then return end
    devicons.set_icon({
      asm = { icon = "", color = "#529aba", name = "Asm" },
      s   = { icon = "", color = "#529aba", name = "AsmS" },
      S   = { icon = "", color = "#529aba", name = "AsmSUpper" },
      inc = { icon = "", color = "#529aba", name = "AsmInc" },
    })
  end,
})

-- Use the Ansible language server only in playbooks and roles.
vim.filetype.add({
  pattern = {
    [".*/playbooks?/.*%.ya?ml"] = "yaml.ansible",
    [".*/roles/[^/]+/[^/]+/.*%.ya?ml"] = "yaml.ansible",
    [".*/playbook%.ya?ml"] = "yaml.ansible",
  },
})

require("config.embedded").setup()
require("config.codex").setup()
