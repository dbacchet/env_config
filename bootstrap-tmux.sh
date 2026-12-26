#!/usr/bin/env bash
# Install the shared tmux configuration from this Git checkout.
# Does not restart tmux, install TPM or modify other configuration files.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
SOURCE="$ROOT/.tmux.conf"
DEST="$HOME/.tmux.conf"
STAMP="$(date +%Y%m%d-%H%M%S)-$$"
ask() { local answer; read -r -p "$1 [y/N]: " answer || return 1; case "$answer" in y|Y|yes|YES) return 0;; *) return 1;; esac; }
die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }
has() { command -v "$1" >/dev/null 2>&1; }
pkg() {
    case "$(uname -s)" in
        Darwin) has brew || return 1; brew install "$@";;
        Linux) has apt-get || return 1; sudo apt-get update && sudo apt-get install -y "$@";;
        *) return 1;;
    esac
}
version_ge() { awk -v a="$1" -v b="$2" 'BEGIN {split(a,x,".");split(b,y,".");for(i=1;i<=3;i++){if(x[i]+0>y[i]+0)exit 0;if(x[i]+0<y[i]+0)exit 1}exit 0}'; }
[[ "$EUID" -ne 0 && -t 0 ]] || die 'Run as a normal user from an interactive terminal.'
[[ $# -eq 0 ]] || die 'Usage: bootstrap-tmux.sh'
[[ -f "$SOURCE" ]] || die "Missing source: $SOURCE"
if ! has tmux; then
    ask 'Install tmux?' || { echo 'Skipping tmux setup.'; exit 0; }
    pkg tmux || die 'Install tmux manually, then rerun.'
fi
VERSION="$(tmux -V | awk '{print $2}')"
version_ge "$VERSION" 3.2 || die "tmux 3.2+ required; found $VERSION. Upgrade tmux and rerun."
if ! version_ge "$VERSION" 3.5; then echo 'tmux 3.5+ recommended for extended key formats.'; fi
if has infocmp && ! infocmp tmux-256color >/dev/null 2>&1; then
    echo 'tmux-256color terminfo is missing; install ncurses terminfo before using this config.'
    echo 'On Debian/Ubuntu, try sudo apt install ncurses-term.'
    ask 'Continue anyway?' || exit 0
fi
if [[ "$(uname -s)" == Linux ]]; then
    if [[ -n "${WAYLAND_DISPLAY:-}" || "${XDG_SESSION_TYPE:-}" == wayland ]]; then
        if ! has wl-copy || ! has wl-paste; then
            if ask 'Install optional Wayland clipboard tools (wl-clipboard)?'; then pkg wl-clipboard || echo 'Clipboard installation failed; tmux fallback remains available.' >&2; fi
        fi
    elif [[ -n "${DISPLAY:-}" || "${XDG_SESSION_TYPE:-}" == x11 ]]; then
        if ! has xclip; then
            if ask 'Install optional X11 clipboard tool (xclip)?'; then pkg xclip || echo 'Clipboard installation failed; tmux fallback remains available.' >&2; fi
        fi
    fi
fi
if [[ "$SOURCE" -ef "$DEST" ]]; then
    echo "Already using repository: $DEST"
else
    backup=''
    if [[ -e "$DEST" || -L "$DEST" ]]; then
        ask "Back up and replace $DEST with repository link?" || { echo 'Skipped tmux configuration.'; exit 0; }
        backup="$DEST.backup.$STAMP"
        [[ ! -e "$backup" && ! -L "$backup" ]] || die "Backup exists: $backup"
    fi
    stage="$(mktemp -d "$HOME/.tmux-config-stage.XXXXXX")"
    if ! ln -s "$SOURCE" "$stage/new"; then rmdir "$stage"; die 'Cannot stage link.'; fi
    if [[ -n "$backup" ]]; then
        if ! mv "$DEST" "$backup"; then rm -rf "$stage"; die 'Cannot back up existing config.'; fi
    fi
    if ! mv "$stage/new" "$DEST"; then
        if [[ -n "$backup" ]]; then mv "$backup" "$DEST" || die "Restore manually: $backup"; fi
        rm -rf "$stage"; die 'Cannot install link.'
    fi
    rmdir "$stage"
    [[ -z "$backup" ]] || echo "Backup: $backup"
    echo "Installed link: $DEST -> $SOURCE"
fi
printf '\nNo tmux sessions were restarted. Test with:\n  tmux -L env-config-test -f "$HOME/.tmux.conf" new-session\n  tmux -L env-config-test kill-server\n'
echo 'For an existing server, prefix+r reloads options; start a fresh server when convenient to clear old bindings/overrides.'
