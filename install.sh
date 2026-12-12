#!/usr/bin/env bash
# Setup do macOS (equivalente ao install.ps1 do Windows).
# Uso: ~/pessoal/dotfiles/install.sh [--skip-brew] [--skip-claude] [--preset plan]
# Idempotente: pode rodar de novo sempre que o repo mudar.
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKIP_BREW=0
SKIP_CLAUDE=0
STATUSLINE_PRESET="plan"
STATUSLINE_REPO="${STATUSLINE_REPO:-$(dirname "$DOTFILES")/claude-statusline}"

while [ $# -gt 0 ]; do
  case "$1" in
    --skip-brew) SKIP_BREW=1; shift ;;
    --skip-claude) SKIP_CLAUDE=1; shift ;;
    --preset) STATUSLINE_PRESET="$2"; shift 2 ;;
    *) echo "opcao desconhecida: $1" >&2; exit 1 ;;
  esac
done

step() { printf '\n\033[1;36m==> %s\033[0m\n' "$1"; }
ok() { printf '  \033[32m✓\033[0m %s\n' "$1"; }
warn() { printf '  \033[33m!\033[0m %s\n' "$1"; }

# Liga $2 -> $1 guardando backup do que existia (so se nao for o mesmo link).
link() {
  local src="$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then ok "$dst"; return; fi
  if [ -e "$dst" ] || [ -L "$dst" ]; then mv "$dst" "$dst.bak.$(date +%Y%m%d%H%M%S)"; fi
  ln -s "$src" "$dst"
  ok "$dst -> $src"
}

export PATH="$HOME/.local/bin:$PATH"

# 1. Homebrew (so casks e o que nao tem binario pronto: tmux, ghostty, fonte)
if [ "$SKIP_BREW" = 0 ]; then
  step "Homebrew"
  if [ -x /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
    # cask que pede sudo (docker-desktop) falha fora de um terminal interativo;
    # nao derruba o resto do setup por isso
    if brew bundle --file="$DOTFILES/macos/Brewfile"; then
      ok "Brewfile aplicado"
    else
      warn "algum item do Brewfile falhou; rode de novo num terminal: brew bundle --file=$DOTFILES/macos/Brewfile"
    fi
  else
    warn "brew nao instalado (precisa de senha de admin). Rode e depois repita este script:"
    warn '/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"'
  fi
fi

# Docker Desktop pela imagem oficial: o cask chama sudo para criar /usr/local/bin,
# e em Mac gerenciado (sudo restrito) isso falha. Copiar o app nao pede sudo, e o
# Docker instala o CLI em ~/.docker/bin quando configurado como "User".
if [ "$SKIP_BREW" = 0 ] && [ ! -d /Applications/Docker.app ]; then
  step "Docker Desktop"
  tmp_dmg="$(mktemp -d)/Docker.dmg"
  curl -fsSL -o "$tmp_dmg" "https://desktop.docker.com/mac/main/$(uname -m | sed 's/x86_64/amd64/')/Docker.dmg"
  vol="$(hdiutil attach -nobrowse -readonly "$tmp_dmg" | awk -F'\t' '/\/Volumes\//{print $NF}')"
  ditto "$vol/Docker.app" /Applications/Docker.app
  hdiutil detach -quiet "$vol"
  rm "$tmp_dmg"
  ok "Docker Desktop em /Applications (abra uma vez para concluir)"
fi

# 2. mise + CLIs (sem sudo)
step "mise e ferramentas CLI"
command -v mise >/dev/null || curl -fsSL https://mise.run | sh
link "$DOTFILES/macos/mise.toml" "$HOME/.config/mise/config.toml"
# o hook do rtk reescreve comandos para `rtk ...`; ~/.local/bin esta no PATH de
# qualquer sessao do Claude (e onde o claude mora), o shim do mise nem sempre
# node/npm/npx tambem: hooks de plugin (ponytail) chamam `node` puro
for bin in rtk node npm npx; do
  ln -sf "$HOME/.local/share/mise/shims/$bin" "$HOME/.local/bin/$bin"
done
mise install -y
eval "$(mise env -s bash)"
ok "node $(node -v), python $(python --version | cut -d' ' -f2), rtk $(rtk --version | cut -d' ' -f2)"

# 3. Shell, prompt, editor, terminal
step "zsh, starship, nvim, ghostty, tmux"
link "$DOTFILES/zsh/.zshrc" "$HOME/.zshrc"
link "$DOTFILES/zsh/.zprofile" "$HOME/.zprofile"
link "$DOTFILES/zsh/.zshenv" "$HOME/.zshenv"
link "$DOTFILES/starship/starship.toml" "$HOME/.config/starship.toml"
link "$DOTFILES/nvim" "$HOME/.config/nvim"
link "$DOTFILES/ghostty" "$HOME/.config/ghostty"
link "$DOTFILES/tmux/.tmux.conf" "$HOME/.tmux.conf"
link "$DOTFILES/macos/hammerspoon" "$HOME/.hammerspoon"
link "$DOTFILES/scripts/claude-workspace.sh" "$HOME/.local/bin/claude-workspace"

# 3b. Preferencias do macOS (tema escuro, teclado, Finder, trackpad, Dock)
step "macOS defaults"
"$DOTFILES/macos/defaults.sh"
ok "preferencias aplicadas (teclado e trackpad podem pedir logout)"

# 4. Git: aplica so a parte portavel do git/.gitconfig, sem pisar em user/includeIf.
#    (autocrlf, longpaths e fscache sao coisa de Windows e ficam de fora)
step "git config global"
while read -r key value; do
  git config --global "$key" "$value"
done <<'EOF'
init.defaultBranch main
core.editor nvim
core.fsmonitor true
core.untrackedcache true
merge.conflictstyle zdiff3
fetch.prune true
fetch.prunetags true
pull.rebase true
push.autoSetupRemote true
rebase.autosquash true
rebase.autostash true
rerere.enabled true
diff.algorithm histogram
diff.colorMoved default
branch.sort -committerdate
log.date iso-local
feature.manyFiles true
pack.threads 0
alias.sw switch
alias.swc switch -c
alias.lg log --oneline --graph --decorate -20
alias.uncommit reset --soft HEAD~1
alias.fixup commit --fixup
EOF
# Azure DevOps via token do `az login`, sem PAT salvo.
# Login: az login --tenant <id do tenant>
#   (o tenant do Azure DevOps pode nao ser o do e-mail; device code e bloqueado)
link "$DOTFILES/scripts/git-credential-azure-cli" "$HOME/.local/bin/git-credential-azure-cli"
git config --global credential.https://dev.azure.com.helper azure-cli
[ -z "${AZURE_DEVOPS_ORG:-}" ] || git config --global "credential.https://$AZURE_DEVOPS_ORG.visualstudio.com.helper" azure-cli
git config --global alias.gone "!git branch -vv | grep ': gone]' | awk '{print \$1}'"
ok "git config aplicado"

# 4b. VS Code: a fonte de verdade e o Settings Sync (conta do VS Code); vscode/
#     e o backup versionado. Instala extensoes que faltam e so copia o settings
#     se o local estiver vazio, para nao brigar com o Sync.
if command -v code >/dev/null; then
  step "VS Code"
  installed="$(code --list-extensions)"
  while read -r ext; do
    [ -n "$ext" ] && ! grep -qx "$ext" <<<"$installed" && code --install-extension "$ext" >/dev/null 2>&1 && ok "extensao $ext"
  done < "$DOTFILES/vscode/extensions.txt"
  vs_settings="$HOME/Library/Application Support/Code/User/settings.json"
  if [ ! -s "$vs_settings" ] || [ "$(tr -d '[:space:]' < "$vs_settings")" = "{}" ]; then
    mkdir -p "$(dirname "$vs_settings")" && cp "$DOTFILES/vscode/settings.json" "$vs_settings"
    ok "settings.json do VS Code copiado"
  fi
  ok "VS Code ok (atualize o backup com: code --list-extensions > vscode/extensions.txt)"
fi

# 5. Claude Code
if [ "$SKIP_CLAUDE" = 0 ]; then
  step "Claude Code"
  CLAUDE_DIR="$HOME/.claude"
  SRC="$DOTFILES/claude"
  mkdir -p "$CLAUDE_DIR"

  # O repo guarda os caminhos do Windows; aqui eles viram os do mac.
  # node e rtk pelo shim do mise: o Claude Code pode subir sem o mise no PATH
  # (aberto pelo Dock ou antes do mise existir) e os hooks quebrariam.
  shims="$HOME/.local/share/mise/shims"
  to_mac() {
    sed -e "s#C:/Users/felip/bin/claude-statusline.exe#$HOME/.local/bin/claude-statusline#g" \
        -e "s#C:/Users/felip#$HOME#g" \
        -e "s#\"node $HOME#\"$shims/node $HOME#g" \
        -e "s#\"rtk hook claude\"#\"$shims/rtk hook claude\"#g"
  }

  for f in CLAUDE.md CLAUDE-expanded.md RTK.md; do cp "$SRC/$f" "$CLAUDE_DIR/$f"; done
  for d in hooks commands skills songs scripts; do
    [ -d "$SRC/$d" ] || continue
    mkdir -p "$CLAUDE_DIR/$d"
    cp -R "$SRC/$d/." "$CLAUDE_DIR/$d/"
  done
  to_mac < "$SRC/commands/budget.md" > "$CLAUDE_DIR/commands/budget.md"
  chmod +x "$CLAUDE_DIR"/hooks/*.sh
  ok "CLAUDE.md, hooks, commands, skills"

  # settings.json: merge profundo, o repo vence; chaves que so existem na maquina
  # (politicas da empresa, modelSettings locais) sao preservadas.
  current="$CLAUDE_DIR/settings.json"
  [ -f "$current" ] || echo '{}' > "$current"
  cp "$current" "$current.bak.$(date +%Y%m%d%H%M%S)"
  to_mac < "$SRC/settings.json" | jq -s '.[0] * .[1]' "$current" - > "$current.tmp"
  mv "$current.tmp" "$current"
  ok "settings.json mesclado (backup ao lado)"

  # Aviso do Claude no mac (hooks/notify-mac.sh): so existe aqui, porque o merge acima
  # troca a lista inteira de cada hook pela do repo (que e a do Windows).
  notify="$CLAUDE_DIR/hooks/notify-mac.sh"
  jq --arg stop "$notify 'Terminou, sua vez.' >/dev/null 2>&1 || true" \
     --arg notif "$notify 'Precisa de você: permissão ou resposta.' >/dev/null 2>&1 || true" '
    def add($event; $cmd): .hooks[$event] = ((.hooks[$event] // [])
      | if any(.[]; .hooks[]?.command == $cmd) then . else . + [{"matcher": "", "hooks": [{"type": "command", "command": $cmd, "timeout": 10}]}] end);
    add("Stop"; $stop) | add("Notification"; $notif)' "$current" > "$current.tmp" && mv "$current.tmp" "$current"
  ok "aviso do Claude no mac (notificacao + som via Hammerspoon)"

  # Statusline: compila do main (a release pode estar atras do preset desejado)
  if [ -d "$STATUSLINE_REPO/.git" ]; then
    (
      cd "$STATUSLINE_REPO"
      mise trust -q . && mise install -y >/dev/null
      (cd web && mise exec bun@latest -- bun install --frozen-lockfile >/dev/null && mise exec bun@latest -- bun run build >/dev/null)
      mise exec -- go build -o "$HOME/.local/bin/claude-statusline" .
    )
    ok "claude-statusline compilado de $STATUSLINE_REPO"
  else
    curl -fsSL https://raw.githubusercontent.com/Felipeness/claude-statusline/main/install.sh | sh -s -- --preset "$STATUSLINE_PRESET"
  fi
  claude-statusline install --preset "$STATUSLINE_PRESET" --force >/dev/null
  ok "statusline preset $STATUSLINE_PRESET"

  # Conta pessoal do Claude Code (claude em ~/pessoal, ou claude-pessoal):
  # mesma config via links, login/historico/MCPs proprios
  personal="$HOME/.claude-pessoal"
  mkdir -p "$personal"
  for item in CLAUDE.md CLAUDE-expanded.md RTK.md settings.json hooks commands skills agents scripts songs plugins; do
    [ -e "$CLAUDE_DIR/$item" ] && ln -sfn "$CLAUDE_DIR/$item" "$personal/$item"
  done
  ok "conta pessoal em $personal (login: claude-pessoal, depois /login)"

  # MCPs de usuario
  if command -v claude >/dev/null; then
    existing="$(claude mcp list 2>/dev/null || true)"
    add_mcp() { grep -q "^$1:" <<<"$existing" && ok "MCP $1 ja existe" || { claude mcp add -s user "$@" >/dev/null && ok "MCP $1"; }; }
    # caminho absoluto: o Claude Code pode subir sem o mise no PATH
    npx="$HOME/.local/share/mise/shims/npx"
    add_mcp context7 -- "$npx" -y @upstash/context7-mcp@latest
    add_mcp deepwiki -- "$npx" -y mcp-deepwiki@latest
    add_mcp playwright -- "$npx" -y @playwright/mcp@latest
    # os mesmos na conta pessoal (ficam no .claude.json de cada config dir)
    existing="$(CLAUDE_CONFIG_DIR="$personal" claude mcp list 2>/dev/null || true)"
    for spec in "context7 @upstash/context7-mcp@latest" "deepwiki mcp-deepwiki@latest" "playwright @playwright/mcp@latest"; do
      set -- $spec
      grep -q "^$1:" <<<"$existing" || CLAUDE_CONFIG_DIR="$personal" claude mcp add -s user "$1" -- "$npx" -y "$2" >/dev/null
    done
    ok "MCPs na conta pessoal"

    # Plugins do enabledPlugins (marketplaces extras vem do extraKnownMarketplaces)
    jq -r '.extraKnownMarketplaces // {} | .[].source.repo' "$current" | while read -r repo; do
      claude plugin marketplace add "$repo" >/dev/null 2>&1 || true
    done
    jq -r '.enabledPlugins | to_entries[] | select(.value) | .key' "$current" | while read -r plugin; do
      claude plugin install "$plugin" >/dev/null 2>&1 && ok "plugin $plugin" || warn "plugin $plugin: rode /plugin no Claude Code"
    done
  else
    warn "claude CLI nao encontrado: curl -fsSL https://claude.ai/install.sh | bash"
  fi
fi

step "Pronto"
cat <<'EOF'
  Proximos passos:
  1. Abra um terminal novo (ou: exec zsh)
  2. gh auth login           (conta pessoal e/ou da empresa)
  3. nvim                    (lazy.nvim instala plugins; depois :Copilot auth)
  4. Reinicie o Claude Code  (statusline e hooks carregam no boot)
EOF
