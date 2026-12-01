# uv to PATH
export PATH="/home/sam_sepi0l/.local/bin:$PATH"

# .cargo/bin to PATH
export PATH="/home/sam_sepi0l/.cargo/bin:$PATH"

# spicetify
export PATH=$PATH:/home/sam_sepi0l/.spicetify

# So GTK4 applications work when sending dead keys
export GTK_IM_MODULE=simple

export WLR_RENDERER=vulkan

# So Electron uses Wayland instead of X11
export ELECTRON_OZONE_PLATFORM_HINT=wayland

export QT_WAYLAND_DISABLE_WINDOWDECORATION=1
export QT_QPA_PLATFORMTHEME=qt6ct

# This is to (temporarily) fix font rendering on QWebEngineView 6
# (qutebrowser, goldendict etc.)
# https://bugreports.qt.io/browse/QTBUG-113574
export QT_SCALE_FACTOR_ROUNDING_POLICY=RoundPreferFloor

EDITOR=nvim
HISTCONTROL=ignoredups
HISTSIZE=10000
HISTFILESIZE=10000

# Aliases
#alias ls='eza'
alias ls='lsd'

alias cat='bat'
alias cd='z'
alias find='fd'
alias grep='rg'

alias du='dust'
alias df='duf'

alias ps='procs'
alias tree='broot'

#alias top='btm'
alias top='gtop'

alias curl='curlie'

if [ -n "${BASH_VERSION:-}" ] && [ -f "$HOME/.bashrc" ]; then
    . "$HOME/.bashrc"
fi
