export EDITOR=nvim
export CLAUDE_CODE_TMPDIR="${HOME}/.cache/claude/tmp"

if [ -z "${DOTFILES}" ]; then
    export DOTFILES="${HOME}/dotfiles"
fi

if [ -f ~/.bashrc ]; then
    . ~/.bashrc
fi

export PATH=$HOME/.local/nvim/bin:$PATH
export PATH=$HOME/.local/bin:$PATH
if [ -d "$HOME/.moon/bin" ]; then
    export PATH=$HOME/.moon/bin:$PATH
fi
export PATH=$PATH:$HOME/bin

osrelease=/proc/sys/kernel/osrelease
if [[ -f ${osrelease} && "$(< ${osrelease})" == *microsoft* ]]; then 
    export LIBGL_ALWAYS_INDIRECT=1
    export WSL_HOST=$(tail -1 /etc/resolv.conf | cut -d' ' -f2)
    export DISPLAY=$WSL_HOST:0

    export BROWSER="${DOTFILES}/tool/winopen"
    ulimit -c unlimited
fi

if [ -f "$HOME/.local/.bash_profile" ]; then
    source "$HOME/.local/.bash_profile"
fi
eval "$(mise activate bash)"
