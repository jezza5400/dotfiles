# --- Oh My Zsh Configuration ---
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME=""

plugins=(
	git
	fzf
	zsh-autosuggestions
	zsh-syntax-highlighting
)

source "$ZSH/oh-my-zsh.sh"

zstyle ':omz:update' mode auto
zstyle ':omz:update' verbose default
zstyle ':omz:update' frequency 16

# --- User Configuration ---
alias clear='clear -T xterm-256color'
alias gsu='git submodule update --init --recursive'
alias dotfiles='/usr/bin/git --git-dir=$HOME/.dotfiles/ --work-tree=$HOME'
alias ffprobe='ffprobe -hide_banner'
alias ffmpeg='ffmpeg -hide_banner'
alias resolve-fix='pactl load-module module-null-sink media.class=Audio/Duplex sink_name=Resolve_Virtual node.description="Resolve_Virtual" audio.rate=48000 audio.channels=2'

ts-on() {
	warp-cli disconnect || return
	sudo systemctl start tailscaled
}

ts-off() {
	sudo systemctl stop tailscaled || return
	warp-cli connect
}

export LANG=en_AU.UTF-8
export EDITOR='micro'
export LESS=FRX
export CC=clang
export CXX=clang++

if [[ -n "$SSH_CONNECTION" ]]; then
	export VISUAL='micro'
elif [[ -n "$WAYLAND_DISPLAY$DISPLAY" ]] && command -v code &>/dev/null; then
	export VISUAL='code -w'
else
	export VISUAL='micro'
fi


# --- Enable tio (serial) bash autocompletion ---
if [[ -f /usr/share/bash-completion/completions/tio ]]; then
	autoload -Uz bashcompinit
	bashcompinit
	source /usr/share/bash-completion/completions/tio
fi


# --- PATH configuration ---
export PNPM_HOME="$HOME/.local/share/pnpm"

export PICO_SDK_PATH="$HOME/.pico-sdk/sdk/2.3.1"
export PICO_EXTRAS_PATH="$HOME/.pico-sdk/pico-extras"

path=(
	"$PNPM_HOME"
	"$PNPM_HOME/bin"
	"$HOME/bin"
	"$HOME/.local/bin"
	"$HOME/.dotnet/tools"
	/usr/local/bin
	/usr/sbin
	/sbin
	$path
)

typeset -U path fpath


# --- Custom Prompt Configuration ---
export VIRTUAL_ENV_DISABLE_PROMPT=1

venv_prompt() {
	[[ -z "$VIRTUAL_ENV" ]] && return

	local name="${VIRTUAL_ENV:t}"
	[[ "$name" == ".venv" ]] && name="${VIRTUAL_ENV:h:t}"

	print -r -- "%F{cyan}(${name})%f "
}

ssh_host_prompt() {
	[[ -z "$SSH_CONNECTION$SSH_TTY" ]] && return

	print -r -- "%B%(!.%F{red}.%F{green})%n@%m%f%b "
}

git_custom_status() {
	local raw
	raw=$(command git status --porcelain=v2 --branch 2>/dev/null) || return

	local branch="" oid="" upstream=""
	local ahead=0 behind=0
	local conflicts=0 staged=0 unstaged=0 untracked=0
	local line xy ab

	while IFS= read -r line; do
		case "$line" in
			"# branch.head "*)      branch="${line#\# branch.head }" ;;
			"# branch.oid "*)       oid="${line#\# branch.oid }" ;;
			"# branch.upstream "*)  upstream="${line#\# branch.upstream }" ;;
			"# branch.ab "*)
				ab="${line#\# branch.ab }"
				ahead="${${ab%% *}#+}"
				behind="${${ab##* }#-}"
				;;
			"u "*)                  (( conflicts++ )) ;;
			"1 "*|"2 "*)
				xy="${line[3,4]}"
				[[ "${xy[1]}" != "." ]] && (( staged++ ))
				[[ "${xy[2]}" != "." ]] && (( unstaged++ ))
				;;
			"? "*)                  (( untracked++ )) ;;
		esac
	done <<< "$raw"

	if [[ "$branch" == "(detached)" ]]; then
		branch="${oid[1,7]}"
	fi

	local indicators=""

	if [[ -z "$upstream" && "$branch" != "(detached)" ]]; then
		local unpushed
		unpushed=$(command git rev-list --count HEAD --not --remotes 2>/dev/null)
		if [[ -n "$unpushed" && "$unpushed" -gt 0 ]]; then
			indicators+=" %F{magenta}⇡${unpushed}?"
		else
			indicators+=" %F{magenta}new"
		fi
	else
		(( behind > 0 )) && indicators+=" %F{cyan}⇣${behind}"
		(( ahead > 0 ))  && indicators+=" %F{cyan}⇡${ahead}"
	fi

	(( conflicts > 0 )) && indicators+=" %F{red}~${conflicts}"
	(( staged > 0 ))    && indicators+=" %F{yellow}+${staged}"
	(( unstaged > 0 ))  && indicators+=" %F{yellow}!${unstaged}"
	(( untracked > 0 )) && indicators+=" %F{blue}?${untracked}"

	print -r -- "%B%F{cyan}git:(%b%F{red}${branch}%B%F{cyan})%b${indicators}%f "
}

PROMPT='$(venv_prompt)$(ssh_host_prompt)%(?:%B%F{green}->%f%b:%B%F{red}->%f%b) %B%F{blue}%~%f%b $(git_custom_status)%(!.#.$) '
