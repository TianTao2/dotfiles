-- ~/.config/nvim/lua/options.lua

-- Indentation
vim.opt.tabstop = 4 -- number of spaces a <Tab> displays
vim.opt.shiftwidth = 4 -- indentation width for >>, <<, ==, etc.
vim.opt.softtabstop = 4 -- spaces inserted/deleted when pressing Tab/Backspace
vim.opt.expandtab = true -- use spaces instead of literal tabs
vim.opt.smartindent = true

-- Line length
vim.opt.colorcolumn = "100"

-- Line numbers
vim.opt.number = true
vim.opt.relativenumber = true

-- Search
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.hlsearch = true
vim.opt.incsearch = true

-- Editing
vim.opt.wrap = false
vim.opt.cursorline = true
vim.opt.scrolloff = 8
vim.opt.sidescrolloff = 8

-- Splits
vim.opt.splitright = true
vim.opt.splitbelow = true

-- Undo
vim.opt.undofile = true

-- Clipboard
vim.opt.clipboard = "unnamedplus"

-- Misc.
vim.opt.mouse = "a"
vim.opt.termguicolors = true
vim.opt.signcolumn = "yes"
vim.opt.updatetime = 250

-- Make Nvim background inherit terminal opacity
vim.api.nvim_set_hl(0, "Normal", { bg = "NONE" })
