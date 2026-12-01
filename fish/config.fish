if status is-interactive
    # Commands to run in interactive sessions can go here

    # Initialize zoxide
    zoxide init fish | source

    # Aliases
    alias ls='eza'
    alias cat='bat'
    alias cd='z'
    alias find='fd'
    alias grep='rg'
    alias du='dust'

    fastfetch
end
