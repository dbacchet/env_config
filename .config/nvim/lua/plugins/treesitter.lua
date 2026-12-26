-- Tree-sitter main branch: Neovim 0.12+, CLI >= 0.26.1, compiler.
-- :InstallParsers installs the recommended set; :TSInstall cpp adds one.
-- :TSUpdate updates installed parsers. No downloads on ordinary startup.
-- Keep native indentation and regex syntax fallback for missing parsers.
local parsers = { 'c', 'cpp', 'python', 'lua', 'bash', 'json', 'yaml', 'toml',
    'cmake', 'markdown', 'markdown_inline', 'html', 'javascript', 'typescript', 'vim', 'vimdoc' }
return { {
    'nvim-treesitter/nvim-treesitter', branch = 'main', lazy = false, build = ':TSUpdate',
    config = function()
        local ts = require('nvim-treesitter')
        ts.setup({})
        vim.api.nvim_create_user_command('InstallParsers', function()
            ts.install(parsers):wait(300000)
            -- Verify actual parser availability (also catches failed downloads).
            local missing = {}
            for _, lang in ipairs(parsers) do
                local ok, loaded = pcall(vim.treesitter.language.add, lang)
                if not ok or not loaded then table.insert(missing, lang) end
            end
            if #missing > 0 then error('Missing Tree-sitter parsers: ' .. table.concat(missing, ', ')) end
        end, { desc = 'Install recommended syntax parsers' })
        local group = vim.api.nvim_create_augroup('PersonalTreesitter', { clear = true })
        vim.api.nvim_create_autocmd('FileType', { group = group, callback = function(args)
            if vim.bo[args.buf].buftype == '' then pcall(vim.treesitter.start, args.buf) end
        end })
    end,
} }
