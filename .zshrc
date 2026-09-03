# Keep user-level tools available.
. "$HOME/.local/bin/env"

# fnm is the only Node.js version manager.
eval "$(fnm env --use-on-cd --shell zsh)"

# alias
alias d="pnpm run dev"
alias python=/usr/bin/python3
alias ff="fastfetch"

alias ll='ls -laG'
alias la='ls -A'
alias l='ls -CF'

alias flush='sudo dscacheutil -flushcache'

alias vpscheck='/opt/homebrew/bin/bash <(curl -Ls https://IP.Check.Place)'

export HOMEBREW_NO_ENV_HINTS=1
export HOMEBREW_NO_AUTO_UPDATE=1

export LANG=en_US.UTF-8
export LC_CTYPE=en_US.UTF-8
unset LC_ALL

# yazi
function y() {
	local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
	command yazi "$@" --cwd-file="$tmp"
	IFS= read -r -d '' cwd < "$tmp"
	[ "$cwd" != "$PWD" ] && [ -d "$cwd" ] && builtin cd -- "$cwd"
	rm -f -- "$tmp"
}

# code zshrc
function zz() {
  code ~/.zshrc
}

# source zshrc
function zs() {
  source ~/.zshrc
}

# mkdir
function dir() {
  mkdir $1 && cd $1
}

# Zplug init 
source /opt/homebrew/Cellar/zplug/2.4.2/init.zsh

# Plugin list
zplug "zsh-users/zsh-syntax-highlighting"
zplug "zsh-users/zsh-autosuggestions"
zplug "zdharma-continuum/fast-syntax-highlighting"

# Install plugins if there are plugins that have not been installed
if ! zplug check --verbose; then
    printf "Install? [y/N]: "
    if read -q; then
        echo; zplug install
    fi
fi

zplug load 


# thefuck
eval $(thefuck --alias fuck)


# Starship prompt
eval "$(starship init zsh)"

export PATH="$HOME/.local/bin:$PATH"

# DeepSeek Harness: use the fixed installation instead of npx auto-downloads
alias dsh="$HOME/.npx-tools/deepseek-harness/node_modules/.bin/dsh"
