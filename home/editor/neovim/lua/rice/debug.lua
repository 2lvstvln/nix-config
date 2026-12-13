local dap = require("dap")
local dapui = require("dapui")

dapui.setup()
require("nvim-dap-virtual-text").setup({})

local signs = {
  DapBreakpoint = { "●", "DiagnosticError" },
  DapBreakpointCondition = { "◐", "DiagnosticWarn" },
  DapBreakpointRejected = { "○", "DiagnosticHint" },
  DapLogPoint = { "◆", "DiagnosticInfo" },
  DapStopped = { "▶", "DiagnosticOk" },
}
for name, s in pairs(signs) do
  vim.fn.sign_define(name, { text = s[1], texthl = s[2], linehl = "", numhl = "" })
end

dap.listeners.after.event_initialized["rice_dapui"] = function() dapui.open() end
dap.listeners.before.event_terminated["rice_dapui"] = function() dapui.close() end
dap.listeners.before.event_exited["rice_dapui"] = function() dapui.close() end

-- gdb speaks dap natively
dap.adapters.gdb = {
  type = "executable",
  command = "gdb",
  args = { "--interpreter=dap", "--eval-command", "set print pretty on" },
}

local function executable()
  return vim.fn.input("Executable: ", vim.fn.getcwd() .. "/", "file")
end

local native = {
  {
    name = "Launch",
    type = "gdb",
    request = "launch",
    program = executable,
    cwd = "${workspaceFolder}",
    stopAtBeginningOfMainSubprogram = false,
  },
  {
    name = "Attach to process",
    type = "gdb",
    request = "attach",
    pid = require("dap.utils").pick_process,
    cwd = "${workspaceFolder}",
  },
}
for _, ft in ipairs({ "c", "cpp", "rust", "zig", "asm", "nasm" }) do
  dap.configurations[ft] = native
end

dap.adapters.delve = {
  type = "server",
  port = "${port}",
  executable = { command = "dlv", args = { "dap", "-l", "127.0.0.1:${port}" } },
}
dap.configurations.go = {
  { type = "delve", name = "Debug file", request = "launch", program = "${file}" },
  { type = "delve", name = "Debug package", request = "launch", program = "${fileDirname}" },
  { type = "delve", name = "Debug test", request = "launch", mode = "test", program = "${file}" },
}

dap.adapters.coreclr = {
  type = "executable",
  command = "netcoredbg",
  args = { "--interpreter=vscode" },
}
dap.configurations.cs = {
  {
    type = "coreclr",
    name = "Launch",
    request = "launch",
    program = function()
      return vim.fn.input("DLL: ", vim.fn.getcwd() .. "/bin/Debug/", "file")
    end,
  },
}

-- python with debugpy comes from default.nix
if vim.g.rice_debugpy_python then
  require("dap-python").setup(vim.g.rice_debugpy_python)
end
