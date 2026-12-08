# zsh (macOS) — port do powershell/Microsoft.PowerShell_profile.ps1
export PATH="$HOME/.local/bin:$PATH"
[ -x /opt/homebrew/bin/brew ] && eval "$(/opt/homebrew/bin/brew shellenv)"

# Git: evita lock em operacoes paralelas do Claude Code
export GIT_OPTIONAL_LOCKS=0
export EDITOR=nvim

# Historico
HISTFILE=~/.zsh_history HISTSIZE=50000 SAVEHIST=50000
setopt SHARE_HISTORY HIST_IGNORE_DUPS HIST_IGNORE_SPACE

autoload -Uz compinit && compinit -C

command -v mise >/dev/null && eval "$(mise activate zsh)"
command -v starship >/dev/null && eval "$(starship init zsh)"
command -v zoxide >/dev/null && eval "$(zoxide init zsh)"
command -v fzf >/dev/null && source <(fzf --zsh)

# Aliases
alias g=git k=kubectl h=helm d=docker http=xh vim=nvim
alias gs='git status'
alias gl='git log --oneline --graph --decorate -20'
alias dps='docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"'

# rtk-toggle [on|off|status] — mesmo comportamento do PowerShell: troca o hook por `true`
rtk-toggle() {
  local s="$HOME/.claude/settings.json"
  case "${1:-status}" in
    status) grep -q '"rtk hook claude"' "$s" && echo "rtk: ON" || { grep -q '"command": "true"' "$s" && echo "rtk: OFF" || echo "rtk: hook nao encontrado"; } ;;
    on)  sed -i '' 's/"command": "true"/"command": "rtk hook claude"/' "$s" && echo "rtk: ON. Reinicie o Claude Code." ;;
    off) sed -i '' 's/"command": "rtk hook claude"/"command": "true"/' "$s" && echo "rtk: OFF. Reinicie o Claude Code." ;;
    *) echo "uso: rtk-toggle [on|off|status]" >&2; return 1 ;;
  esac
}

[ -f ~/.zshrc.local ] && source ~/.zshrc.local
