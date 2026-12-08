# The following lines were added by Docker Desktop to add commands to your PATH.
export PATH="$PATH:/Users/felipe.coelho/.docker/bin"
# End of Docker Desktop section.

# Login shell: shims do mise no PATH para processos nao interativos
# (hooks do Claude Code, MCPs via npx, apps abertos pelo Dock).
# No shell interativo o `mise activate` do .zshrc assume.
export PATH="$HOME/.local/bin:$HOME/.local/share/mise/shims:$HOME/.docker/bin:$PATH"
[ -x /opt/homebrew/bin/brew ] && eval "$(/opt/homebrew/bin/brew shellenv)"

# Docker Desktop em modo "User" (Mac gerenciado, sem sudo) nao cria
# /var/run/docker.sock: aponta CLI, SDKs e Testcontainers para o socket do usuario.
if [ ! -e /var/run/docker.sock ]; then
  export DOCKER_HOST="unix://$HOME/.docker/run/docker.sock"
  export TESTCONTAINERS_DOCKER_SOCKET_OVERRIDE=/var/run/docker.sock
fi
