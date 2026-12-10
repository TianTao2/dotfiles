vim.g.mapleader = " "

-- Toggle explorer/buffer
vim.keymap.set("n", "<leader>o", function()
  local explorer = Snacks.picker.get({ source = "explorer" })[1]

  if not explorer then
    Snacks.explorer()
  elseif explorer:is_focused() then
    vim.cmd "wincmd p"
  else
    explorer:focus()
  end
end, { desc = "Switch focus between editor and explorer" })

-- Telescope keybinds
local builtin = require "telescope.builtin"
vim.keymap.set("n", "<leader>ff", builtin.find_files, { desc = "Telescope: Find files" })
vim.keymap.set("n", "<leader>fg", builtin.live_grep, { desc = "Telescope: Live grep" })
vim.keymap.set("n", "<leader>fb", builtin.buffers, { desc = "Telescope: Buffers" })
vim.keymap.set("n", "<leader>fh", builtin.help_tags, { desc = "Telescope: Search Help tags" })

-- Treesitter-objects keybinds
vim.keymap.set(
  { "x", "o" },
  "if",
  function() require("nvim-treesitter-textobjects.select").select_textobject("@function.inner", "textobjects") end,
  { desc = "Inside function" }
)

vim.keymap.set(
  { "x", "o" },
  "af",
  function() require("nvim-treesitter-textobjects.select").select_textobject("@function.outer", "textobjects") end,
  { desc = "Around function" }
)

vim.keymap.set(
  "n",
  "[f",
  function() require("nvim-treesitter-textobjects.move").goto_previous_start("@function.outer", "textobjects") end,
  { desc = "Previous function" }
)

vim.keymap.set(
  "n",
  "]f",
  function() require("nvim-treesitter-textobjects.move").goto_next_start("@function.outer", "textobjects") end,
  { desc = "Next function" }
)

-- DAP keybinds
vim.keymap.set("n", "<leader>db", function() require("dap").toggle_breakpoint() end, { desc = "Toggle breakpoint" })
vim.keymap.set("n", "<F5>", function() require("dap").continue() end, { desc = "Start or continue debugging" })
vim.keymap.set("n", "<F10>", function() require("dap").step_over() end, { desc = "Step over" })
vim.keymap.set("n", "<F11>", function() require("dap").step_into() end, { desc = "Step into" })
vim.keymap.set("n", "<F12>", function() require("dap").step_out() end, { desc = "Step out" })
vim.keymap.set("n", "<leader>dr", function() require("dap").repl.toggle() end, { desc = "Toggle debug REPL" })
vim.keymap.set("n", "<leader>dt", function() require("dap").terminate() end, { desc = "Stop debugging" })
