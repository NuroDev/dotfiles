if command -v starship &> /dev/null; then
  eval "$(starship init zsh)"
fi

plugins=(
	ansible
	brew
	deno
	docker
	docker-compose
	git
	kubectl
	last-working-dir
	macos
	terraform
)

if [ -d $HOMEBREW_PREFIX/share/zsh-autosuggestions ]; then
  source "$HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
fi

# oh-my-zsh runs the only compinit, so every completion dir must be on fpath
# first; its brew plugin adds site-functions only after compinit
typeset -U fpath
fpath=("$HOMEBREW_PREFIX/share/zsh-completions" $fpath "$HOMEBREW_PREFIX/share/zsh/site-functions")

if [ -f "$ZSH/oh-my-zsh.sh" ]; then
	source $ZSH/oh-my-zsh.sh
else
	autoload -Uz compinit && compinit
fi

if [ -d "$HOMEBREW_PREFIX/opt/rustup/bin" ]; then
	export PATH="$HOMEBREW_PREFIX/opt/rustup/bin:$PATH"
fi

if [ -f "${XDG_CONFIG_HOME:-$HOME/.config}/vite-plus/env" ]; then
	. "${XDG_CONFIG_HOME:-$HOME/.config}/vite-plus/env"
fi

# written once by `cf complete zsh --install`, and after an upgrade cf rewrites
# it the next time it answers a completion, so startup never runs cf
cf_completion="${XDG_CONFIG_HOME:-$HOME/Library/Preferences}/cloudflare/completions/cf.zsh"
if [ -f "$cf_completion" ]; then
	source "$cf_completion"
fi
unset cf_completion

# pnpm's script is a stub that asks `pnpm completion-server` on each TAB, but
# the stub itself changes between pnpm versions. Source the cached copy and
# refresh it in the background when missing or a day old, so startup never
# waits on pnpm. It runs from / so a project's pinned pnpm doesn't write it
if (( $+commands[pnpm] )); then
	pnpm_completion="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/pnpm-completion.zsh"
	pnpm_completion_stale=($pnpm_completion(N.mh+24))

	if [[ -s $pnpm_completion ]]; then
		source "$pnpm_completion"
	fi

	if [[ ! -s $pnpm_completion || -n $pnpm_completion_stale ]]; then
		(
			script="$(builtin cd -q / && pnpm completion zsh)" &&
				[[ -n $script ]] &&
				mkdir -p "${pnpm_completion:h}" &&
				print -r -- "$script" > "$pnpm_completion.$$" &&
				mv -f "$pnpm_completion.$$" "$pnpm_completion"
		) &> /dev/null &!
	fi

	unset pnpm_completion pnpm_completion_stale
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
