# ─────────────────────────────────────────
# History
# ─────────────────────────────────────────
HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=$HISTSIZE
setopt extended_history hist_expire_dups_first hist_ignore_dups hist_ignore_space hist_verify share_history

history() {
	builtin fc -l -t '%d/%m/%Y' "${@:-1}"
}

# ─────────────────────────────────────────
# Set complete path
# ─────────────────────────────────────────
export PATH="$HOME/.local/bin:$PATH:./bin"

# ─────────────────────────────────────────
# Shell options
# ─────────────────────────────────────────
setopt auto_cd auto_pushd pushd_ignore_dups pushd_minus
setopt always_to_end complete_in_word interactive_comments long_list_jobs no_flow_control prompt_subst

# ─────────────────────────────────────────
# Pager, colours and word boundaries
# ─────────────────────────────────────────
export PAGER=less
export LESS=-R
export LS_COLORS="di=1;36:ln=35:so=32:pi=33:ex=31:bd=34;46:cd=34;43:su=30;41:sg=30;46:tw=30;42:ow=30;43"
WORDCHARS=''

# ─────────────────────────────────────────
# Completion (compinit runs in init.zsh)
# ─────────────────────────────────────────
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{[:lower:][:upper:]}={[:upper:][:lower:]}' 'r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' special-dirs true
zstyle ':completion:*' use-cache yes
zstyle ':completion:*' cache-path "${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
zstyle ':completion:*:cd:*' tag-order local-directories directory-stack path-directories
zstyle ':completion:*:*:*:*:processes' command "ps -u $USERNAME -o pid,user,comm -w -w"
zstyle ':completion:*:*:kill:*:processes' list-colors '=(#b) #([0-9]#) ([0-9a-z-]#)*=01;34=0=01'

# ─────────────────────────────────────────
# Key bindings (emacs)
# ─────────────────────────────────────────
bindkey -e

autoload -Uz bracketed-paste-magic edit-command-line url-quote-magic
zle -N bracketed-paste bracketed-paste-magic
zle -N edit-command-line
zle -N self-insert url-quote-magic

bindkey ' ' magic-space
bindkey '^X^E' edit-command-line
bindkey '^[[H' beginning-of-line
bindkey '^[[F' end-of-line
bindkey '^[OH' beginning-of-line
bindkey '^[OF' end-of-line
bindkey '^[[3~' delete-char
bindkey '^[[3;5~' kill-word
bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word
bindkey '^[[5~' up-line-or-history
bindkey '^[[6~' down-line-or-history
bindkey '^[[Z' reverse-menu-complete
bindkey '^[m' copy-prev-shell-word
bindkey '^[w' kill-region
bindkey -s '^[l' '^q ls\n'
