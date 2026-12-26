# env_config

Personal macOS/Linux environment configuration. Keep this checkout at `~/.env_config` (or any stable directory).

## Setup

```sh
cd ~/.env_config
./bootstrap-vim.sh        # choose Vim, Neovim or both
./bootstrap-vim.sh both   # explicit profile
./bootstrap-tmux.sh      # shared tmux config (macOS/Linux)
./setup_env.sh both      # editors, then separately offers tmux and other dotfiles
```

The installers link `~/.vimrc`, `${XDG_CONFIG_HOME:-$HOME/.config}/nvim` and `~/.tmux.conf` directly to this checkout, back up existing paths with confirmation, and ask before installing optional dependencies. They never push or commit Git changes. The standard Vim and Neovim configs are independent. No LSP, completion plugins or AI tools. See [VIM.md](VIM.md) and [TMUX.md](TMUX.md) for dependencies, settings and shortcuts.

Test Neovim without changing the normal config or repository lockfile:

```sh
NVIM_APPNAME=nvim-next ./bootstrap-vim.sh neovim
NVIM_APPNAME=nvim-next nvim
```

Test tmux without disrupting running sessions:

```sh
tmux -L env-config-test -f "$PWD/.tmux.conf" new-session
tmux -L env-config-test kill-server
```

`setup_env.sh` offers existing Git, shell, Alacritty and Ranger configuration separately, retaining copy-based deployment with backups. It does not copy the entire `.config` directory or delete an existing Oh My Zsh installation. The legacy OS-specific tmux filenames are compatibility symlinks to the canonical `.tmux.conf`. The old Neovim Vimscript entry point and completion files are removed (preserved in Git history). Legacy local Vim plugins are not deleted. Use `command vim` if your existing shell aliases `vim` to `nvim`; the shell config itself is unchanged.

## Synchronize machines

Edit the linked files or the repo itself; review `git status`, then commit and push deliberately. Include the first working `.config/nvim/lazy-lock.json` for reproducibility. On another computer, `git pull --ff-only` updates the linked files; restart Neovim or reload tmux (prefix+r). Rerun the appropriate bootstrap when new dependencies are needed. New machines should clone this repository and run the bootstrap. No plugin binaries, parsers, caches, swap or undo files should be committed. Avoid moving the checkout while using live links.
