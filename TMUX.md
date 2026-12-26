# tmux configuration

A single portable `.tmux.conf`, derived from the latest tmux configuration proposed in our discussion. The previous macOS and Linux filenames remain compatibility symlinks. The exact currently active local `.tmux.conf` was not available to inspect; review any local edits before installing. The `PREFIX` status text is retained because no alternative was selected; an alternative is commented beside it.

## Requirements and deployment

- tmux 3.2+ (3.5+ recommended for extended-key formats); the discussed version was 3.8a.
- `tmux-256color` terminfo on hosts where applications run; use `infocmp -x tmux-256color` to check. On a remote host missing it, transfer the definition using `infocmp -x tmux-256color | ssh HOST 'tic -x -'`.
- macOS: native pbcopy/pbpaste. Linux: optional Wayland `wl-clipboard` or X11 `xclip`. Without a native clipboard, tmux uses its internal buffer and may copy outward through OSC 52 if supported. Clipboard reads over SSH are not guaranteed. With `set-clipboard external`, pane applications cannot write OSC 52 through tmux; `on` is a commented opt-in for trusted applications. Be aware that this allows programs in panes to change your clipboard.
- Ghostty/iTerm2: use true color and configure Option/Alt to send escape sequences when needed for Vim mappings.

From the repository: `./bootstrap-tmux.sh`. This creates a live `~/.tmux.conf` link, with a backup of any previous config if approved. It never restarts a server. Test first with `tmux -L env-config-test -f "$PWD/.tmux.conf" new-session`, then end the test server using `tmux -L env-config-test kill-server`. Reload a normal server via prefix+r. Start a fresh normal server when convenient to remove historical overrides and custom mouse bindings; reloading is not a full reset. Do not kill an active server just to migrate settings.

## Shortcuts

Prefix is Ctrl-a. These bindings work in both macOS and Linux. Vim/tmux navigation requires vim-tmux-navigator in the editor; the fallback detector recognizes Vim, Neovim and FZF as foreground commands. Wrappers and remote SSH panes may need the upstream ps-based detector.

| Shortcut (after prefix unless noted) | Action |
|---|---|
| Ctrl-a | Last window |
| a | Send literal prefix |
| r | Reload config |
| c | New window in current directory |
| \| | Vertical split (side-by-side) |
| - | Horizontal split (stacked) |
| < / > | Reorder windows |
| H/J/K/L | Resize pane |
| = | Tiled layout |
| g | Shell popup in current directory |
| [ | Vi copy mode |
| v / V / Ctrl-v (copy mode) | Character, line, rectangle selection |
| y / Enter (copy mode) | Copy selection |
| ] | Paste native clipboard if available, otherwise tmux buffer |
| P | Paste tmux buffer |
| Ctrl-h/j/k/l (no prefix) | Move between tmux panes and editor splits |
| Ctrl-backslash (no prefix) | Last pane or split |

The 100,000-line history, native mouse handling, focus events, window renumbering, current-directory splits, and existing dark status palette are retained. `PREFIX` can be changed in `status-left` or replaced by the commented alternate session-name highlight.

## Validation limits

The tmux configuration was reviewed against the tmux option documentation, but tmux itself was not installed in the build environment. Use the isolated server test before deploying. Likewise, the Neovim configuration has been syntax-checked, not fully run with upstream plugins. No actual local machine or GitHub branch was modified by preparation of this package.
