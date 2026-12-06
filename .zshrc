# --- Powerlevel10k Instant Prompt ---
# Must stay at the very top.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
	source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi


# --- Oh My Zsh Configuration ---
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="powerlevel10k/powerlevel10k"


# --- Plugin Configuration ---
source /usr/share/fzf/key-bindings.zsh

plugins=(
	git
	fzf
	zsh-autosuggestions
	zsh-syntax-highlighting
)

# Load Oh My Zsh
source $ZSH/oh-my-zsh.sh

zstyle ':omz:update' mode auto
zstyle ':omz:update' verbose default
zstyle ':omz:update' frequency 1


# --- User Configuration ---
autoload -Uz run-help

alias help=run-help
alias clear='clear -T xterm-256color'
alias gsu='git submodule update --init --recursive'
alias dotfiles='/usr/bin/git --git-dir=$HOME/.dotfiles/ --work-tree=$HOME'
alias ffprobe='ffprobe -hide_banner'
alias ffmpeg='ffmpeg -hide_banner'

ts-on() {
	warp-cli disconnect 2>/dev/null
	sudo systemctl start tailscaled
}

ts-off() {
	sudo systemctl stop tailscaled
	warp-cli connect
}

export LANG=en_AU.UTF-8

# Preferred editor for local and remote sessions
export EDITOR='micro'

if [[ -n $SSH_CONNECTION ]]; then
	export VISUAL='micro'
elif [[ -n "$WAYLAND_DISPLAY$DISPLAY" ]] && command -v code &>/dev/null; then
	export VISUAL='code -w'
else
	export VISUAL='micro'
fi

export LESS=FRX
# export PICO_SDK_PATH="$HOME/pico/pico-sdk"
# export PICO_EXAMPLES_PATH="$HOME/pico/pico-examples"
# export PICO_EXTRAS_PATH="$HOME/pico/pico-extras"
# export PICO_PLAYGROUND_PATH="$HOME/pico/pico-playground"
export CC=clang
export CXX=clang++


# --- Enable tio (serial) bash autocompletion ---
autoload -U bashcompinit && bashcompinit
source /usr/share/bash-completion/completions/tio


# --- PATH configuration ---
export PNPM_HOME="$HOME/.local/share/pnpm"

path=(
	"$PNPM_HOME/bin"
	"$PNPM_HOME"
	$HOME/bin
	$HOME/.local/bin
	$HOME/.dotnet/tools
	/usr/local/bin
	$path
)

typeset -U path fpath


# --- Powerlevel10k Prompt Theme ---
[[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh
