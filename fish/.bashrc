HISTCONTROL=ignoredups
HISTSIZE=10000
HISTFILESIZE=10000
EDITOR=nvim

# Display the current Git branch in the Bash prompt
function git_branch() {
    if [ -d .git ] ; then
        printf "%s" "($(git branch 2> /dev/null | awk '/\*/{print $2}'))";
    fi
}

# Initialize Nix shell
. "/etc/profile.d/nix.sh"

# Initialize ble.sh
source -- ~/.local/share/blesh/ble.sh

# Initialize zoxide
eval "$(zoxide init bash)"

# Initialize unified config
# source -- ~/.bash_profile

# Add uv to path
# export PATH="/home/sam_sepi0l/.local/bin:$PATH"

# Add .cargo/bin to PATH
# export PATH="/home/sam_sepi0l/.cargo/bin:$PATH"

# Aliases
# alias ls='eza'
# alias cat='bat'
# alias cd='z'
# alias find='fd'
# alias grep='rg'
# alias du='dust'

# Set the prompt
function bash_prompt(){
    PS1='\e[1;37m[\u@\H: \W $(git_branch)] \$ \e[0m'
}

bash_prompt
fastfetch

