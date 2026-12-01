if status is-interactive
    # Commands to run in interactive sessions can go here

    # Initialize zoxide
    zoxide init fish | source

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

    fastfetch
end
