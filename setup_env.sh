#!/usr/bin/env bash
# Set up the existing env_config checkout from any working directory.
# Editor-only setup: ./bootstrap-vim.sh [vim|neovim|both]
# Tmux-only setup: ./bootstrap-tmux.sh
# Full setup: ./setup_env.sh [vim|neovim|both]
# Other dotfiles retain the original copy-based deployment, now opt-in.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
STAMP="$(date +%Y%m%d-%H%M%S)-$$"
ask() { local answer; read -r -p "$1 [y/N]: " answer || return 1; case "$answer" in y|Y|yes|YES) return 0;; *) return 1;; esac; }
die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }
[[ "$EUID" -ne 0 && -t 0 ]] || die 'Use an interactive terminal as your normal user.'
[[ $# -le 1 ]] || die 'Usage: setup_env.sh [vim|neovim|both]'
# Keep the editor setup separate from other environment settings.
"$ROOT/bootstrap-vim.sh" "$@"
if ask 'Also configure tmux?'; then
    "$ROOT/bootstrap-tmux.sh"
fi
ask 'Also configure shell, Git, Alacritty and Ranger?' || exit 0

# Copy only explicitly managed files/directories. Never merge the entire
# .config tree, and never replace a differing destination without backup.
copy_config() {
    local source="$1" dest="$2" parent stage backup=''
    [[ -e "$source" ]] || die "Missing source: $source"
    if [[ "$source" -ef "$dest" ]]; then echo "Already using $dest"; return 0; fi
    if [[ -e "$dest" || -L "$dest" ]]; then
        if diff -qr "$source" "$dest" >/dev/null 2>&1; then echo "Already configured: $dest"; return 0; fi
        ask "Back up and replace $dest?" || { echo "Skipped: $dest"; return 0; }
    fi
    parent="$(dirname "$dest")"
    mkdir -p "$parent"
    stage="$(mktemp -d "$parent/.env-config-stage.XXXXXX")"
    if ! cp -R "$source" "$stage/new"; then rm -rf "$stage"; die "Copy failed: $source"; fi
    if [[ -e "$dest" || -L "$dest" ]]; then
        backup="$dest.backup.$STAMP"
        if [[ -e "$backup" || -L "$backup" ]]; then rm -rf "$stage"; die "Backup exists: $backup"; fi
        if ! mv "$dest" "$backup"; then rm -rf "$stage"; die "Backup failed: $dest"; fi
    fi
    if ! mv "$stage/new" "$dest"; then
        if [[ -n "$backup" ]]; then mv "$backup" "$dest" || die "Restore manually from $backup"; fi
        rm -rf "$stage"; die "Install failed: $dest"
    fi
    rmdir "$stage"
    [[ -z "$backup" ]] || echo "Backup: $backup"
    echo "Installed: $dest"
}
copy_config "$ROOT/.gitconfig" "$HOME/.gitconfig"
copy_config "$ROOT/.alacritty.yml" "$HOME/.alacritty.yml"
copy_config "$ROOT/.config/ranger" "${XDG_CONFIG_HOME:-$HOME/.config}/ranger"
# Never delete an existing Oh My Zsh installation or its custom plugins.
if [[ ! -f "$HOME/.oh-my-zsh/oh-my-zsh.sh" ]]; then
    if [[ -e "$HOME/.oh-my-zsh" || -L "$HOME/.oh-my-zsh" ]]; then
        echo 'Existing incomplete Oh My Zsh directory; leaving it untouched.' >&2
    elif ask 'Install Oh My Zsh?'; then
        if ! command -v git >/dev/null 2>&1; then
            echo 'Git missing; install it first to set up Oh My Zsh.' >&2
        else
            git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh" || echo 'Oh My Zsh installation failed.' >&2
        fi
    fi
fi
if [[ -f "$HOME/.oh-my-zsh/oh-my-zsh.sh" ]]; then
    copy_config "$ROOT/zsh/themes/dbacchet.zsh-theme" "$HOME/.oh-my-zsh/themes/dbacchet.zsh-theme"
    copy_config "$ROOT/.zshrc" "$HOME/.zshrc"
else
    echo 'Skipping .zshrc (it requires Oh My Zsh).'
fi
