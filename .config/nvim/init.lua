-- Neovim only. Standard Vim uses ~/.vimrc independently.
-- Target Neovim 0.12+; no LSP, external completion or AI in v1.
if vim.fn.has('nvim-0.12') ~= 1 then
    error('This configuration requires Neovim 0.12 or newer.')
end
vim.g.mapleader = ','
vim.g.maplocalleader = ','
-- Set false if your terminal has no Nerd Font (plain text icons).
vim.g.dotfiles_icons = true
require('config.options')
require('config.keymaps')
require('config.autocmds')
require('config.lazy')
