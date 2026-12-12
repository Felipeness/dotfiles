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

# Option+setas pulam palavra (o Ghostty manda Alt+seta puro, ver ghostty/config)
bindkey '^[[1;3D' backward-word
bindkey '^[[1;3C' forward-word

# Aliases
alias g=git k=kubectl h=helm d=docker http=xh vim=nvim
alias gs='git status'
alias gl='git log --oneline --graph --decorate -20'
alias dps='docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"'

# rtk-toggle [on|off|status] — mesmo comportamento do PowerShell: troca o hook por `true`
rtk-toggle() {
  local s="$HOME/.claude/settings.json" rtk="$HOME/.local/share/mise/shims/rtk"
  case "${1:-status}" in
    status) grep -q 'rtk hook claude"' "$s" && echo "rtk: ON" || { grep -q '"command": "true"' "$s" && echo "rtk: OFF" || echo "rtk: hook nao encontrado"; } ;;
    on)  sed -i '' "s#\"command\": \"true\"#\"command\": \"$rtk hook claude\"#" "$s" && echo "rtk: ON. Reinicie o Claude Code." ;;
    off) sed -i '' "s#\"command\": \"[^\"]*rtk hook claude\"#\"command\": \"true\"#" "$s" && echo "rtk: OFF. Reinicie o Claude Code." ;;
    *) echo "uso: rtk-toggle [on|off|status]" >&2; return 1 ;;
  esac
}

# gh segue a pasta, como o includeIf do git: ~/pessoal usa a conta pessoal.
# GH_TOKEN por shell, para uma aba nao trocar a conta das outras.
GH_PERSONAL_USER=Felipeness
GH_WORK_USER=felipecoelho-eng
_gh_account_by_dir() {
  command -v gh >/dev/null || return
  local want=$GH_WORK_USER
  [[ $PWD == $HOME/pessoal || $PWD == $HOME/pessoal/* ]] && want=$GH_PERSONAL_USER
  [[ $want == $_GH_ACCOUNT ]] && return
  export GH_TOKEN="$(GH_TOKEN= gh auth token --hostname github.com --user "$want" 2>/dev/null)"
  _GH_ACCOUNT=$want
}
autoload -Uz add-zsh-hook
add-zsh-hook chpwd _gh_account_by_dir
_gh_account_by_dir

# Claude Code segue a pasta, como o gh: ~/pessoal usa a conta pessoal
# (CLAUDE_CONFIG_DIR separado = login, historico e MCPs separados; CLAUDE.md,
# hooks, skills e plugins sao links para ~/.claude). Forcar: claude-pessoal / claude-empresa.
# Sessao interativa sempre abre com --dangerously-skip-permissions (os hooks
# continuam valendo); subcomandos (auth, mcp, plugin...) nao aceitam a flag.
CLAUDE_PERSONAL_DIR="$HOME/.claude-pessoal"
_CLAUDE_SUBCOMMANDS=(accept-program agents attach auth auto-mode doctor gateway import install logs mcp plugin purge respawn rm setup-token stop ultrareview update)

_claude_run() {
  local config_dir="$1"; shift
  local -a flags=()
  (( ${_CLAUDE_SUBCOMMANDS[(Ie)$1]} )) || flags=(--dangerously-skip-permissions)
  if [[ -n $config_dir ]]; then
    CLAUDE_CONFIG_DIR="$config_dir" command claude "${flags[@]}" "$@"
  else
    (unset CLAUDE_CONFIG_DIR; command claude "${flags[@]}" "$@")
  fi
}

claude() {
  if [[ $PWD == $HOME/pessoal || $PWD == $HOME/pessoal/* ]]; then
    _claude_run "$CLAUDE_PERSONAL_DIR" "$@"
  else
    _claude_run "" "$@"
  fi
}
claude-pessoal() { _claude_run "$CLAUDE_PERSONAL_DIR" "$@"; }
claude-empresa() { _claude_run "" "$@"; }

# Sugestao em cinza vinda do historico (→ aceita) e comando colorido; o highlighting vem por ultimo
for plugin in zsh-autosuggestions zsh-syntax-highlighting; do
  f="${HOMEBREW_PREFIX:-/opt/homebrew}/share/$plugin/$plugin.zsh"
  [ -f "$f" ] && source "$f"
done
unset plugin f

[ -f ~/.zshrc.local ] && source ~/.zshrc.local

# sudo without a TTY (Claude Code, brew casks): password via macOS dialog
export SUDO_ASKPASS="$HOME/.local/bin/sudo-askpass"

