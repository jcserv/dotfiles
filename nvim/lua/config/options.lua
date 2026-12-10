-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- Rebind leader key from Space to Enter
vim.g.mapleader = "\r" -- \r is the Enter key
vim.g.maplocalleader = "\r"

-- Search settings for better Cmd+F experience
vim.opt.hlsearch = true -- Highlight search results
vim.opt.incsearch = true -- Show search matches as you type
vim.opt.ignorecase = true -- Case insensitive search
vim.opt.smartcase = true -- But case sensitive if search contains uppercase
