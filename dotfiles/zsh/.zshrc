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
    plugins=(git)
    for plugins_dir in "${ZSH_CUSTOM:-$ZSH/custom}/plugins" "$ZSH/plugins"; do
        if [[ -r "$plugins_dir/zsh-autosuggestions/zsh-autosuggestions.plugin.zsh" ]]; then
            plugins+=(zsh-autosuggestions)
            break
        fi
    done
    unset plugins_dir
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
if (( ! $+functions[_zsh_autosuggest_start] )) &&
    [[ -r /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ]]; then
    source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
fi

setopt SHARE_HISTORY HIST_IGNORE_DUPS HIST_REDUCE_BLANKS
# Keep terminal pickers in the desktop palette when no custom options are set.
if [[ -z ${FZF_DEFAULT_OPTS:-} ]]; then
    export FZF_DEFAULT_OPTS='--color=fg:#f4effa,bg:-1,hl:#bf9ecb,fg+:#f4effa,bg+:#50435f,hl+:#dab9e2,prompt:#bf9ecb,pointer:#bf9ecb'
fi

export ANI_CLI_MODE="${ANI_CLI_MODE:-dub}"
export ANI_CLI_QUALITY=best
export ANI_CLI_DOWNLOAD_DIR="$HOME/downloads/Anime"
alias ls='ls --color=auto'
alias grep='grep --color=auto'
