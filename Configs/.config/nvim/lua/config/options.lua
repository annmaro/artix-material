-- Leader keys must be set before lazy.nvim loads plugins
vim.g.mapleader = " "
vim.g.maplocalleader = " "

local opt = vim.opt

-- Line numbers
opt.number = true
opt.relativenumber = true

-- Indentation
opt.smartindent = true
opt.shiftwidth = 2
opt.tabstop = 2
opt.softtabstop = 2
opt.expandtab = true

-- UI & Display
opt.termguicolors = true
opt.signcolumn = "yes"
opt.updatetime = 250
opt.completeopt = "menu,menuone,noselect"
opt.foldlevel = 99
opt.foldcolumn = "auto:1"
opt.mousescroll = "ver:1,hor:1"
opt.fillchars = {
  eob = "‿",
  fold = " ",
  foldopen = "▼",
  foldsep = "⸽",
  foldclose = "⏵",
}

-- Wrapping
opt.wrap = false
opt.linebreak = true
opt.breakindent = true

-- Persistence & Clipboard
opt.undofile = true
opt.clipboard = "unnamedplus"

-- Soft-wrap markdown and text files
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "markdown", "text" },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true
    vim.opt_local.breakindent = true
  end,
})
