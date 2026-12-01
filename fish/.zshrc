# =========================================================
# ZINIT BOOTSTRAP
# =========================================================

if [[ ! -f $HOME/.local/share/zinit/zinit.git/zinit.zsh ]]; then
    echo "Installing Zinit..."
    mkdir -p "$HOME/.local/share/zinit"
    git clone https://github.com/zdharma-continuum/zinit \
        "$HOME/.local/share/zinit/zinit.git"
fi

source "$HOME/.local/share/zinit/zinit.git/zinit.zsh"

autoload -Uz _zinit
(( ${+_comps} )) && _comps[zinit]=_zinit


# =========================================================
# BASIC SHELL OPTIONS (must be early)
# =========================================================

HISTSIZE=10000
SAVEHIST=10000

setopt INC_APPEND_HISTORY
setopt SHARE_HISTORY
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_ALL_DUPS
setopt AUTO_CD
setopt NO_BEEP


# =========================================================
# PLUGINS (FAST + MODERN SETUP)
# =========================================================

# --- autosuggestions (fish-like inline suggestions)
zinit light zsh-users/zsh-autosuggestions

# --- syntax highlighting (must be last in plugins section)
zinit light zsh-users/zsh-syntax-highlighting

# --- improved completions
zinit light zsh-users/zsh-completions

# --- history substring search
zinit light zsh-users/zsh-history-substring-search

bindkey '^[[A' history-substring-search-up
bindkey '^[[B' history-substring-search-down


# =========================================================
# FZF + MODERN COMPLETION EXPERIENCE
# =========================================================

# fzf completion
zinit ice wait lucid
zinit snippet /usr/share/fzf/completion.zsh

# fzf-tab (THIS is the fish-like completion upgrade)
zinit light Aloxaf/fzf-tab


# =========================================================
# COMPLETION SYSTEM (IMPORTANT ORDER)
# =========================================================

autoload -Uz compinit
compinit

# required for async zinit plugins
zinit cdreplay -q


# =========================================================
# AUTOSUGGESTIONS CONFIG
# =========================================================

ZSH_AUTOSUGGEST_STRATEGY=(history completion)
ZSH_AUTOSUGGEST_USE_ASYNC=true


# =========================================================
# MODERN CLI TOOL REPLACEMENTS
# =========================================================

# eza (ls replacement)
alias ls="eza --icons --group-directories-first"
alias ll="eza -lh"
alias la="eza -lah"

# bat (cat replacement)
alias cat="bat"

# ripgrep
alias grep="rg"

# fd (find replacement)
alias find="fd"

# better defaults
alias rg="rg --hidden --follow --smart-case"
alias fd="fd --hidden --follow --exclude .git"


# =========================================================
# ZOXIDE (better cd)
# =========================================================

eval "$(zoxide init zsh)"
alias cd="z"
alias zi="zoxide query -i"


# =========================================================
# FZF DEFAULTS
# =========================================================

export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'


# =========================================================
# CURSOR MOVEMENT (ALT + ARROWS like a text editor)
# =========================================================
# Ctrl + Arrow (optional but nice)
bindkey '^[[1;5D' backward-word
bindkey '^[[1;5C' forward-word

bindkey '^[[H' beginning-of-line
bindkey '^[[F' end-of-line

# =========================================================
# STARSHIP PROMPT
# =========================================================

eval "$(starship init zsh)"


# =========================================================
# FASTFETCH (only on interactive shells)
# =========================================================

if [[ $- == *i* ]]; then
    fastfetch
fi


# =========================================================
# PATH (clean)
# =========================================================

export PATH="$PATH:$HOME/.spicetify"

