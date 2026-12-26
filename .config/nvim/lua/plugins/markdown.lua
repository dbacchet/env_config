-- Browser Markdown preview (sammaji fork). ,mp open, ,ms stop,
-- ,mt toggle. The upstream build.lua downloads its prebuilt server.
-- No Node.js needed on supported platforms.
return { {
    'sammaji/markdown-preview.nvim', ft = { 'markdown' }, opts = {},
    cmd = { 'MarkdownPreview', 'MarkdownPreviewStop', 'MarkdownPreviewToggle' },
    keys = {
        { '<leader>mp', '<cmd>MarkdownPreview<CR>', ft = 'markdown', desc = 'Markdown preview' },
        { '<leader>ms', '<cmd>MarkdownPreviewStop<CR>', ft = 'markdown', desc = 'Stop preview' },
        { '<leader>mt', '<cmd>MarkdownPreviewToggle<CR>', ft = 'markdown', desc = 'Toggle preview' },
    },
} }
