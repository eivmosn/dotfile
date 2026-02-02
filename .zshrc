eval "$(fnm env --use-on-cd)"
eval "$(starship init zsh)"

# alias
alias d="pnpm run dev"
alias python=/usr/bin/python3
alias ff="fastfetch"

# pnpm
export PNPM_HOME="/Users/eivmosn/Library/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac
# pnpm end


export HOMEBREW_NO_ENV_HINTS=1
export HOMEBREW_NO_AUTO_UPDATE=1


# mkdir
function dir() {
  mkdir $1 && cd $1
}

# Zplug init 
source /opt/homebrew/Cellar/zplug/2.4.2/init.zsh

# Plugin list
zplug "zsh-users/zsh-syntax-highlighting"
zplug "zsh-users/zsh-autosuggestions"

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
