-- Debug Adapter Protocol
return {
  "mfussenegger/nvim-dap",
  config = function()
    local dap = require "dap"

    dap.adapters.codelldb = {
      type = "executable",
      command = "codelldb",
    }

    dap.configurations.c = {
      {
        name = "Launch executable",
        type = "codelldb",
        request = "launch",
        program = function() return vim.fn.input("Executable: ", vim.fn.getcwd() .. "/", "file") end,
        cwd = "${workspaceFolder}",
      },
    }

    dap.configurations.cpp = dap.configurations.c
  end,
}
