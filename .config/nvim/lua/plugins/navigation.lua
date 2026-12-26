-- File explorer, fuzzy search, tmux navigation.
return {
    -- NERDTree: ,t/F7 toggle; ,bf reveal current file.
    -- In tree: o/Enter open, s vertical split, i horizontal split,
    -- t tab, m file menu, I hidden files, R refresh, q close.
    { 'preservim/nerdtree',
        init = function()
            vim.g.NERDTreeWinSize = 32
            vim.g.NERDTreeShowHidden = 1
            vim.g.NERDTreeMinimalUI = 1
        end,
        cmd = { 'NERDTree', 'NERDTreeToggle', 'NERDTreeFind' },
        keys = {
            { '<leader>t', '<cmd>NERDTreeToggle<CR>', desc = 'Toggle explorer' },
            { '<F7>', '<cmd>NERDTreeToggle<CR>', desc = 'Toggle explorer' },
            { '<leader>bf', '<cmd>NERDTreeFind<CR>', desc = 'Reveal file' },
        },
    },
    -- FZF-Lua: Ctrl-P files, Ctrl-B buffers; ,fg live grep, ,fw word,
    -- ,fr recent files, ,fl buffer lines, ,fc commands, ,fk mappings,
    -- ,fh help. Inside picker: Ctrl-S split, Ctrl-V vsplit, Ctrl-T tab.
    { 'ibhagwan/fzf-lua',
        dependencies = { { 'nvim-tree/nvim-web-devicons', enabled = vim.g.dotfiles_icons ~= false } },
        cmd = 'FzfLua',
        opts = function()
            local actions = require('fzf-lua.actions')
            return {
                files = { file_icons = vim.g.dotfiles_icons ~= false },
                buffers = { file_icons = vim.g.dotfiles_icons ~= false },
                grep = { file_icons = vim.g.dotfiles_icons ~= false },
                winopts = { height = 0.85, width = 0.90, preview = { layout = 'flex' } },
                actions = { files = {
                    true, -- inherit Enter and all other default actions
                    ['ctrl-s'] = actions.file_split,
                    ['ctrl-v'] = actions.file_vsplit,
                    ['ctrl-t'] = actions.file_tabedit,
                } },
            }
        end,
        keys = {
            { '<C-p>', '<cmd>FzfLua files<CR>', desc = 'Find files' },
            { '<C-b>', '<cmd>FzfLua buffers<CR>', desc = 'Find buffers' },
            { '<leader>fg', '<cmd>FzfLua live_grep<CR>', desc = 'Search file contents' },
            { '<leader>fw', '<cmd>FzfLua grep_cword<CR>', desc = 'Search current word' },
            { '<leader>fr', '<cmd>FzfLua oldfiles<CR>', desc = 'Recent files' },
            { '<leader>fl', '<cmd>FzfLua blines<CR>', desc = 'Search buffer lines' },
            { '<leader>fc', '<cmd>FzfLua commands<CR>', desc = 'Search commands' },
            { '<leader>fk', '<cmd>FzfLua keymaps<CR>', desc = 'Search shortcuts' },
            { '<leader>fh', '<cmd>FzfLua helptags<CR>', desc = 'Search help' },
        },
    },
    -- Ctrl-H/J/K/L cross between editor windows and tmux panes.
    -- Ctrl-\ returns to the previous split. Requires tmux bindings.
    { 'christoomey/vim-tmux-navigator', lazy = false },
}
