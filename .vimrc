" ============================================================
" STANDARD VIM ONLY (macOS / Linux, Vim 8/9)
" Neovim does NOT read this file. Its independent configuration:
"   ~/.config/nvim/init.lua (or $XDG_CONFIG_HOME/nvim/init.lua)
"   ~/.config/nvim/lua/config/ and lua/plugins/
" In the env_config checkout these are linked from ~/.env_config/.config/nvim.
" :EditNeovimConfig opens the Neovim entry point from Vim.
" No plugin manager. Optional packages: :InstallVimExtras
" ============================================================
set nocompatible
set encoding=utf-8
let mapleader = ','
let maplocalleader = ','
command! EditNeovimConfig execute 'edit ' . fnameescape((empty($XDG_CONFIG_HOME) ? expand('~/.config') : $XDG_CONFIG_HOME) . '/nvim/init.lua')

" --- Editing / C++ indentation ------------------------------
filetype plugin indent on
syntax enable
set tabstop=4 shiftwidth=4 softtabstop=4 expandtab autoindent
set nowrap cino=N-s,g0

" --- Appearance: bundled theme, no downloads -----------------
set background=dark number relativenumber cursorline
set colorcolumn=120 signcolumn=yes laststatus=2 ruler showmode
if exists('+termguicolors')
    set termguicolors
endif
colorscheme desert
" Alternatives: slate, industry, evening, habamax (newer Vim).
set list listchars=tab:»\ ,trail:·,nbsp:␣
set statusline=%f\ %m%r%h%w%=%y\ %l:%c\ %p%%

" --- Search, splits, file completion -------------------------
set scrolloff=5 sidescrolloff=8 splitbelow splitright mouse=a
set incsearch hlsearch ignorecase smartcase wildmenu
set wildmode=longest:full,full
set path+=**
set wildignore+=*/.git/*,*/node_modules/*,*/__pycache__/*
if executable('rg')
    set grepprg=rg\ --vimgrep\ --smart-case
    set grepformat=%f:%l:%c:%m
endif

" --- Files: no persistent undo, no swap -----------------------
" Undo works during the session; no swap-based crash recovery.
" viminfo stays enabled for command history and recent files.
set nobackup writebackup noswapfile noundofile undolevels=1000
set autoread hidden confirm

" --- Unified clipboard and paste -----------------------------
" y/yy copy; d/dd/x cut; "_dd discards; "0p uses last yank.
" Requires a clipboard-capable Vim build and working provider.
if has('unnamedplus')
    set clipboard=unnamedplus
elseif has('clipboard')
    set clipboard=unnamed
endif
" p/P paste after/before and move cursor past pasted text.
" Native gp/gP remain available. Insert/terminal paste unchanged.
nnoremap p gp
nnoremap P gP
xnoremap p gp
xnoremap P gP

" --- Keys: ; command, jk/kj escape, Ctrl-S save ----------------
set timeout timeoutlen=500 ttimeout ttimeoutlen=50
set backspace=indent,eol,start
nnoremap ; :
inoremap jk <Esc>
inoremap kj <Esc>
nnoremap <silent> <CR> :nohlsearch<CR><CR>
nnoremap <silent> <C-s> :write<CR>
inoremap <silent> <C-s> <C-o>:write<CR>
xnoremap <silent> <C-s> <Esc>:write<CR>
command! W write
command! Q quit
command! WQ wq
command! Wq wq
" Keep selection after indent; center search and half-page jumps.
xnoremap < <gv
xnoremap > >gv
nnoremap n nzzzv
nnoremap N Nzzzv
nnoremap <C-d> <C-d>zz
nnoremap <C-u> <C-u>zz

" --- Buffers / windows --------------------------------------
" ,n new; ,h/,l previous/next; ,bb close; ,bl list.
nnoremap <leader>n :enew<CR>
nnoremap <leader>h :bprevious<CR>
nnoremap <leader>l :bnext<CR>
nnoremap <leader>bb :bdelete<CR>
nnoremap <leader>bl :ls<CR>
" Ctrl-H/J/K/L and Ctrl-\: local splits, or tmux when installed.
" Dispatch dynamically so native package load order is irrelevant.
let g:tmux_navigator_no_mappings = 1
function! s:Navigate(direction, fallback) abort
    if exists(':TmuxNavigate' . a:direction) == 2
        execute 'TmuxNavigate' . a:direction
    else
        execute 'normal! ' . "\<C-w>" . a:fallback
    endif
endfunction
nnoremap <silent> <C-h> :call <SID>Navigate('Left','h')<CR>
nnoremap <silent> <C-j> :call <SID>Navigate('Down','j')<CR>
nnoremap <silent> <C-k> :call <SID>Navigate('Up','k')<CR>
nnoremap <silent> <C-l> :call <SID>Navigate('Right','l')<CR>
nnoremap <silent> <C-\> :call <SID>Navigate('Previous','p')<CR>

" --- Native search / quickfix -------------------------------
" Ctrl-P find (Tab completes); Ctrl-B list/select buffer.
" ,fr recent files; ,fg grep (rg if installed).
nnoremap <C-p> :find<Space>
nnoremap <C-b> :ls<CR>:buffer<Space>
nnoremap <leader>fr :browse oldfiles<CR>
nnoremap <leader>fg :grep<Space>
" ,co/,cc open/close quickfix; [q/]q previous/next result.
nnoremap <leader>co :copen<CR>
nnoremap <leader>cc :cclose<CR>
nnoremap [q :cprevious<CR>
nnoremap ]q :cnext<CR>

" --- File explorer: NERDTree if installed, otherwise netrw ---
" ,t/F7 toggle; ,bf reveal file (netrw: browse its directory).
let g:netrw_liststyle = 3
let g:netrw_banner = 0
let g:netrw_winsize = 25
let g:NERDTreeWinSize = 32
let g:NERDTreeShowHidden = 1
function! s:Explorer(reveal) abort
    if exists(':NERDTreeToggle') == 2
        if a:reveal | NERDTreeFind | else | NERDTreeToggle | endif
    elseif exists(':Lexplore') == 2
        if a:reveal
            execute 'Lexplore ' . fnameescape(empty(expand('%:p')) ? getcwd() : expand('%:p:h'))
        else
            Lexplore
        endif
    else
        echo 'No explorer available; check your Vim runtime.'
    endif
endfunction
nnoremap <silent> <leader>t :call <SID>Explorer(0)<CR>
nnoremap <silent> <F7> :call <SID>Explorer(0)<CR>
nnoremap <silent> <leader>bf :call <SID>Explorer(1)<CR>

" --- Optional packages: install explicitly, never at startup --
" Git + network required. Native Vim 8+ package loading.
" :InstallNerdTree / :InstallTmuxNavigator / :InstallVimExtras
" Restart Vim afterward. Existing packages are not overwritten.
function! s:InstallPackage(name, url) abort
    if !executable('git') | throw 'Git must be installed first.' | endif
    let l:root = expand('~/.vim/pack/vendor/start')
    let l:dest = l:root . '/' . a:name
    if isdirectory(l:dest . '/.git')
        echom a:name . ' already installed.'
        return
    endif
    if getftype(l:dest) !=# '' | throw 'Destination exists: ' . l:dest | endif
    call mkdir(l:root, 'p')
    let l:tmp = l:root . '/.install-' . a:name . '-' . fnamemodify(tempname(), ':t')
    try
        let l:output = system('git clone --depth 1 ' . shellescape(a:url) . ' ' . shellescape(l:tmp) . ' 2>&1')
        if v:shell_error != 0 | throw 'Clone failed: ' . l:output | endif
        if isdirectory(l:tmp . '/doc')
            execute 'helptags ' . fnameescape(l:tmp . '/doc')
        endif
        if rename(l:tmp, l:dest) != 0
            throw 'Could not move installed package into place: ' . l:dest
        endif
    finally
        if isdirectory(l:tmp) | call delete(l:tmp, 'rf') | endif
    endtry
    echom a:name . ' installed. Restart Vim.'
endfunction
function! s:InstallNerdTree() abort
    call s:InstallPackage('nerdtree', 'https://github.com/preservim/nerdtree.git')
endfunction
function! s:InstallTmuxNavigator() abort
    call s:InstallPackage('vim-tmux-navigator', 'https://github.com/christoomey/vim-tmux-navigator.git')
endfunction
function! s:InstallExtras() abort
    call s:InstallNerdTree()
    call s:InstallTmuxNavigator()
endfunction
command! InstallNerdTree call <SID>InstallNerdTree()
command! InstallTmuxNavigator call <SID>InstallTmuxNavigator()
command! InstallVimExtras call <SID>InstallExtras()

" --- Commenting: optional bundled Vim package on newer builds --
" gcc/gc and Ctrl-/ twice, only if the runtime provides comment.
silent! packadd comment
if !empty(maparg('gcc', 'n'))
    nmap <C-_><C-_> gcc
    xmap <C-_><C-_> gc
endif

" --- F2 trim trailing whitespace; F6 native undo branch list --
function! s:TrimWhitespace() abort
    let l:view = winsaveview()
    try | keeppatterns %s/\s\+$//e | finally | call winrestview(l:view) | endtry
endfunction
nnoremap <silent> <F2> :call <SID>TrimWhitespace()<CR>
nnoremap <F6> :undolist<CR>
" F3 reserved. Native startup screen, no dashboard.

" --- External edits / C++ comment continuation ---------------
augroup PersonalVimConfig
    autocmd!
    autocmd FileType c,cpp setlocal formatoptions-=r
    autocmd FocusGained,BufEnter,CursorHold * if &buftype ==# '' && !&modified && mode() ==# 'n' | checktime | endif
augroup END
" Native tools: :make, :grep, :diffsplit, :oldfiles, :undolist,
" :terminal (if supported), :help. No LSP or AI integrations.
