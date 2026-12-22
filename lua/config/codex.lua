local M = {}

function M.context(buf, first, last)
  local lines = { "Review the following code and diagnostics.", vim.api.nvim_buf_get_name(buf), "" }
  vim.list_extend(lines, vim.api.nvim_buf_get_lines(buf, first - 1, last, false))
  for _, d in ipairs(vim.diagnostic.get(buf)) do
    if d.lnum >= first - 1 and d.lnum < last then
      table.insert(lines, ("Line %d: %s"):format(d.lnum + 1, d.message:gsub("\n", " ")))
    end
  end
  return lines
end

local function review(opts)
  local root = LazyVim.root()
  local lines = M.context(0, opts.line1, opts.line2)
  vim.cmd("botright new")
  vim.bo.buftype = "nofile"
  vim.bo.bufhidden = "wipe"
  vim.bo.swapfile = false
  vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
  vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = true })
  vim.keymap.set("n", "<leader>as", function()
    if vim.fn.executable("codex") == 0 then return vim.notify("Install Codex CLI first", vim.log.levels.ERROR) end
    local prompt = table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), "\n")
    if #prompt > 65536 then return vim.notify("Select a smaller range (64 KiB limit)") end
    if vim.fn.confirm("Send this buffer to Codex?", "&Send\n&Cancel", 2) ~= 1 then return end
    vim.cmd.close()
    Snacks.terminal.open({ "codex", "--", prompt }, { cwd = root })
  end, { buffer = true, desc = "Send review to Codex" })
  vim.notify("Edit or redact this draft. <leader>as to send, q to cancel.")
end

function M.setup()
  vim.api.nvim_create_user_command("CodexReview", review, { range = true })
  vim.keymap.set("x", "<leader>ar", ":CodexReview<cr>", { desc = "Draft Codex review" })
end

return M
