-- Color scheme: change selected to any key below, then restart.
-- Only the chosen theme is installed. :Lazy clean removes unused ones.
local selected = 'onedark'
local themes = {
    onedark = {
        repo = 'navarasu/onedark.nvim', scheme = 'onedark',
        setup = function()
            require('onedark').setup({
                -- dark, darker, cool, deep, warm, warmer, light.
                style = 'dark', transparent = false,
                code_style = { comments = 'none', keywords = 'none', functions = 'none', strings = 'none', variables = 'none' },
                colors = {
                    -- Uncomment to restore original NeoDark background:
                    -- bg0 = '#202020',
                },
            })
        end,
    },
    -- Alternatives: select the corresponding key above.
    tokyonight = { repo = 'folke/tokyonight.nvim', scheme = 'tokyonight-moon' },
    catppuccin = { repo = 'catppuccin/nvim', name = 'catppuccin', scheme = 'catppuccin-mocha' },
    kanagawa = { repo = 'rebelot/kanagawa.nvim', scheme = 'kanagawa-dragon' },
    gruvbox = { repo = 'ellisonleao/gruvbox.nvim', scheme = 'gruvbox' },
    vscode = { repo = 'Mofiqul/vscode.nvim', scheme = 'vscode', setup = function() require('vscode').setup({ style = 'dark' }) end },
    neodark = { repo = 'KeitaNakamura/neodark.vim', scheme = 'neodark', setup = function() vim.g['neodark#background'] = '#202020' end },
    carbonfox = { repo = 'EdenEast/nightfox.nvim', scheme = 'carbonfox' },
    mellow = { repo = 'mellow-theme/mellow.nvim', scheme = 'mellow' },
}
local t = assert(themes[selected], 'Unknown theme: ' .. selected)
return { {
    t.repo, name = t.name, lazy = false, priority = 1000,
    config = function()
        if t.setup then t.setup() end
        vim.cmd.colorscheme(t.scheme)
    end,
} }
