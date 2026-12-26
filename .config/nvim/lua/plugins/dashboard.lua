-- Startify: original cow + random fortune; project-local recent files.
-- ,bs or :Startify reopen dashboard; number/Enter open entry; q quit.
-- :SSave, :SLoad, :SDelete, :SClose manage sessions manually.
return { {
    'mhinz/vim-startify', lazy = false,
    init = function()
        vim.g.startify_custom_header = 'startify#pad(startify#fortune#cowsay())'
        vim.g.startify_fortune_use_unicode = 0 -- 1 for Unicode speech box
        vim.g.startify_files_number = 10
        vim.g.startify_lists = { { type = 'dir', header = { '   MRU (current directory)' } } }
        vim.g.startify_change_to_dir = 0
        vim.g.startify_change_to_vcs_root = 0
        vim.g.startify_session_autoload = 0
        vim.g.startify_session_persistence = 0
        local sessions = vim.fn.stdpath('state') .. '/sessions'
        vim.fn.mkdir(sessions, 'p')
        vim.g.startify_session_dir = sessions
        vim.g.startify_custom_footer = {}
    end,
    keys = { { '<leader>bs', '<cmd>Startify<CR>', desc = 'Startup dashboard' } },
} }
