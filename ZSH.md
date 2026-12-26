# Zsh setup (macOS / Linux)

From your existing checkout:

```sh
cd ~/.env_config
./bootstrap-zsh.sh
```

The installer checks for Zsh, Oh My Zsh, FZF, ripgrep, zoxide and the two optional Zsh plugins. Missing optional components are prompted individually; already installed plugins are detected by their source files. Homebrew (macOS), apt, dnf and pacman (Linux) are supported. Existing Oh My Zsh installations are not removed. The installer links `.zshrc` and the custom theme to this checkout, with confirmation and timestamped backups before replacing existing paths. It does not change your login shell, commit or push.

`setup_env.sh` offers Zsh independently from Git/Alacritty/Ranger. The previous Vim/Neovim and tmux installers remain unchanged.

## Shell configuration

- `vim` and `vimdiff` prefer Neovim when installed; `command vim` bypasses the alias. No `python` alias or thefuck integration.
- FZF uses only `fzf --zsh` (0.48+); no legacy integration files are loaded. If your package manager ships an older version, install a current [FZF release](https://github.com/junegunn/fzf/releases). `Ctrl-R`, `Ctrl-T`, `Alt-C` and `**` + Tab are the standard FZF bindings.
- Autosuggestions (Right Arrow/End accepts a suggestion) load before syntax highlighting. Both are skipped if their source file is absent. The bootstrap recognizes the Oh My Zsh custom plugin directory, Homebrew and common Linux installation paths.
- Homebrew is detected on Apple Silicon, Intel and Linux. History is shared between tmux panes. Zoxide is used when installed; otherwise Oh My Zsh's `z` remains available.
- Machine-specific options may be placed in `${XDG_CONFIG_HOME:-$HOME/.config}/zsh/local.zsh` outside the repository. Keep secrets out of Git.

## Verify

```sh
zsh -n ~/.zshrc
exec zsh
```

Then check `alias vim`, `bindkey '^R'`, `bindkey '^T'`, `echo ${+functions[_zsh_autosuggest_start]}` and `echo ${+functions[_zsh_highlight]}` in Zsh. The plugin checks should print `1` if installed and loaded. Select Alt/Meta for Option in your macOS terminal for Alt-C.
