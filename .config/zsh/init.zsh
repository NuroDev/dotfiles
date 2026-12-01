if command -v starship &> /dev/null; then
  eval "$(starship init zsh)"
fi

if [ -d $HOMEBREW_PREFIX/share/zsh-autosuggestions ]; then
  source "$HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
fi

zsh_cache="${XDG_CACHE_HOME:-$HOME/.cache}/zsh"

# every completion dir must be on fpath before the only compinit
typeset -U fpath
fpath=("$zsh_cache/completions" "$HOMEBREW_PREFIX/share/zsh-completions" $fpath "$HOMEBREW_PREFIX/share/zsh/site-functions")

# docker's own completions beat zsh's bundled _docker; regenerate them only
# when the binary changes
if (( $+commands[docker] )); then
	docker_completion="$zsh_cache/completions/_docker"

	if [[ ! -s $docker_completion || $commands[docker] -nt $docker_completion ]]; then
		mkdir -p "${docker_completion:h}" &&
			docker completion zsh > "$docker_completion.tmp" &&
			mv -f "$docker_completion.tmp" "$docker_completion"
	fi

	unset docker_completion
fi

# full compinit, with its security audit, at most once a day; otherwise trust
# the dump. Delete the dump to pick up a new completion file straight away
autoload -Uz compinit
zcompdump="$zsh_cache/zcompdump-$ZSH_VERSION"
zcompdump_stale=($zcompdump(N.mh+24))

if [[ -s $zcompdump && -z $zcompdump_stale ]]; then
	compinit -C -d "$zcompdump"
else
	compinit -d "$zcompdump" && touch "$zcompdump"
fi

[[ $zcompdump.zwc -nt $zcompdump ]] || zcompile "$zcompdump" &!
unset zcompdump zcompdump_stale zsh_cache

if [ -d "$HOMEBREW_PREFIX/opt/rustup/bin" ]; then
	export PATH="$HOMEBREW_PREFIX/opt/rustup/bin:$PATH"
fi

# must follow compinit, because it registers vp completions only when compdef
# exists, and precede the `cf` completion block below, which needs cf on PATH
if [ -f "${XDG_CONFIG_HOME:-$HOME/.config}/vite-plus/env" ]; then
	. "${XDG_CONFIG_HOME:-$HOME/.config}/vite-plus/env"
fi

# shortcut: `cf complete zsh` emits static text but costs ~290ms, so cache it
# until the binary changes; clear the cache by hand if Vite+ ever ships new
# completions without touching the `vp` binary
if (( $+commands[cf] )); then
	cf_completion="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/cf-completion.zsh"

	if [[ ! -s $cf_completion || $commands[cf] -nt $cf_completion ]]; then
		# via a temp file, so a crashed generator cannot leave a
		# truncated cache that every later shell would source
		mkdir -p "${cf_completion:h}" &&
			cf complete zsh > "$cf_completion.tmp" &&
			mv -f "$cf_completion.tmp" "$cf_completion"
	fi

	source "$cf_completion"
	unset cf_completion
fi

if (( $+commands[rex] )); then
	source <(rex completion zsh)
fi

# must load after everything that defines widgets
if [ -d $HOMEBREW_PREFIX/share/zsh-syntax-highlighting ]; then
	source "$HOMEBREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
fi

# must load after zsh-syntax-highlighting
if [ -d $HOMEBREW_PREFIX/share/zsh-history-substring-search ]; then
	source "$HOMEBREW_PREFIX/share/zsh-history-substring-search/zsh-history-substring-search.zsh"
	bindkey '^[[A' history-substring-search-up
	bindkey '^[[B' history-substring-search-down
	[[ -n $terminfo[kcuu1] ]] && bindkey "$terminfo[kcuu1]" history-substring-search-up
	[[ -n $terminfo[kcud1] ]] && bindkey "$terminfo[kcud1]" history-substring-search-down
	bindkey -M emacs '^P' history-substring-search-up
	bindkey -M emacs '^N' history-substring-search-down
fi
