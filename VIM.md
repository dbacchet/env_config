# Vim & Neovim dotfiles — v1

Two independent editors for macOS and Linux. No LSP, Mason, completion plugins, external snippet engines, or AI/agent tools. The ordinary Vim file never loads Neovim or a plugin manager. Neovim uses lazy.nvim exclusively.

## Quick start

From your existing checkout (`cd ~/.env_config`), run the interactive installer as your normal user:

```sh
./bootstrap-vim.sh          # choose a profile
./bootstrap-vim.sh vim      # standard Vim only
./bootstrap-vim.sh neovim   # Neovim only
./bootstrap-vim.sh both     # both independent configurations
```

On macOS, the installer uses [Homebrew](https://brew.sh/) when packages are missing. For the compiler, run `xcode-select --install` if needed. On Debian/Ubuntu it uses apt. Other Linux distributions can use the same configurations after installing dependencies manually. The installer asks before replacing an existing configuration, backs it up with a timestamp, links the normal configs directly to this checkout, and asks separately about every optional component. The installer does not update an already installed required tool; if a version is too old, upgrade it manually and rerun. It never installs LSP or AI tools.

### Isolated test first (recommended)

```sh
NVIM_APPNAME=nvim-next ./bootstrap-vim.sh neovim
NVIM_APPNAME=nvim-next nvim
```

This copies the Neovim configuration (rather than linking it), and uses `~/.config/nvim-next` (or `$XDG_CONFIG_HOME/nvim-next`), and separate Neovim data/state/cache. It may still install system dependencies with your permission. To test Vim without replacing `.vimrc`, use `vim -Nu "$PWD/.vimrc"` (existing Vim runtime packages may still load). The final deployment can be done with `./bootstrap-vim.sh both`.

### Repository-backed installation

Normal installation links `~/.vimrc` to the checkout's `.vimrc` and `${XDG_CONFIG_HOME:-$HOME/.config}/nvim` to `.config/nvim`. Subsequent `git pull --ff-only` updates the live config; restart the editor. Edit the linked files or the repository itself, then commit and push. Do not move the checkout without recreating the links. `setup_env.sh [vim|neovim|both]` runs the editor bootstrap and separately offers the existing non-editor environment configuration. Run `bootstrap-vim.sh` directly for editor-only changes. It never replaces the whole `~/.config` directory.

The legacy Neovim `init.vim`, completion settings and generated netrw history were removed from the repository; Git history retains them. On an existing machine the old local Neovim directory is backed up as a unit, so it cannot leave a conflicting `init.vim`. Existing local legacy Vim plugins are not deleted. Normal Vim and Neovim remain independent. An old local lockfile stays in the backup; the new configuration generates its own. Review the first lockfile and commit it before deploying on another computer. No automatic Git commit or push is performed by the installer.

### Manual setup

Standard Vim is a single file: copy `.vimrc` to `~/.vimrc`, after backing up the existing file. No internet required. Optional Vim packages can be installed from within Vim with `:InstallNerdTree`, `:InstallTmuxNavigator`, or `:InstallVimExtras` (Git and network required); restart Vim afterward. They live in `~/.vim/pack/vendor/start/`. No plugin manager is used. Update manually with `git -C ~/.vim/pack/vendor/start/nerdtree pull --ff-only` or the analogous `vim-tmux-navigator` path.

For Neovim, copy `.config/nvim/` to `${XDG_CONFIG_HOME:-$HOME/.config}/nvim/`, after backing up the existing directory. Do not leave an old `init.vim` next to the new `init.lua`. Neovim automatically downloads lazy.nvim and installs plugins on first launch. Run `:InstallParsers` to install recommended Tree-sitter parsers, then reopen files. `:Lazy` shows plugin installation and `:checkhealth` checks providers. A first installation needs network access.

## Dependencies

- Neovim **0.12+**, Git, FZF **0.37+**, ripgrep, curl, tar, unzip, a compiler, and Tree-sitter CLI **0.26.1+** for the selected main-branch implementation. On older distributions use the [official Neovim releases](https://github.com/neovim/neovim/releases), [FZF releases](https://github.com/junegunn/fzf/releases), and [Tree-sitter releases](https://github.com/tree-sitter/tree-sitter/releases) if package versions are too old. The bootstrap checks the minimum versions before deploying configurations.
- Optional: fd, bat, LazyGit (standalone, no special editor shortcut), JetBrains Mono Nerd Font, clipboard utilities, and formatters (clang-format, StyLua, Ruff, shfmt, Prettier). All are separately prompted. Some Debian/Ubuntu repositories do not package every optional tool; errors are reported, not silently treated as success. `fd-find`/`bat` may expose `fdfind`/`batcat`; FZF can fall back to other tools. No Node.js required for the Markdown preview fork on supported platforms; Prettier may require Node depending on its installation method.
- Clipboard: Neovim uses `unnamedplus`, with macOS pbcopy/pbpaste, Linux Wayland wl-clipboard or X11 xclip, or remote OSC 52 when supported. Standard Vim needs a clipboard-capable build; without it, ordinary registers still work but are not system clipboard. For a remote session, paste support over OSC 52 depends on terminal and tmux permissions; check the provider. `:checkhealth vim.provider` in Neovim; `:echo has('clipboard')` and `vim --version` in Vim. Unified clipboard means deletes also replace clipboard contents; use `"_dd` to discard and `"0p` for last yank.
- Set the terminal font in Ghostty/iTerm2 after installing a Nerd Font. If not using one, set `vim.g.dotfiles_icons = false` in `init.lua` (disables file and mapping icons in configured UI; some plugins may still use Unicode).

## Configuration map

```
.vimrc                     # standard Vim only, native packages optional
bootstrap-vim.sh           # interactive installation and backups
.config/nvim/
  init.lua                 # Neovim only, leader and icon preference
  lua/config/
    options.lua            # editor, clipboard, persistence
    keymaps.lua            # core keyboard bindings
    autocmds.lua           # file refresh, C/C++ comment behavior
    lazy.lua               # plugin manager and lockfile
  lua/plugins/
    theme.lua              # OneDark and selectable alternatives
    dashboard.lua          # Startify, original cow and fortunes
    ui.lua                 # lualine, bufferline, icons, which-key
    navigation.lua         # NERDTree, FZF-Lua, tmux navigation
    editing.lua            # editing tools, undo, manual format
    treesitter.lua         # syntax parsers, no LSP
    git.lua                # Fugitive and Gitsigns
    markdown.lua           # sammaji browser preview
```

Change theme in `lua/plugins/theme.lua`: OneDark defaults to `dark`; `darker`, `cool`, `deep`, `warm`, `warmer`, `light` are available. Uncomment `bg0 = '#202020'` for the original NeoDark background. Other selectable themes: Tokyo Night, Catppuccin Mocha, Kanagawa Dragon, Gruvbox, VS Code, original NeoDark, Carbonfox, Mellow. Only selected theme installs. Restart after changing. Standard Vim uses bundled Desert; no theme plugin.

Startify retains the original cow and random fortunes, project-local MRU list, and manual sessions. It does not change the working directory or auto-restore sessions. `,bs` reopens it. Standard Vim has no custom dashboard, swap files or persistent undo; `,fr` opens recent files and F6 lists in-memory undo branches. Neovim retains both swap and persistent undo. Vim's `viminfo` still stores history. Without swap, unsaved edits cannot be recovered using swap after a crash.

## Keyboard shortcuts

Leader is comma. All mappings documented next to their implementation. Vim's plugin-free fallbacks are deliberately simpler.

| Shortcut | Vim | Neovim |
|---|---|---|
| `;` | Command line | Same |
| `jk` / `kj` | Escape insert mode | Same |
| Ctrl-S | Save | Same |
| Enter (normal) | Clear search highlight and move | Same |
| `p` / `P` | `gp` / `gP`: paste and advance cursor | Same |
| `y` / `yy`, `d` / `dd` | Unified clipboard when supported | Same |
| Ctrl-P / Ctrl-B | File completion / buffer list | Fuzzy file / buffer finder |
| Ctrl-H/J/K/L, Ctrl-backslash | Local splits; cross tmux if optional navigator installed | Cross editor and tmux splits |
| `,t` / F7 | Netrw or optional NERDTree | NERDTree |
| `,bf` | Browse current directory or reveal with NERDTree | Reveal in tree |
| `,n` | New buffer | Same |
| `,h` / `,l` | Previous / next buffer | Same |
| `,bb` | Close buffer | Close, preserving splits |
| `,bl` | List buffers | Same |
| F2 | Trim trailing whitespace | Same |
| F3 | Reserved | Reserved |
| F6 | Native undo list | Undotree |
| `gc` / `gcc`, Ctrl-/ twice | If bundled comment package available | Native comments |
| `,fr` | Browse oldfiles | Fuzzy recent files |
| `,fg` | `:grep` (rg if available) | Live grep |
| `,co` / `,cc` | Open/close quickfix | Same |
| `[q` / `]q` | Previous/next quickfix | Same |
| `<` / `>` (visual) | Indent and retain selection | Same |
| `n` / `N`, Ctrl-D / Ctrl-U | Center after search/scroll | Same |

Neovim-only:

| Shortcut | Action |
|---|---|
| `,bs` | Startify dashboard |
| `,fw`, `,fl`, `,fc`, `,fk`, `,fh` | Fuzzy search current word, buffer lines, commands, keymaps, help |
| Ctrl-S / Ctrl-V / Ctrl-T inside file/buffer picker | Horizontal split / vertical split / tab |
| `ga` (visual), `gaip=` | Interactive alignment / paragraph on `=` |
| `cs`, `ds`, `ys`, visual `S` | Surround operations |
| Ctrl-N (normal) | Multiple cursors |
| Alt-H/J/K/L | Move text/lines |
| `,fm` | Manual format (no format-on-save) |
| `,gg`, `,gb`, `,gd` | Git status / blame / diff |
| `[h` / `]h` | Previous/next Git hunk |
| `,gp`, `,gs`, `,gr`, `,gl` | Preview, stage, **revert**, toggle inline blame |
| `,mp`, `,ms`, `,mt` | Start / stop / toggle Markdown browser preview |
| Esc Esc (terminal mode) | Return to normal mode |
| `,` then wait | Which-key shortcut menu |

In NERDTree, use `o`/Enter to open, `s` vertical split, `i` horizontal split, `t` tab, `m` file menu, `I` hidden files, `R` refresh, `q` quit. In insert mode Ctrl-N/P complete words, Ctrl-X Ctrl-F filenames, Ctrl-X Ctrl-L lines. Normal/visual `p`/`P` remap to `gp`/`gP`, including named registers and counts; native terminal Cmd-V/insert pasting unchanged. No legacy leader clipboard bindings. FZF and multiple-cursor plugins have their own local modes and may override editor keys there.

For tmux navigation, keep the tmux-side Ctrl-H/J/K/L and Ctrl-backslash bindings that recognize `vim`/`nvim`. Set tmux `focus-events on` to improve external-file refresh. Configure Option as Alt/Esc+ in Ghostty/iTerm2 for Alt movement. On some terminal setups Ctrl-S is intercepted by terminal flow control; if needed run `stty -ixon` in your shell. In standard Vim, Ctrl-H can be indistinguishable from Backspace depending on terminal encoding.

## Plugin-free Vim limitations

Without optional packages: no NERDTree or cross-tmux pane navigation, interactive fuzzy previews, graphical undo tree, buffer tabs, Startify, Git signs, automatic pairs, surround/multiple-cursor plugins, interactive aligner, Tree-sitter or live Markdown browser preview. Native netrw, file completion, quickfix, undo, `:make`, `:diffsplit`, and shell commands are available. Optional NERDTree and tmux navigation are independent of Neovim. Modern Vim may provide a bundled comment package; otherwise native comment mappings are unavailable.

## Updating and reproducibility

`:Lazy update` deliberately updates plugins; review and commit the resulting `lazy-lock.json` alongside the config. `:Lazy restore` restores recorded plugin revisions. On a new machine with a reviewed lockfile, the bootstrap restores it. No lockfile is included in the initial migration because actual upstream commits could not be resolved and installed in the build environment. First installation therefore resolves current revisions; external binaries and parsers are not pinned by the lockfile. For the normal linked configuration the lockfile is generated directly in the repository; commit it after checking the installed plugins. The isolated test has its own lockfile. Automatic plugin update checks are disabled. Parser updates are triggered on Tree-sitter plugin updates; use `:TSUpdate` manually if required.

### Diagnostics

`:Lazy`, `:Lazy profile`, `:checkhealth`, `:checkhealth vim.provider`, `:checkhealth nvim-treesitter`, `:ConformInfo`, `:InstallParsers`. For startup timing: `nvim --startuptime startup.log`. If Markdown preview is missing its server binary, inspect `:Lazy` build output; the upstream fork supplies its own build.lua. If on a distribution with older dependencies, install the official releases before rerunning the installer.

### Validation and upstream references

This package was assembled and statically checked; Vim 9.1 was available for isolated smoke tests. Neovim and upstream plugin downloads were unavailable in the build environment, so Neovim startup, plugin integrations, actual macOS installation and clipboard behavior require local verification. Use the isolated app name above first. Relevant upstream docs: [lazy.nvim](https://github.com/folke/lazy.nvim), [Tree-sitter](https://github.com/nvim-treesitter/nvim-treesitter), [FZF-Lua](https://github.com/ibhagwan/fzf-lua), [OneDark](https://github.com/navarasu/onedark.nvim), [Startify](https://github.com/mhinz/vim-startify), [Markdown preview](https://github.com/sammaji/markdown-preview.nvim), [NERDTree](https://github.com/preservim/nerdtree), [vim-tmux-navigator](https://github.com/christoomey/vim-tmux-navigator).
