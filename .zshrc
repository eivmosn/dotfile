# ---------- 基础环境 ----------
. "$HOME/.local/bin/env"

export HOMEBREW_NO_ENV_HINTS=1
export HOMEBREW_NO_AUTO_UPDATE=1
export LANG=en_US.UTF-8
export LC_CTYPE=en_US.UTF-8
unset LC_ALL

# ---------- fnm ----------
if command -v fnm >/dev/null 2>&1; then
  eval "$(fnm env --use-on-cd --shell zsh)"
fi

# ---------- 简易别名 ----------
alias d="pnpm run dev"
alias ff="fastfetch"
alias flush='sudo dscacheutil -flushcache'
alias vpscheck='/opt/homebrew/bin/bash <(curl -Ls https://IP.Check.Place)'
alias j="jq ." # 格式化查看 JSON 文件

# python 只在系统 python3 存在时指向它
[[ -x /usr/bin/python3 ]] && alias python=/usr/bin/python3

# ---------- 历史记录 ----------
HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=50000
setopt SHARE_HISTORY          # 多个终端共享历史
setopt HIST_IGNORE_ALL_DUPS   # 重复命令只保留最新一条
setopt HIST_IGNORE_SPACE      # 以空格开头的命令不记录
setopt HIST_VERIFY            # 展开历史时不直接执行
setopt EXTENDED_HISTORY       # 记录时间戳

# ---------- 补全 ----------
# 必须在 zplug load 之前调用，否则插件的补全定义会漏掉
autoload -Uz compinit
# 每天重建一次缓存，其余时间用 -C 跳过安全检查以加速启动
if [[ -n ~/.zcompdump(#qN.mh+24) ]]; then
  compinit
else
  compinit -C
fi

# 补全菜单：Tab 选中，方向键/Esc 取消
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'   # 忽略大小写
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '%F{yellow}-- %d --%f'

# ---------- zplug ----------
# brew 的 opt 软链接不随版本变化，升级 zplug 后不会失效
source /opt/homebrew/opt/zplug/init.zsh

# autosuggestions defer:1 先于 syntax-highlighting(defer:2) 加载
zplug "zsh-users/zsh-autosuggestions", defer:1
zplug "zsh-users/zsh-syntax-highlighting", defer:2
zplug "zsh-users/zsh-history-substring-search", as:plugin

if ! zplug check --verbose; then
  # 只在交互式 shell 里提示，避免非交互场景卡住
  if [[ -o interactive ]]; then
    printf "Install? [y/N]: "
    if read -q; then
      echo; zplug install
    fi
  fi
fi

zplug load

# ---------- eza ----------
if command -v eza >/dev/null 2>&1; then
  export EZA_ICON_SPACING=2

  alias ls='eza --icons=auto --group-directories-first'
  alias l='eza -l --header --icons=auto --group-directories-first'
  alias ll='eza -l --header --icons=auto --git --group-directories-first --time-style=long-iso'
  alias la='eza -la --header --icons=auto --git --group-directories-first --time-style=long-iso'
  alias lt='eza --tree --level=2 --icons=auto'
  alias lta='eza --tree --level=2 --icons=auto -a'
  alias lg='eza -l --header --icons=auto --git --git-ignore --group-directories-first'
  alias lm='eza -l --sort=modified --reverse --icons=auto --group-directories-first'
  alias lS='eza -l --sort=size --reverse --icons=auto --group-directories-first'
  alias ldir='eza -lD --icons=auto --group-directories-first'
  alias lf='eza -lf --icons=auto --group-directories-first'
fi

# ---------- 函数 ----------
# yazi 包装：退出后自动 cd 到 yazi 里最后所在目录
y() {
  local tmp cwd
  tmp="$(mktemp -t yazi-cwd.XXXXXX)" || return 1
  command yazi "$@" --cwd-file="$tmp"
  IFS= read -r -d '' cwd < "$tmp"
  [[ -n "$cwd" && "$cwd" != "$PWD" && -d "$cwd" ]] && builtin cd -- "$cwd"
  rm -f -- "$tmp"
}

# 打开/重载 zshrc
zz() { code ~/.zshrc; }
zs() { source ~/.zshrc; }

# mkdir + cd，支持多级、支持带空格路径
dir() {
  [[ -z "$1" ]] && { echo "usage: dir <name>"; return 1; }
  mkdir -p -- "$1" && cd -- "$1"
}

# 列出 node 进程占用的端口
nodepid() {
  lsof -i -P -n -a -c node 2>/dev/null | awk '/LISTEN/ {
    cmd = "ps -p " $2 " -o args= 2>/dev/null"
    cmd | getline args
    close(cmd)
    printf "\033[36mPID:\033[0m \033[1;33m%-8s\033[0m \033[36m端口:\033[0m \033[1;32m%-20s\033[0m\n%s\n\n", $2, $9, args
  }'
}

# node / npm 版本
nodev() {
  printf "\033[36mnode\033[0m  \033[1;32m%s\033[0m\n" "$(node -v 2>/dev/null || echo '未安装')"
  printf "\033[36mnpm\033[0m   \033[1;33m%s\033[0m\n" "$(npm -v 2>/dev/null || echo '未安装')"
}

# 批量杀进程
k() {
  [[ -z "$1" ]] && { echo "usage: k <pid> [pid...]"; return 1; }

  local yellow=$'\033[33m' green=$'\033[32m' red=$'\033[31m' reset=$'\033[0m'
  local pid
  local -a valid
  for pid in "$@"; do
    if ps -p "$pid" >/dev/null 2>&1; then
      ps -p "$pid" -o pid=,args=
      valid+=("$pid")
    else
      echo "${yellow}${pid} 不存在"
    fi
  done

  (( ${#valid} == 0 )) && return 1

  read -q "?确认 kill -9 以上 ${#valid} 个进程 ? [y/N] " || { echo; return 1; }
  echo

  for pid in "${valid[@]}"; do
    if kill -9 "$pid" 2>/dev/null; then
      echo "${green}已杀 ${pid}${reset}"
    else
      echo "${red}无法杀 ${pid}${reset}"
    fi
  done
}

# 查看指定端口的占用
port() {
  local filter
  if [[ -z "$1" ]]; then
    filter=(lsof -i -P -n)          # 不传参数：所有监听
  else
    filter=(lsof -i "tcp:$1" -P -n) # 传端口：只看这个端口
  fi

  "${filter[@]}" 2>/dev/null | awk '/LISTEN/ {
    cmd = "ps -p " $2 " -o args= 2>/dev/null"
    cmd | getline args
    close(cmd)
    printf "\033[36mPID:\033[0m \033[1;33m%-8s\033[0m \033[36m端口:\033[0m \033[1;32m%-20s\033[0m\n%s\n\n", $2, $9, args
  }'
}

# ---------- thefuck ----------
if command -v thefuck >/dev/null 2>&1; then
  eval "$(thefuck --alias fuck)"
fi

# ---------- starship ----------
if command -v starship >/dev/null 2>&1; then
  eval "$(starship init zsh)"
fi

# ---------- DeepSeek Harness ----------
alias dsh="$HOME/.npx-tools/deepseek-harness/node_modules/.bin/dsh"