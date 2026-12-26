-- Core Neovim settings, independent from ~/.vimrc.
local o = vim.opt
-- Indentation: four spaces; C/C++ namespace/access preferences.
o.tabstop = 4
o.shiftwidth = 4
o.softtabstop = 4
o.expandtab = true
o.autoindent = true
o.cino = 'N-s,g0'
-- Display, gutter and global statusline (lualine).
o.background = 'dark'
o.termguicolors = true
o.number = true
o.relativenumber = true
o.cursorline = true
o.colorcolumn = '120'
o.signcolumn = 'yes'
o.wrap = false
o.laststatus = 3
o.showmode = false
o.winborder = 'rounded'
o.list = true
o.listchars = { tab = '» ', trail = '·', nbsp = '␣' }
-- Scrolling, splits and jump history.
o.scrolloff = 5
o.sidescrolloff = 8
o.smoothscroll = true
o.splitbelow = true
o.splitright = true
o.splitkeep = 'screen'
o.jumpoptions = 'stack'
-- Incremental search and live substitution preview.
o.incsearch = true
o.hlsearch = true
o.ignorecase = true
o.smartcase = true
o.inccommand = 'nosplit'
-- State: native XDG paths, swap and persistent undo enabled.
o.backup = false
o.writebackup = true
o.swapfile = true
o.undofile = true
o.undolevels = 10000
o.autoread = true
o.hidden = true
o.confirm = true
-- Unified clipboard. y/yy copy, d/dd/x cut; "_dd discards.
-- :checkhealth vim.provider diagnoses missing clipboard support.
o.clipboard = 'unnamedplus'
-- Mouse and keyboard latency.
o.mouse = 'a'
o.timeoutlen = 500
o.ttimeoutlen = 50
o.updatetime = 250
-- Native insert completion only: Ctrl-N/P words, Ctrl-X Ctrl-F
-- filenames, Ctrl-X Ctrl-L lines. No LSP or completion plugin.
o.completeopt = { 'menu', 'menuone', 'noselect' }
o.pumheight = 12
-- Start with folds open; no forced Tree-sitter indentation/folds.
o.foldlevel = 99
o.foldlevelstart = 99
