-- Git without LSP. Fugitive commands plus inline hunk signs.
return {
    -- ,gg status; ,gb blame; ,gd diff. :Git log/commit/push also work.
    { 'tpope/vim-fugitive', cmd = { 'Git', 'Gdiffsplit' }, keys = {
        { '<leader>gg', '<cmd>Git<CR>', desc = 'Git status' },
        { '<leader>gb', '<cmd>Git blame<CR>', desc = 'Git blame' },
        { '<leader>gd', '<cmd>Gdiffsplit<CR>', desc = 'Git diff' },
    } },
    -- ]h/[h next/previous hunk; ,gp preview; ,gs stage; ,gr revert;
    -- ,gl toggle blame. [c/]c keep their native diff behavior.
    { 'lewis6991/gitsigns.nvim', event = { 'BufReadPre', 'BufNewFile' }, opts = {
        current_line_blame = false,
        on_attach = function(bufnr)
            local gs = require('gitsigns')
            local function map(key, fn, desc) vim.keymap.set('n', key, fn, { buffer = bufnr, desc = desc }) end
            map(']h', function() gs.nav_hunk('next') end, 'Next Git hunk')
            map('[h', function() gs.nav_hunk('prev') end, 'Previous Git hunk')
            map('<leader>gp', gs.preview_hunk, 'Preview hunk')
            map('<leader>gs', gs.stage_hunk, 'Stage hunk')
            map('<leader>gr', gs.reset_hunk, 'Revert hunk')
            map('<leader>gl', gs.toggle_current_line_blame, 'Toggle inline blame')
            map("<leader>gt", gs.toggle_signs, "Toggle Git signs")  -- ,gt: toggle Git change indicators in the sign column.
        end,
    } },
}
