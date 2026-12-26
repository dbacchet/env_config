-- Editing tools: no LSP, no external completion, no autoformatting.
return {
    -- Auto-close brackets/quotes when typing (no completion dependency).
    { 'windwp/nvim-autopairs', event = 'InsertEnter', opts = {} },
    -- Alt-H/J/K/L move a line (normal) or selection (visual).
    { 'nvim-mini/mini.move', opts = {} },
    -- ,bb close buffer and preserve layout; never force discard edits.
    { 'nvim-mini/mini.bufremove', keys = {
        { '<leader>bb', function() require('mini.bufremove').delete(0, false) end, desc = 'Close buffer' },
    } },
    -- Surround: cs"' change quotes, ds" remove quotes, ysiw) wrap word,
    -- S" in visual mode wraps selection in quotes.
    { 'tpope/vim-surround', lazy = false },
    -- Multiple cursors: normal Ctrl-N selects occurrences; Esc exits.
    { 'mg979/vim-visual-multi', branch = 'master', init = function() vim.g.VM_theme = 'spacegray' end },
    -- ga in visual mode; gaip= aligns a paragraph on equals signs.
    { 'junegunn/vim-easy-align', keys = {
        { 'ga', '<Plug>(EasyAlign)', mode = { 'n', 'x' }, desc = 'Align text' },
    } },
    -- F6: visualize undo branches (persistent undo enabled in options).
    { 'mbbill/undotree', cmd = 'UndotreeToggle', keys = {
        { '<F6>', '<cmd>UndotreeToggle<CR>', desc = 'Toggle undo tree' },
    } },
    -- ,fm: manual format; :ConformInfo checks executable availability.
    -- External formatters optional, no format-on-save or LSP fallback.
    { 'stevearc/conform.nvim', cmd = 'ConformInfo', opts = {
        formatters_by_ft = {
            c = { 'clang_format' }, cpp = { 'clang_format' },
            python = { 'ruff_format' }, lua = { 'stylua' }, sh = { 'shfmt' },
            json = { 'prettier' }, yaml = { 'prettier' },
            javascript = { 'prettier' }, typescript = { 'prettier' },
        },
    }, keys = {
        { '<leader>fm', function() require('conform').format({ async = true, lsp_format = 'never' }) end,
            mode = { 'n', 'x' }, desc = 'Format code' },
    } },
}
