#!/usr/bin/env bash
# Interactive Zsh installer for macOS and Linux. No Git push or commit.
# Run as your normal user, from any directory. Optional dependencies are opt-in.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
OS="$(uname -s)"
STAMP="$(date +%Y%m%d-%H%M%S)-$$"
OMZ="$HOME/.oh-my-zsh"
CUSTOM="${ZSH_CUSTOM:-$OMZ/custom}"
APT_READY=false
warn() { printf 'WARNING: %s\n' "$*" >&2; }
die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }
has() { command -v "$1" >/dev/null 2>&1; }
ask() { local answer; read -r -p "$1 [y/N]: " answer || return 1; case "$answer" in y|Y|yes|YES) return 0;; *) return 1;; esac; }
[[ "$EUID" -ne 0 && -t 0 ]] || die 'Use an interactive terminal as your normal user.'
[[ $# -eq 0 ]] || die 'Usage: bootstrap-zsh.sh'
[[ -f "$ROOT/.zshrc" && -f "$ROOT/zsh/themes/dbacchet.zsh-theme" ]] || die 'Missing repository Zsh files.'
case "$OS" in Darwin|Linux) ;; *) die "Unsupported OS: $OS";; esac
# Match the Homebrew discovery used by .zshrc, including Linuxbrew.
BREW=''
if has brew; then BREW="$(command -v brew)"; else
    for p in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
        if [[ -x "$p" ]]; then BREW="$p"; break; fi
    done
fi
if [[ -n "$BREW" ]]; then eval "$("$BREW" shellenv)"; fi
pkg() {
    if [[ "$OS" == Darwin ]]; then
        [[ -n "$BREW" ]] || { warn 'Install Homebrew first: https://brew.sh'; return 1; }
        "$BREW" install "$@"
    elif has apt-get; then
        if ! "$APT_READY"; then sudo apt-get update || return 1; APT_READY=true; fi
        sudo apt-get install -y "$@"
    elif has dnf; then sudo dnf install -y "$@"
    elif has pacman; then sudo pacman -S --needed "$@"
    elif [[ -n "$BREW" ]]; then "$BREW" install "$@"
    else warn 'No supported package manager; install manually.'; return 1
    fi
}
optional_command() {
    local cmd="$1" package="$2"
    if has "$cmd"; then printf 'Already installed: %s\n' "$cmd"
    elif ask "Install $package?"; then pkg "$package" || warn "Could not install $package."
    fi
}
plugin_path() {
    local name="$1" p
    for p in \
        "$CUSTOM/plugins/$name/$name.zsh" \
        "${HOMEBREW_PREFIX:-/nonexistent}/share/$name/$name.zsh" \
        "/usr/share/$name/$name.zsh" \
        "/usr/share/zsh/plugins/$name/$name.zsh"; do
        if [[ -r "$p" ]]; then printf '%s\n' "$p"; return 0; fi
    done
    return 1
}
optional_plugin() {
    local name="$1" p
    if p="$(plugin_path "$name")"; then
        printf 'Already installed: %s (%s)\n' "$name" "$p"; return 0
    fi
    if ask "Install $name?"; then
        if ! pkg "$name"; then warn "Could not install $name; you can install it manually."; return 0; fi
        if p="$(plugin_path "$name")"; then printf 'Installed: %s\n' "$p"
        else warn "$name installed but source file not found in supported locations."; fi
    fi
}
# Stage a symlink in its destination directory and preserve existing files.
link_config() {
    local src="$1" dest="$2" parent stage backup=''
    [[ -f "$src" ]] || die "Missing source: $src"
    if [[ -L "$dest" && "$src" -ef "$dest" ]]; then echo "Already linked: $dest"; return 0; fi
    if [[ -e "$dest" || -L "$dest" ]]; then
        ask "Back up and link $dest?" || { echo "Skipped: $dest"; return 0; }
    fi
    parent="$(dirname "$dest")"; mkdir -p "$parent"
    stage="$(mktemp -d "$parent/.zsh-link.XXXXXX")"
    if ! ln -s "$src" "$stage/new"; then rmdir "$stage"; die 'Cannot stage link.'; fi
    if [[ -e "$dest" || -L "$dest" ]]; then
        backup="$dest.backup.$STAMP"
        if [[ -e "$backup" || -L "$backup" ]] || ! mv "$dest" "$backup"; then rm -f "$stage/new"; rmdir "$stage"; die 'Backup failed.'; fi
    fi
    if ! mv "$stage/new" "$dest"; then
        [[ -z "$backup" ]] || mv "$backup" "$dest" || die "Restore manually from $backup"
        rm -f "$stage/new"; rmdir "$stage"; die "Link failed: $dest"
    fi
    rmdir "$stage"
    [[ -z "$backup" ]] || echo "Backup: $backup"
    echo "Linked: $dest -> $src"
}
printf 'Zsh setup: %s\n' "$OS"
ask 'Proceed with Zsh setup?' || exit 0
if ! has zsh; then pkg zsh || die 'Install Zsh first.'; fi
has zsh || die 'Zsh is not on PATH.'
zsh -n "$ROOT/.zshrc" || die 'Zsh configuration syntax check failed.'
# Oh My Zsh is optional; never delete an existing directory.
if [[ -r "$OMZ/oh-my-zsh.sh" ]]; then echo 'Already installed: Oh My Zsh'
elif [[ -e "$OMZ" || -L "$OMZ" ]]; then warn 'Existing incomplete Oh My Zsh directory; left untouched.'
elif ask 'Install Oh My Zsh?'; then
    if ! has git; then pkg git || die 'Git is required for Oh My Zsh.'; fi
    git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git "$OMZ" || warn 'Oh My Zsh installation failed; native shell fallback remains available.'
fi
optional_command fzf fzf
if has fzf; then
    if fzf --zsh >/dev/null 2>&1; then echo "FZF shell integration supported: $(fzf --version)"
    else
        warn 'FZF 0.48+ is required for modern shell integration. No legacy fallback.'
        if ask 'Try upgrading FZF using the package manager?'; then
            if [[ "$OS" == Darwin && -n "$BREW" ]]; then "$BREW" upgrade fzf || warn 'FZF upgrade failed.'
            elif has apt-get || has dnf || has pacman; then pkg fzf || warn 'FZF upgrade failed.'
            else warn 'Upgrade FZF manually.'; fi
        fi
        if ! fzf --zsh >/dev/null 2>&1; then warn 'Upgrade from https://github.com/junegunn/fzf/releases before using FZF shell integration.'; fi
    fi
fi
optional_command rg ripgrep
optional_command zoxide zoxide
optional_plugin zsh-autosuggestions
optional_plugin zsh-syntax-highlighting
if [[ -r "$OMZ/oh-my-zsh.sh" ]]; then link_config "$ROOT/zsh/themes/dbacchet.zsh-theme" "$CUSTOM/themes/dbacchet.zsh-theme"; fi
link_config "$ROOT/.zshrc" "$HOME/.zshrc"
echo 'Setup finished. Run exec zsh to reload; inspect warnings above.'
