-- Only plugin manager. :Lazy install/update/restore/clean/profile.
-- First launch downloads plugins; subsequent updates are manual.
local path = vim.fn.stdpath('data') .. '/lazy/lazy.nvim'
if not vim.uv.fs_stat(path) then
    local output = vim.fn.system({ 'git', 'clone', '--filter=blob:none',
        '--branch=stable', 'https://github.com/folke/lazy.nvim.git', path })
    if vim.v.shell_error ~= 0 then error('lazy.nvim bootstrap failed:\n' .. output) end
end
vim.opt.rtp:prepend(path)
require('lazy').setup({
    spec = { { import = 'plugins' } },
    lockfile = vim.fn.stdpath('config') .. '/lazy-lock.json',
    checker = { enabled = false }, -- no background update checks
    local_spec = false, -- no project-local lazy specs
    install = { colorscheme = { 'habamax' } },
    -- Keep bundled netrw available as a fallback.
})
