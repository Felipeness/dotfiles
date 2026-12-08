# Login shell: shims do mise no PATH para processos nao interativos
# (hooks do Claude Code, MCPs via npx, apps abertos pelo Dock).
# No shell interativo o `mise activate` do .zshrc assume.
export PATH="$HOME/.local/bin:$HOME/.local/share/mise/shims:$HOME/.docker/bin:$PATH"
[ -x /opt/homebrew/bin/brew ] && eval "$(/opt/homebrew/bin/brew shellenv)"
