local M = {}

function M.arduino_cmd(root)
  local cmd = { "arduino-language-server", "-cli", "arduino-cli", "-clangd", "clangd" }
  local config = vim.fn.expand("~/.arduino15/arduino-cli.yaml")
  if vim.fn.filereadable(config) == 1 then vim.list_extend(cmd, { "-cli-config", config }) end
  -- Let the server use the sketch's default_fqbn, including board options.
  if not root or vim.fn.filereadable(root .. "/sketch.yaml") == 0 then
    vim.list_extend(cmd, { "-fqbn", vim.env.ARDUINO_FQBN or "arduino:avr:uno" })
  end
  return cmd
end

function M.project(path)
  for dir in vim.fs.parents(path) do
    if vim.uv.fs_stat(dir .. "/sdkconfig") or vim.uv.fs_stat(dir .. "/sdkconfig.defaults") then
      return "esp", dir
    end
    local cmake = dir .. "/CMakeLists.txt"
    if vim.fn.filereadable(cmake) == 1 then
      for _, line in ipairs(vim.fn.readfile(cmake)) do
        if line:find("tools/cmake/project.cmake", 1, true) then return "esp", dir end
      end
    end
    if vim.fn.globpath(dir, "*.ioc") ~= "" or vim.fn.globpath(dir, "[Ss][Tt][Mm]32*.ld") ~= "" then
      return "stm32", dir
    end
    if vim.uv.fs_stat(dir .. "/.git") then break end
  end
end

local function terminal(cmd, root)
  if vim.fn.executable(cmd[1]) == 0 then
    return vim.notify("Missing executable: " .. cmd[1], vim.log.levels.ERROR)
  end
  Snacks.terminal.open(cmd, { cwd = root, auto_close = false })
end

local function project_root(kind)
  local detected, root = M.project(vim.api.nvim_buf_get_name(0))
  if detected == kind then return root end
  return vim.fs.root(0, { ".git" }) or vim.fn.getcwd()
end

local function idf(action, port)
  local root = project_root("esp")
  local cmd = { "idf.py" }
  if port ~= "" then vim.list_extend(cmd, { "-p", port }) end
  table.insert(cmd, action)
  if action == "flash" and vim.fn.confirm("Flash ESP device from " .. root .. "?", "&Yes\n&Cancel", 2) ~= 1 then
    return
  end
  if vim.fn.executable("idf.py") == 0 then
    local export = vim.fn.expand("~/esp/esp-idf/export.sh")
    if vim.fn.filereadable(export) == 0 then return vim.notify("Activate ESP-IDF first", vim.log.levels.ERROR) end
    cmd = vim.list_extend({ "bash", "-c", 'source "$1" && shift && exec "$@"', "idf", export }, cmd)
  end
  terminal(cmd, root)
end

local function debug_elf(path)
  local elf = vim.fn.fnamemodify(path, ":p")
  if vim.fn.filereadable(elf) == 0 then return vim.notify("Select a firmware ELF", vim.log.levels.ERROR) end
  terminal({ "arm-none-eabi-gdb", "-nx", "-ex", "target extended-remote localhost:4242", elf }, vim.fs.dirname(elf))
end

function M.setup()
  local command = vim.api.nvim_create_user_command
  command("EmbeddedProject", function()
    local kind, root = M.project(vim.api.nvim_buf_get_name(0))
    vim.notify(kind and (kind .. " — " .. root) or "No ESP-IDF or STM32 project detected")
  end, {})
  for _, action in ipairs({ "build", "flash", "monitor" }) do
    local name = "Idf" .. action:gsub("^%l", string.upper)
    command(name, function(opts) idf(action, opts.args) end, { nargs = action == "build" and 0 or "?" })
  end
  command("Stm32Server", function()
    terminal({ "st-util", "--no-reset", "--multi" }, project_root("stm32"))
  end, {})
  command("Stm32Debug", function(opts)
    if opts.args ~= "" then return debug_elf(opts.fargs[1]) end
    local files = vim.fn.globpath(project_root("stm32"), "build/**/*.elf", false, true)
    vim.ui.select(files, { prompt = "Firmware ELF" }, function(file)
      if file then debug_elf(file) end
    end)
  end, { nargs = "?", complete = "file" })
end

return M
