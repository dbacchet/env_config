-- Core shortcuts; plugin-specific bindings are in lua/plugins/.
local map = vim.keymap.set
-- General editing: ; command, jk/kj escape, Enter clear search.
map('n', ';', ':', { desc = 'Command mode' })
map('i', 'jk', '<Esc>', { desc = 'Escape' })
map('i', 'kj', '<Esc>', { desc = 'Escape' })
map('n', '<CR>', '<cmd>nohlsearch<CR><CR>', { silent = true, desc = 'Clear search and move' })
-- Ctrl-S saves in normal, insert and visual mode.
map('n', '<C-s>', '<cmd>write<CR>', { desc = 'Save' })
map('i', '<C-s>', '<C-o><cmd>write<CR>', { desc = 'Save' })
map('x', '<C-s>', '<Esc><cmd>write<CR>', { desc = 'Save' })
for name, command in pairs({ W = 'write', Q = 'quit', WQ = 'wq', Wq = 'wq' }) do
    vim.api.nvim_create_user_command(name, command, { force = true })
end
-- p/P now use gp/gP in normal and visual modes; no leader aliases.
-- Native terminal paste and insert-mode paste are unaffected.
map({ 'n', 'x' }, 'p', 'gp', { desc = 'Paste after, advance cursor' })
map({ 'n', 'x' }, 'P', 'gP', { desc = 'Paste before, advance cursor' })
-- Buffers: ,n new; ,h/,l previous/next; ,bl list; ,bb in editing.lua.
map('n', '<leader>n', '<cmd>enew<CR>', { desc = 'New buffer' })
map('n', '<leader>h', '<cmd>bprevious<CR>', { desc = 'Previous buffer' })
map('n', '<leader>l', '<cmd>bnext<CR>', { desc = 'Next buffer' })
map('n', '<leader>bl', '<cmd>ls<CR>', { desc = 'List buffers' })
-- Preserve selection after indenting; center navigation.
map('x', '<', '<gv')
map('x', '>', '>gv')
map('n', 'n', 'nzzzv')
map('n', 'N', 'Nzzzv')
map('n', '<C-d>', '<C-d>zz')
map('n', '<C-u>', '<C-u>zz')
-- Native commenting: gcc/gc, plus legacy Ctrl-/ twice.
-- Ctrl-_ and Ctrl-/ may be aliases in terminals; same action.
for _, key in ipairs({ '<C-_>', '<C-/>' }) do
    map('n', key .. key, 'gcc', { remap = true, desc = 'Comment line' })
    map('x', key .. key, 'gc', { remap = true, desc = 'Comment selection' })
end
-- F2 removes trailing whitespace, preserving cursor and search.
map('n', '<F2>', function()
    local view = vim.fn.winsaveview()
    vim.cmd([[keeppatterns %s/\s\+$//e]])
    vim.fn.winrestview(view)
end, { desc = 'Trim trailing whitespace' })
-- Quickfix: [q/]q navigate, ,co/,cc open/close.
map('n', '[q', '<cmd>cprevious<CR>', { desc = 'Previous quickfix' })
map('n', ']q', '<cmd>cnext<CR>', { desc = 'Next quickfix' })
map('n', '<leader>co', '<cmd>copen<CR>', { desc = 'Open quickfix' })
map('n', '<leader>cc', '<cmd>cclose<CR>', { desc = 'Close quickfix' })
-- Esc Esc leaves integrated terminal input mode. F3 reserved.
map('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Leave terminal input' })
