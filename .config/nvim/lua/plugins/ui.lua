-- Statusline, buffer tabs, and shortcut discovery (no LSP).
-- Set vim.g.dotfiles_icons = false in init.lua if no Nerd Font.
local use_icons = vim.g.dotfiles_icons ~= false
return {
    { 'nvim-tree/nvim-web-devicons', opts = {}, enabled = use_icons },
    -- Lualine: mode, branch/diff, filename, filetype, cursor position.
    { 'nvim-lualine/lualine.nvim',
        dependencies = { { 'nvim-tree/nvim-web-devicons', enabled = use_icons } },
        opts = {
            options = { theme = 'auto', globalstatus = true, icons_enabled = use_icons },
            sections = {
                lualine_a = { 'mode' }, lualine_b = { 'branch', 'diff' },
                lualine_c = { { 'filename', path = 1 } },
                lualine_x = { 'encoding', 'fileformat', 'filetype' },
                lualine_y = { 'progress' }, lualine_z = { 'location' },
            },
        },
    },
    -- Buffer tabs. ,h/,l cycle buffers; ,bb closes without losing splits.
    { 'akinsho/bufferline.nvim',
        dependencies = { { 'nvim-tree/nvim-web-devicons', enabled = use_icons } },
        opts = { options = {
            mode = 'buffers', diagnostics = false, always_show_bufferline = true,
            show_buffer_icons = use_icons, show_buffer_close_icons = false, show_close_icon = false,
            offsets = { { filetype = 'nerdtree', text = 'Explorer', text_align = 'left', separator = true } },
        } },
    },
    -- Which-key: press comma, then wait for the shortcut menu.
    { 'folke/which-key.nvim', event = 'VeryLazy',
        opts = { preset = 'modern', icons = { mappings = use_icons, rules = use_icons }, spec = {
            { '<leader>b', group = 'Buffers / dashboard' },
            { '<leader>f', group = 'Find / format' },
            { '<leader>g', group = 'Git' },
            { '<leader>m', group = 'Markdown' },
            { '<leader>c', group = 'Quickfix' },
        } },
    },
}
