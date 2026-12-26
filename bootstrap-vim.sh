#!/usr/bin/env bash
# Interactive editor installer for the env_config Git checkout.
# macOS (Homebrew) / Debian & Ubuntu (apt).
# Run as your normal user, not sudo. Optional tools are opt-in.
# Usage: ./bootstrap-vim.sh [vim|neovim|both]
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
OS="$(uname -s)"
PROFILE="${1:-}"
STAMP="$(date +%Y%m%d-%H%M%S)-$$"
VIMRC="$HOME/.vimrc"
NVIM_NAME="${NVIM_APPNAME:-nvim}"
NVIM_CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}/$NVIM_NAME"
APT_READY=false
WARNINGS=0
info() { printf '\n%s\n' "$*"; }
warn() { printf 'WARNING: %s\n' "$*" >&2; WARNINGS=$((WARNINGS + 1)); }
die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }
has() { command -v "$1" >/dev/null 2>&1; }
ask() { local answer; read -r -p "$1 [y/N]: " answer || return 1; case "$answer" in y|Y|yes|YES) return 0;; *) return 1;; esac; }
# Refresh apt only when a package is actually needed.
pkg() {
    case "$OS" in
        Darwin) has brew || { echo 'Install Homebrew: https://brew.sh' >&2; return 1; }; brew install "$@";;
        Linux)
            has apt-get || { echo 'Install dependencies manually on this distribution.' >&2; return 1; }
            if ! "$APT_READY"; then sudo apt-get update || return 1; APT_READY=true; fi
            sudo apt-get install -y "$@";;
    esac
}
need() { local executable="$1"; shift; if ! has "$executable"; then pkg "$@" || die "Install $executable manually, then rerun."; fi; }
optional() {
    local description="$1" executable="$2"; shift 2
    if has "$executable"; then echo "Already installed: $description"; return; fi
    if ask "Install $description?"; then pkg "$@" || warn "Could not install $description; install manually if desired."; fi
    return 0
}
# Numeric version comparison compatible with macOS awk.
version_ge() { awk -v a="$1" -v b="$2" 'BEGIN { split(a,x,"."); split(b,y,"."); for(i=1;i<=3;i++){if(x[i]+0>y[i]+0)exit 0;if(x[i]+0<y[i]+0)exit 1}exit 0 }'; }
[[ "$EUID" -ne 0 ]] || die 'Run as a normal user, not root.'
[[ -t 0 ]] || die 'An interactive terminal is required.'
[[ "$NVIM_NAME" != */* && "$NVIM_NAME" != . && "$NVIM_NAME" != .. ]] || die 'NVIM_APPNAME must be a single directory name.'
[[ $# -le 1 ]] || die 'Usage: bootstrap-vim.sh [vim|neovim|both]'
case "$OS" in Darwin|Linux) ;; *) die "Unsupported OS: $OS";; esac
if [[ -z "$PROFILE" ]]; then
    printf '1. Standard Vim\n2. Neovim\n3. Both\n'
    read -r -p 'Selection [1-3]: ' choice
    case "$choice" in 1) PROFILE=vim;; 2) PROFILE=neovim;; 3) PROFILE=both;; *) die 'Invalid selection.';; esac
fi
INSTALL_VIM=false; INSTALL_NVIM=false
case "$PROFILE" in vim) INSTALL_VIM=true;; neovim) INSTALL_NVIM=true;; both) INSTALL_VIM=true; INSTALL_NVIM=true;; *) die 'Use vim, neovim or both.';; esac
if "$INSTALL_VIM"; then [[ -f "$ROOT/.vimrc" ]] || die 'Missing repository .vimrc'; fi
if "$INSTALL_NVIM"; then [[ -f "$ROOT/.config/nvim/init.lua" ]] || die 'Missing repository Neovim config'; fi
info "Platform: $OS; profile: $PROFILE"
ask 'Proceed with setup?' || exit 0

# Required tools: existing working versions are retained.
if "$INSTALL_VIM"; then need vim vim; fi
if "$INSTALL_NVIM"; then
    need nvim neovim
    NVIM_VERSION="$(nvim --version | sed -n '1s/^NVIM v\([0-9.]*\).*/\1/p')"
    version_ge "$NVIM_VERSION" 0.12.0 || die 'Neovim 0.12+ required: https://github.com/neovim/neovim/releases'
    need git git; need fzf fzf; need rg ripgrep
    need curl curl; need tar tar; need unzip unzip
    if ! has cc && ! has gcc && ! has clang; then
        if [[ "$OS" == Darwin ]]; then die 'Run xcode-select --install, then rerun.'; else pkg build-essential || die 'Compiler needed.'; fi
    fi
    if ! has tree-sitter; then
        if [[ "$OS" == Darwin ]]; then pkg tree-sitter-cli || die 'Install tree-sitter CLI manually.'
        elif has apt-cache && apt-cache show tree-sitter-cli >/dev/null 2>&1; then pkg tree-sitter-cli || die 'Install tree-sitter CLI manually.'
        else die 'Install Tree-sitter CLI 0.26.1+: https://github.com/tree-sitter/tree-sitter/releases'; fi
    fi
    TS_VERSION="$(tree-sitter --version | awk 'NR==1 {print $2}')"
    FZF_VERSION="$(fzf --version | awk 'NR==1 {print $1}')"
    version_ge "$TS_VERSION" 0.26.1 || die 'Tree-sitter CLI 0.26.1+ required: https://github.com/tree-sitter/tree-sitter/releases'
    version_ge "$FZF_VERSION" 0.37.0 || die 'FZF 0.37+ required: https://github.com/junegunn/fzf/releases'
    printf 'Neovim %s; tree-sitter %s; fzf %s\n' "$NVIM_VERSION" "$TS_VERSION" "$FZF_VERSION"
fi

# Clipboard providers: install optional platform packages only with consent.
if "$INSTALL_VIM"; then
    VIM_FEATURES="$(vim --version)"
    if [[ "$VIM_FEATURES" != *+clipboard* && "$VIM_FEATURES" != *+clipboard_provider* ]]; then
        if [[ "$OS" == Darwin ]]; then
            if ask 'Install Homebrew Vim for improved clipboard support?'; then pkg vim || warn 'Homebrew Vim installation failed.'; fi
        else
            if ask 'Install clipboard-enabled Vim (vim-gtk3)?'; then pkg vim-gtk3 || warn 'Clipboard-enabled Vim installation failed.'; fi
        fi
        echo 'Check vim --version and :echo has("clipboard") after setup.'
    fi
fi
if [[ "$OS" == Linux ]]; then
    if [[ "${XDG_SESSION_TYPE:-}" == wayland || -n "${WAYLAND_DISPLAY:-}" ]]; then optional 'Wayland clipboard' wl-copy wl-clipboard
    elif [[ "${XDG_SESSION_TYPE:-}" == x11 || -n "${DISPLAY:-}" ]]; then optional 'X11 clipboard' xclip xclip
    else echo 'No desktop display detected. Remote Neovim can use OSC 52 when supported.'; fi
fi

# Optional search / format tools: no language servers or agent tools.
FONT_SELECTED=false
if "$INSTALL_NVIM"; then
    if [[ "$OS" == Darwin ]]; then optional 'fd finder' fd fd; optional 'bat previews' bat bat
    else
        if ! has fdfind; then optional 'fd finder' fd fd-find; fi
        if ! has batcat; then optional 'bat previews' bat bat; fi
    fi
    optional 'LazyGit (standalone terminal Git UI)' lazygit lazygit
    optional 'clang-format (C/C++)' clang-format clang-format
    optional 'StyLua (Lua)' stylua stylua
    optional 'Ruff (Python)' ruff ruff
    optional 'shfmt (shell)' shfmt shfmt
    optional 'Prettier (JSON/YAML/JS)' prettier prettier
    if ask 'Install JetBrains Mono Nerd Font?'; then
        if [[ "$OS" == Darwin ]]; then
            if has brew && brew install --cask font-jetbrains-mono-nerd-font; then FONT_SELECTED=true; else warn 'Font install failed.'; fi
        else
            FONT_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/fonts/JetBrainsMono"
            TEMP_DIR="$(mktemp -d)"
            if mkdir -p "$FONT_DIR" && curl -fL 'https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip' -o "$TEMP_DIR/font.zip" && unzip -o "$TEMP_DIR/font.zip" -d "$FONT_DIR"; then
                FONT_SELECTED=true
                if has fc-cache; then fc-cache -f "$FONT_DIR" || warn 'Font cache refresh failed.'; fi
            else warn 'Font install failed.'; fi
            rm -rf "$TEMP_DIR"
        fi
    fi
fi

# Deploy live repo links for the normal editors. An alternate NVIM_APPNAME
# gets a private copy: its edits and plugin lockfile cannot change the repo.
# Back up existing paths, including symlinks, rather than deleting them.
# Return 2 for a declined replacement. All other failures are fatal.
install_config() {
    local source="$1" dest="$2" mode="${3:-link}" parent stage backup=''
    if [[ "$source" -ef "$dest" ]]; then
        if [[ "$mode" == link ]]; then
            echo "Already using repository: $dest"; return 0
        fi
        die "Isolated config resolves to repository: $dest. Choose a different NVIM_APPNAME."
    fi
    if [[ -e "$dest" || -L "$dest" ]]; then
        if [[ "$mode" == copy && ! -L "$dest" ]]; then
            if [[ ! -f "$source/lazy-lock.json" ]]; then
                if diff -qr -x lazy-lock.json "$source" "$dest" >/dev/null 2>&1; then echo "Already configured: $dest"; return 0; fi
            elif diff -qr "$source" "$dest" >/dev/null 2>&1; then echo "Already configured: $dest"; return 0; fi
        fi
        if ! ask "Back up and replace $dest ($mode)?"; then echo "Skipped: $dest"; return 2; fi
    fi
    parent="$(dirname "$dest")"
    mkdir -p "$parent" || die "Cannot create $parent"
    stage="$(mktemp -d "$parent/.vim-config-stage.XXXXXX")" || die 'Cannot stage config'
    if [[ "$mode" == link ]]; then
        if ! ln -s "$source" "$stage/new"; then rmdir "$stage"; die 'Cannot stage link'; fi
    else
        if ! cp -R "$source" "$stage/new"; then rm -rf "$stage"; die 'Copy failed; original untouched.'; fi
    fi
    if [[ -e "$dest" || -L "$dest" ]]; then
        backup="$dest.backup.$STAMP"
        if [[ -e "$backup" || -L "$backup" ]]; then rm -rf "$stage"; die "Backup exists: $backup"; fi
        if ! mv "$dest" "$backup"; then rm -rf "$stage"; die 'Backup failed.'; fi
    fi
    if ! mv "$stage/new" "$dest"; then
        if [[ -n "$backup" ]]; then mv "$backup" "$dest" || die "Restore manually from $backup"; fi
        rm -rf "$stage"; die 'Config installation failed.'
    fi
    rmdir "$stage" || true
    [[ -z "$backup" ]] || echo "Backup: $backup"
    echo "Installed ($mode): $dest"
}
VIM_DONE=false; NVIM_DONE=false
if "$INSTALL_VIM"; then
    if install_config "$ROOT/.vimrc" "$VIMRC"; then
        VIM_DONE=true
        for entry in 'NERDTree:InstallNerdTree' 'tmux navigator:InstallTmuxNavigator'; do
            label="${entry%:*}"; command="${entry##*:}"
            if ask "Install $label for standard Vim?"; then
                if ! has git; then pkg git || { warn 'Git installation failed; skipping native package.'; continue; }; fi
                vim -Nu "$VIMRC" -n -i NONE -es -V1 -c "$command" -c 'qa!' || warn "$label installation failed. Retry inside Vim."
            fi
        done
    fi
fi
if "$INSTALL_NVIM"; then
    NVIM_MODE=link
    if [[ "$NVIM_NAME" != nvim ]]; then NVIM_MODE=copy; fi
    if install_config "$ROOT/.config/nvim" "$NVIM_CONFIG" "$NVIM_MODE"; then
        NVIM_DONE=true
        if [[ -f "$NVIM_CONFIG/lazy-lock.json" ]]; then
            nvim --headless '+Lazy! restore' +qa || die 'Plugin restore failed; inspect :Lazy.'
        else
            nvim --headless '+Lazy! install' +qa || die 'Plugin installation failed; inspect :Lazy.'
        fi
        if ask 'Install recommended Tree-sitter parsers?'; then
            nvim --headless -c 'lua local ok,e=pcall(vim.cmd,"InstallParsers"); if not ok then vim.api.nvim_err_writeln(tostring(e)); vim.cmd("cquit 1") end' +qa || warn 'Parser installation incomplete; retry :InstallParsers.'
        fi
    fi
fi
info "Setup finished ($WARNINGS optional-install warning(s))."
if "$VIM_DONE"; then echo "Vim: $VIMRC"; else if "$INSTALL_VIM"; then echo 'Vim config skipped.'; fi; fi
if "$NVIM_DONE"; then
    echo "Neovim: $NVIM_CONFIG"
    echo 'Run :Lazy, :checkhealth, :ConformInfo.'
    if [[ "$NVIM_MODE" == link ]]; then echo 'Review and commit .config/nvim/lazy-lock.json in the repository.'; fi
    if "$FONT_SELECTED"; then echo 'Select JetBrainsMono Nerd Font in your terminal.'
    else echo 'If icons are missing, set vim.g.dotfiles_icons = false in init.lua.'; fi
else if "$INSTALL_NVIM"; then echo 'Neovim config skipped.'; fi; fi
