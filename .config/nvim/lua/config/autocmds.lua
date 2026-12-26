-- Automatic actions. Never reload a buffer with unsaved edits.
local group = vim.api.nvim_create_augroup('PersonalConfig', { clear = true })
-- C/C++: don't continue comments automatically on Enter.
vim.api.nvim_create_autocmd('FileType', {
    group = group, pattern = { 'c', 'cpp' },
    callback = function() vim.opt_local.formatoptions:remove('r') end,
})
-- Detect external edits when returning from tmux, shell, etc.
vim.api.nvim_create_autocmd({ 'FocusGained', 'BufEnter', 'CursorHold' }, {
    group = group,
    callback = function()
        if vim.fn.getcmdwintype() == '' and vim.api.nvim_get_mode().mode == 'n'
            and vim.bo.buftype == '' and not vim.bo.modified then
            vim.cmd('checktime')
        end
    end,
})
