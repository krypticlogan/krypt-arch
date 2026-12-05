[[ -r "$HOME/.cargo/env" ]] && source "$HOME/.cargo/env"

# Keep user tools available without adding duplicate PATH entries.
typeset -U path
path=("$HOME/.local/bin" "${path[@]}")
[[ -d ${XDG_DATA_HOME:-$HOME/.local/share}/zvm/bin ]] &&
    path+=("${XDG_DATA_HOME:-$HOME/.local/share}/zvm/bin")

HISTFILE=${XDG_STATE_HOME:-$HOME/.local/state}/zsh/history
mkdir -p -- "${HISTFILE:h}"
HISTSIZE=10000
SAVEHIST=10000

bindkey -e
export ZSH="${ZSH:-$HOME/.oh-my-zsh}"
if [[ -r "$ZSH/oh-my-zsh.sh" ]]; then
    ZSH_THEME=robbyrussell
    plugins=(git zsh-autosuggestions)
    source "$ZSH/oh-my-zsh.sh"
    PROMPT="krypt ${PROMPT}"
else
    autoload -Uz compinit
    zsh_cache=${XDG_CACHE_HOME:-$HOME/.cache}/zsh
    mkdir -p -- "$zsh_cache"
    compinit -d "$zsh_cache/zcompdump"
    unset zsh_cache
    PROMPT='%F{blue}%n@%m%f %F{cyan}%~%f %# '
fi

setopt SHARE_HISTORY HIST_IGNORE_DUPS HIST_REDUCE_BLANKS
export ANI_CLI_QUALITY=best
export ANI_CLI_DOWNLOAD_DIR="$HOME/Downloads/Anime"
alias ls='ls --color=auto'
alias grep='grep --color=auto'
