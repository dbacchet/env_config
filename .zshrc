# ============================================================
# ZSH CONFIGURATION -- macOS (Apple Silicon / Intel) and Linux
# Repository: ~/.env_config/.zshrc
# Reload: exec zsh
# No packages or plugins are downloaded during startup.
# ============================================================

# --- PATH and Homebrew --------------------------------------
# Preserve inherited paths, and remove duplicates.
typeset -U path PATH fpath
if (( $+commands[brew] )); then
    eval "$(brew shellenv)"
elif [[ -x /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -x /usr/local/bin/brew ]]; then
    eval "$(/usr/local/bin/brew shellenv)"
elif [[ -x /home/linuxbrew/.linuxbrew/bin/brew ]]; then
    eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
fi
[[ -d "$HOME/.local/bin" ]] && path=("$HOME/.local/bin" $path)
[[ -d "$HOME/bin" ]] && path=("$HOME/bin" $path)
export PATH

# --- Machine-specific settings ------------------------------
# Optional SDK paths and environment overrides; keep secrets out of Git.
if [[ -r "${XDG_CONFIG_HOME:-$HOME/.config}/zsh/local.zsh" ]]; then
    source "${XDG_CONFIG_HOME:-$HOME/.config}/zsh/local.zsh"
fi

# --- Oh My Zsh ----------------------------------------------
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="dbacchet"
zstyle ':omz:update' mode disabled  # Update manually: omz update
DISABLE_UNTRACKED_FILES_DIRTY="true"
# Git aliases; prefer zoxide when installed, otherwise retain z.
plugins=(git)
if (( ! $+commands[zoxide] )); then
    plugins+=(z)
fi
if [[ -r "$ZSH/oh-my-zsh.sh" ]]; then
    source "$ZSH/oh-my-zsh.sh"
else
    # Portable fallback on machines without Oh My Zsh.
    PROMPT='%F{cyan}%n:%~%f %# '
    zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
    autoload -Uz compinit
    compinit
fi

# --- Editors ------------------------------------------------
# vim and vimdiff use Neovim when installed.
# /usr/bin/vim or 'command vim' bypasses the alias.
if (( $+commands[nvim] )); then
    alias vim='nvim'
    alias vimdiff='nvim -d'
    alias v='nvim'
    alias vd='nvim -d'
    export EDITOR=nvim
elif (( $+commands[vim] )); then
    alias v='vim'
    alias vd='vim -d'
    export EDITOR=vim
else
    alias v='vi'
    export EDITOR=vi
fi
export VISUAL="$EDITOR"

# --- History ------------------------------------------------
# Share commands across terminals and tmux panes.
HISTFILE="${HISTFILE:-$HOME/.zsh_history}"
HISTSIZE=100000
SAVEHIST=50000
setopt EXTENDED_HISTORY SHARE_HISTORY
setopt HIST_IGNORE_DUPS HIST_SAVE_NO_DUPS HIST_FIND_NO_DUPS
setopt HIST_EXPIRE_DUPS_FIRST HIST_IGNORE_SPACE INTERACTIVE_COMMENTS

# --- Command line editing -----------------------------------
# Emacs-style shortcuts: Ctrl-A/E (start/end), Ctrl-W (delete word).
# Inside tmux, Ctrl-A is the prefix; use Ctrl-A a to send it.
bindkey -e

# --- Personal aliases ---------------------------------------
# Search filenames: rgf main.cpp
if (( $+commands[rg] )); then
    function rgf {
        rg --files --hidden --glob '!.git' | rg "$@"
    }
fi
alias envconfig='cd "$HOME/.env_config"'
alias zshconfig='$EDITOR "$HOME/.env_config/.zshrc"'
alias tmuxconfig='$EDITOR "$HOME/.tmux.conf"'
alias vimconfig='$EDITOR "$HOME/.vimrc"'
alias nvimconfig='$EDITOR "${XDG_CONFIG_HOME:-$HOME/.config}/${NVIM_APPNAME:-nvim}/init.lua"'
alias reload='exec zsh'
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias ll='ls -lh'
alias la='ls -lah'
# No python alias, thefuck integration, or forced tmux -2 option.

# --- Platform-specific ls colors ----------------------------
case "$OSTYPE" in
    darwin*|*bsd*)
        export LSCOLORS=ExfxcxdxBxegedabagacad
        alias ls='ls -G'
        ;;
    linux*)
        alias ls='ls --color=auto'
        ;;
esac

# --- FZF shell integration ----------------------------------
# Ctrl-R: fuzzy history; Ctrl-T: select files; Alt-C: cd.
# ** followed by Tab: fuzzy completion.
if (( $+commands[rg] )); then
    export FZF_DEFAULT_COMMAND="rg --files --hidden --glob '!.git'"
    export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
fi
# Modern integration only (FZF 0.48+). Bootstrap checks compatibility.
if (( $+commands[fzf] )); then
    source <(fzf --zsh)
fi

# --- Smart directory navigation -----------------------------
# z project: jump to directory; zi: fuzzy directory selection.
if (( $+commands[zoxide] )); then
    eval "$(zoxide init zsh)"
fi

# --- Autosuggestions ----------------------------------------
# Ghost text from history. Right Arrow or End accepts suggestion.
# Load from Homebrew, Linux packages, or Oh My Zsh custom plugins.
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=8'
for _plugin in \
    "${ZSH_CUSTOM:-$ZSH/custom}/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh" \
    "${HOMEBREW_PREFIX:-/nonexistent}/share/zsh-autosuggestions/zsh-autosuggestions.zsh" \
    /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh \
    /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
do
    if [[ -r "$_plugin" ]]; then
        source "$_plugin"
        break
    fi
done
unset _plugin

# --- Syntax highlighting (must load last) --------------------
# Highlights commands, strings, paths and unknown commands.
for _plugin in \
    "${ZSH_CUSTOM:-$ZSH/custom}/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" \
    "${HOMEBREW_PREFIX:-/nonexistent}/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" \
    /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh \
    /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
do
    if [[ -r "$_plugin" ]]; then
        source "$_plugin"
        break
    fi
done
unset _plugin
