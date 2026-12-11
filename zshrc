# zmodload zsh/zprof

alias stm32-activate='source ~/bin/stm32-activate'

# refresh tmux session env variables
if [ -n "$TMUX" ]; then                                                                               
  function refresh {                                                                                
    export DISPLAY="$(/usr/bin/tmux show-env | sed -n 's/^DISPLAY=//p')"
    export SSH_CONNECTION="$(/usr/bin/tmux show-env | sed -n 's/^SSH_CONNECTION=//p')"
  }                                                                                                 
else                                                                                                  
  function refresh { }                                                                              
fi

function preexec() {
    refresh
}

# ubuntu command-not-found utility
if [ -e /etc/zsh_command_not_found ]; then
    source /etc/zsh_command_not_found
fi

# stm32cubeide
if [ -s ~/stm32cubeide/stm32cubeide ]; then
    export PATH="$HOME/stm32cubeide:$PATH"
fi

if which batcat > /dev/null; then
    alias bat='batcat'
fi

if [ -f "${ZDOTDIR:-$HOME}/.antidote/antidote.zsh" ]; then
    source "${ZDOTDIR:-$HOME}/.antidote/antidote.zsh"
    antidote load
fi

autoload -Uz compinit
compinit

# Complete commands after `start` as if it were not present.
compdef _precommand start

if command -v mise > /dev/null; then
    eval "$(mise activate zsh)"
fi

if which lsd > /dev/null; then
    alias ls='lsd'
    alias l='lsd -lah'
    alias la='lsd -lAh'
    alias ll='lsd -lh'
fi


if [ -d ~/go/bin ]; then
    export PATH="$HOME/go/bin:$PATH"
fi

if [ -d  ~/.fly ]; then
    export FLYCTL_INSTALL="${HOME}/.fly"                                       
    export PATH="$FLYCTL_INSTALL/bin:$PATH"    
fi

if which fnm > /dev/null; then
    eval "$(fnm env --use-on-cd --shell zsh)"
elif [ -f ~/.nvm/nvm.sh ]; then
    source ~/.nvm/nvm.sh
    source ~/.nvm/bash_completion
fi

if [ -d ~/.local/bin ]; then
    export PATH="$HOME/.local/bin:$PATH"
fi

if [ -d ~/bin ]; then
    export PATH="$HOME/bin:$PATH"
fi

if [ -d ~/apps ]; then
    export PATH="$HOME/apps:$PATH"
fi

# fix git branch paging
export LESS=-FRX
alias tf="tmux-sessionizer"
alias ts="tmux-ssh"

# prevent systemd clearing tmux sessions on logout
if ps -C systemd > /dev/null; then
    alias tmux='systemd-run --quiet --scope --user tmux'
fi

if which starship > /dev/null; then
    eval "$(starship init zsh)"
fi

venv() {
    source ~/.venv/venv/bin/activate
}

ipython_check() {
    ipython_path=$(whence -p ipython)

    if [[ -z "$ipython_path" ]]; then
        venv
        ipython_path=$(whence -p ipython)

        if [[ -z "$ipython_path" ]]; then
            echo "ipython still not found after activating the virtual environment."
            return 1
        fi
    fi
    "$ipython_path" "$@"
}

alias pwreset="systemctl --user restart pipewire"
alias ttn-lw-cli=ttn-lw-stack.ttn-lw-cli


# Reuse ssh-agent if available, otherwise start a new one
if [ -z "$SSH_AUTH_SOCK" ] || ! ssh-add -l &>/dev/null; then
    eval "$(ssh-agent -s)" >/dev/null
fi

# Find the latest Zig version in ~/zig and add it to PATH
if [ -d "$HOME/zig" ]; then
    LATEST_ZIG=$(ls -d $HOME/zig/zig-linux-x86_64-* | sort -V | tail -n 1)
    if [ -n "$LATEST_ZIG" ]; then
        export PATH="$LATEST_ZIG:$PATH"
    fi
fi

# zprof

[ -f "$HOME/.local/bin/env" ] && . "$HOME/.local/bin/env"

# bun completions
[ -s "/home/callum/.bun/_bun" ] && source "/home/callum/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

alias ssw="sway-session"

# zr <host> [path]: open a folder (or file) on <host> in Zed.
# Relative paths are relative to your home on the remote; tab-completion
# lists remote paths over ssh.
zr() {
  local host=$1 target=${2:-.}
  if [[ $target != /* ]]; then
    target=$(ssh -o BatchMode=yes "$host" "realpath -e -- ${(q)target}") || return
  fi
  zed "ssh://$host$target"
}
_zr() {
  _arguments \
    '1:host:_ssh_hosts' \
    '2:remote path:{_remote_files -h $words[2] -- ssh}'
}
compdef _zr zr
