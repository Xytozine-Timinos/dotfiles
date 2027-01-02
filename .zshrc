# All configurations are made by me Xgameisdabest
# Get ready because this code is gonna be messy

# Colors
green='\033[1;32m'
red='\033[1;31m'
cyan='\033[0;36m'
yellow='\e[0;33m'
reset='\033[0m'

# Check for config file if it exists
if [[ -d "$HOME/.config/dtf-config" ]]; then
	[[ -r "$HOME/.config/dtf-config/config" ]] && source "$HOME/.config/dtf-config/config"
fi

#ENVIRONMENT VARIABLES
export PATH=$HOME/bin:/usr/local/bin:$PATH
export PATH=$HOME/.cargo/bin:$PATH
export PATH=$HOME/go/bin:$PATH
export PATH=$HOME/.local/bin:$PATH
export PATH=$HOME/.spicetify:$PATH
export PATH=$HOME/bin:$PATH
export PATH=/home/linuxbrew/.linuxbrew/bin:$PATH
export EDITOR=nvim
export MANPAGER='nvim +Man!'
export ZSH="$HOME/.oh-my-zsh"
export LANG=en_US.UTF-8
export MANPATH="/usr/local/man:$MANPATH"
export COMMAND_NOT_FOUND_INSTALL_PROMPT=1

# Source the user configured variable use_tmux from the ~/.config/dtf-config/config file
: ${use_tmux:=false}
# Check the condition then played the tmux execution procedure
if [[ $use_tmux == "true" ]]; then
	# Standard guard clauses: ensure tmux exists, shell is interactive,
	# and we aren't already nested inside a tmux session.
	if command -v tmux &>/dev/null && [ -n "$PS1" ] && [[ ! "$TERM" =~ screen ]] && [[ ! "$TERM" =~ tmux ]] && [ -z "$TMUX" ]; then
		i=1
		# Loop to find an available session name
		# It stops if the session doesn't exist OR if it exists but no one is attached to it
		while tmux has-session -t "main-$i" 2>/dev/null &&
			[ -n "$(tmux list-clients -t "main-$i" 2>/dev/null)" ]; do
			((i++))
		done

		# -A: Attach if it exists, otherwise create
		# -s: Name the session "main-X"
		exec tmux new-session -A -s "main-$i" "trap 'tmux kill-session -t \"main-$i\"' EXIT; $SHELL"
	fi
	if [[ $- =~ i ]] && [[ -z "$TMUX" ]] && [[ -n "$SSH_TTY" ]]; then
		tmux attach-session -t ssh_tmux || tmux new-session -s ssh_tmux
	fi
fi

#ZSH COMPLETION
autoload -Uz compinit
compinit

#PACSTALL COMPLETION
autoload bashcompinit
bashcompinit
if [[ -f "/usr/share/bash-completion/completions/pacstall" ]]; then
	source /usr/share/bash-completion/completions/pacstall
fi

#KEYBINDINGS
bindkey '^[[1~' beginning-of-line
bindkey '^[[4~' end-of-line
bindkey '^ ' autosuggest-accept
bindkey '	' fzf-tab-complete

#PLUGINS
plugins=(
	zsh-autopair
	zsh-autosuggestions
	zsh-syntax-highlighting
	fzf-tab
	command-not-found
	sudo
)

#fzf-tab
zstyle ':completion:*:git-checkout:*' sort false
zstyle ':completion:*:descriptions' format '[%d]'
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
zstyle ':completion:*' menu no
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'lsd -1 --color always --icon always $realpath'
zstyle ':fzf-tab:*' switch-group '<' '>'
zstyle ':fzf-tab:*' prefix '·'
# give a preview of commandline arguments when completing `kill`
zstyle ':completion:*:*:*:*:processes' command "ps -u $USER -o pid,user,comm -w -w"
zstyle ':fzf-tab:complete:(kill|ps):argument-rest' fzf-preview \
	'[[ $group == "[process ID]" ]] && ps --pid=$word -o cmd --no-headers -w -w'
zstyle ':fzf-tab:complete:(kill|ps):argument-rest' fzf-flags --preview-window=down:3:wrap
# systemd
zstyle ':fzf-tab:complete:systemctl-*:*' fzf-preview 'SYSTEMD_COLORS=1 systemctl status $word'
zstyle ':fzf-tab:complete:systemctl-*:*' fzf-flags --preview-window=down:50%
# env vars
zstyle ':fzf-tab:complete:(-command-|-parameter-|-brace-parameter-|export|unset|expand):*' \
	fzf-preview 'echo ${(P)word}'
# commands
zstyle ':fzf-tab:complete:-command-:*' fzf-preview \
	'(out=$(tldr --color always "$word") 2>/dev/null && echo $out) || (out=$(MANWIDTH=$FZF_PREVIEW_COLUMNS man "$word") 2>/dev/null && echo $out) || (out=$(which "$word") && echo $out) || echo "${(P)word}"'
zstyle ':fzf-tab:complete:-command-:*' fzf-flags --preview-window=right:55%
# Image/path preview
zstyle ':fzf-tab:complete:(\||mv|rm|cp|cd|v|nvim):*' fzf-preview '
  if [ -d "$realpath" ]; then
    lsd --color always --icon always "$realpath"
  else
    case $(file --mime-type --brief "$realpath") in
      *image*) 
        kitten icat --clear --transfer-mode=stream --unicode-placeholder --stdin=no --place=${FZF_PREVIEW_COLUMNS}x${FZF_PREVIEW_LINES}@0x0 "$realpath" 
        ;;
      *) 
        # Optional: use bat or cat for text files instead of lsd
        batcat --color=always "$realpath" 2>/dev/null || cat "$realpath"
        ;;
    esac
  fi
'

#Oh-my-zsh settings options
DISABLE_AUTO_UPDATE=true
DISABLE_AUTO_TITLE=false
ENABLE_CORRECTION=false
COMPLETION_WAITING_DOTS=true
HIST_STAMPS="%T %d/%m/%y"
HISTSIZE=9999
source $ZSH/oh-my-zsh.sh

#function for verbose cd command
# Source the user configured variable verbose_coreutils_output from the ~/.config/dtf-config/config file
: ${verbose_coreutils_output:=true}
: ${lazygit_in_git_repo_dir:=false}
if [[ $- == *i* ]]; then
	# Set up the verbose output for all supported coreutils command
	if [[ "$verbose_coreutils_output" == "true" ]]; then
		alias mkdir="mkdir --verbose"
		alias rm="rm --verbose"
		alias rmdir="rmdir --verbose"
		alias mv="mv --verbose"
		alias cp="cp --verbose"
		alias ln="ln --verbose"
		alias chmod="chmod --verbose"
		alias chown="chown --verbose"
		alias chgrp="chgrp --verbose"
		alias chcon="chcon --verbose"
	fi

	#ALIASES

	if command -v lsd >/dev/null 2>&1 && { [[ "$XDG_SESSION_TYPE" == "wayland" ]] || [[ "$XDG_SESSION_TYPE" == "x11" ]]; }; then
		alias ls="lsd -t"
		alias lss="command ls"
	fi

	if command -v zoxide >/dev/null 2>&1; then
		eval "$(zoxide init zsh)"
		export _ZO_MAXAGE=120
		# 	alias cd="z"
		alias cdi="zi"
	fi

	if [[ $TERM == "xterm-kitty" ]] || [[ $TERMINAL == "kitty" ]]; then
		alias ssh="kitty +kitten ssh"
	fi

	# Reset caret to line after exit neovim
	nvim() {
		command nvim "$@"
		echo -ne "\e[6 q"
	}

	# lazygit() {
	# 	command lazygit "$@"
	# 	echo -ne "\e[6 q"
	# }

	alias sudo="sudo -B"
	alias consoleconfig="sudo dpkg-reconfigure console-setup "
	alias i3config="cd ~/.config/i3/"
	alias out="exit"
	alias quit="exit"
	alias zshconfig="nvim ~/.zshrc"
	alias zshreload="source ~/.zshrc"
	alias open=xdg-open
	alias poweroff="sudo poweroff"
	alias cls=clear
	alias du="du -h"
	alias lsl="ls -lt"
	alias lsla="ls -lta"
	alias lst='lsd --tree'
	alias py=python3
	alias nfetch=neofetch
	alias v=nvim
	alias lgit=lazygit
	alias suv="sudo -e"
	alias pwr-stat="powerprofilesctl get"
	alias pwr-max="powerprofilesctl set performance"
	alias pwr-mid="powerprofilesctl set balanced"
	alias pwr-low="powerprofilesctl set power-saver"
	alias rofi="rofi -x11"
	alias help=man
fi

# chpwd
chpwd() {
	# Actual cd verbose function
	if [[ "$verbose_coreutils_output" == "true" ]] && [[ $- == *i* ]]; then
		echo -e "${red}$OLDPWD${reset} ${yellow}~>${reset} ${green}$PWD${reset}" | sed "s/\/home\/$USER/~/g"
	fi

	if [[ -d ".git" ]] && [[ "$lazygit_in_git_repo_dir" == "true" ]] && command -v lazygit &>/dev/null; then
		lazygit
	fi
}

### DISPLAY ON STARTUP SECTION
####################################################
#DISTRO NAME AND VERSION
# Source /etc/os-release once in the current environment
if [[ -r /etc/os-release ]]; then
	source /etc/os-release
fi

# Build the codename string if VERSION_CODENAME exists
OS_CODENAME=""
if [[ -n "$VERSION_CODENAME" ]]; then
	OS_CODENAME="<Codename: $VERSION_CODENAME>"
fi

# Print the formatted output
echo -e " \033[1;32m\033[0m \033[1;33mDistro:\033[0m ${PRETTY_NAME:-Linux} $OS_CODENAME"

#KERNEL VERSION
if [[ -f /proc/version_signature ]]; then
	echo -e " \033[1;32m\033[0m \e[1;33mKernel Version:\033[0m $(cat /proc/version_signature)"
else
	echo -e " \033[1;32m\033[0m \e[1;33mKernel Version:\033[0m $(uname -r)"
fi

#LINUX USE DATE (claude helped me with this one)
linux_age() (
	birth=$(stat -c %w / | cut -d' ' -f1)
	[[ $birth == [0-9]* ]] || {
		exit 1
	}
	today=$(date +%F)

	IFS=- read -r by bm bd <<<"$birth"
	IFS=- read -r ty tm td <<<"$today"

	# date on which N full months have passed (31 Jan + 1 month = end of Feb)
	anchor() {
		local first last
		first=$(date -ud "$by-$bm-01 +$1 months" +%F)
		last=$(date -ud "$first +1 month -1 day" +%d)
		printf '%s-%02d' "${first%-*}" $((10#$bd < 10#$last ? 10#$bd : 10#$last))
	}

	total=$(((ty - by) * 12 + 10#$tm - 10#$bm))
	a=$(anchor $total)
	if [[ $a > $today ]]; then
		((total--))
		a=$(anchor $total)
	fi

	y=$((total / 12))
	m=$((total % 12))
	d=$((($(date -ud "$today" +%s) - $(date -ud "$a" +%s)) / 86400))

	# "1 year", "2 years"
	plural() {
		printf '%d %s' "$1" "$2"
		(($1 == 1)) || printf s
	}

	age=""
	((y > 0)) && age+="$(plural $y year) "
	((m > 0)) && age+="$(plural $m month) "
	# show days if non-zero, or if there is nothing else to show
	if ((d > 0)) || [[ -z $age ]]; then
		age+="$(plural $d day)"
	fi
	age=${age% } # trim trailing space

	echo -e " \033[1;32m\033[0m \e[1;33mUsed Linux since \033[1;36m$(date -d "$birth" +%d/%b/%Y)\e[1;33m for \033[1;31m$age\033[0m"
)

linux_age
#PACKAGE MANAGERS ALIASES
if [[ -f "$HOME/.easy_package_managers.sh" ]]; then
	source "$HOME/.easy_package_managers.sh"
fi
####################################################

#PROMPT
if [[ $XDG_SESSION_TYPE == "wayland" ]] || [[ $XDG_SESSION_TYPE == "x11" ]]; then
	autoload -Uz vcs_info
	precmd() { vcs_info; }
	zstyle ':vcs_info:git:*' formats '%b '

	newline=$'\n'
	ZSH_THEME_GIT_PROMPT_PREFIX="${newline} %F{#ff6f91}%B󰊢%f%b %F{#e0e6ed}%B(%f%b %F{#94e2d5}%B"
	ZSH_THEME_GIT_PROMPT_SUFFIX="%f%b%F{#e0e6ed}%B )%f%b"
	ZSH_THEME_GIT_PROMPT_CLEAN=" %F{#a6e3a1}%B%f%b"
	ZSH_THEME_GIT_PROMPT_DIRTY=" %F{#ff6f91}%B%f%b"
	ZSH_THEME_GIT_PROMPT_ADDED=" %F{#ff6f91}%B󰆺%f%b"
	ZSH_THEME_GIT_PROMPT_AHEAD=" %F{#94e2d5}%B%f%b"
	ZSH_THEME_GIT_PROMPT_AHEAD_REMOTE=" %F{#94e2d5}%B %f%b"
	ZSH_THEME_GIT_PROMPT_BEHIND=" %F{#f9e2af}%B%f%b"
	ZSH_THEME_GIT_PROMPT_BEHIND_REMOTE=" %F{#f9e2af}%B %f%b"

	PS2='%B%F{#797d8a}     ↪%f%b '

	PROMPT='$(git_prompt_info)
  %B%(?:%F{#a6e3a1}%f:%F{#ff6f91}%f) %F{#f9e2af}<%f%F{#89b4fa} %f%F{#94e2d5}%m%f%F{#f9e2af}>%f
  %F{#e0e6ed}%~%f %(?:%F{#a6e3a1}λ%f%b:%F{#ff6f91}λ%f%b)  '

	RPROMPT='%(?:%B%F{#a6e3a1}|%f%F{#e0e6ed}%f%T%F{#a6e3a1}|%f%b %B%F{#a6e3a1}✔%f%b:%B%F{#ff6f91}|%f%F{#e0e6ed}%f%T%F{#ff6f91}|%f%b %B%F{#ff6f91}✗%f%b)%F{#e0e6ed}%f '
else
	PS2='     \> '

	PROMPT='
<Hostname: %m> - [tty%l]
 %~ >  '

	RPROMPT='|%T|'
fi

if [[ -d "$HOME/.config/dtf-config" ]]; then
	[[ -r "$HOME/.config/dtf-config/zsh-custom-config" ]] && source "$HOME/.config/dtf-config/zsh-custom-config"
fi
echo -ne "\e[6 q"
