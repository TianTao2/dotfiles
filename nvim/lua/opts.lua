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
vim.opt.foldlevelstart = 99 -- This is so that treesitter-folding starts files expanded (rather than folded)

-- Make Nvim background inherit terminal opacity
vim.api.nvim_set_hl(0, "Normal", { bg = "NONE" })

-- Neovide
if vim.g.neovide then
  vim.o.guifont = "JetBrainsMono Nerd Font Mono:h9"

  vim.opt.linespace = 0
  vim.g.neovide_scale_factor = 1.0
  vim.g.neovide_floating_shadow = false

  vim.g.neovide_opacity = 1.0
  vim.g.neovide_normal_opacity = 1.0

  vim.g.neovide_cursor_antialiasing = true

  vim.g.neovide_position_animation_length = 0.1
  vim.g.neovide_scroll_animation_length = 0.1

  vim.g.neovide_progress_bar_enabled = true
  vim.g.neovide_progress_bar_height = 5.0
  vim.g.neovide_progress_bar_animation_speed = 200.0
  vim.g.neovide_progress_bar_hide_delay = 0.2

  vim.g.neovide_cursor_animation_length = 0.1
  vim.g.neovide_cursor_short_animation_length = 0.04
  vim.g.neovide_cursor_trail_size = 1.0
end
