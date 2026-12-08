# Lido por todo zsh (login, interativo, nao interativo, hooks e Bash do Claude Code).
# Por isso o PATH das ferramentas mora aqui e nao no .zprofile/.zshrc.
typeset -U path
path=(
  "$HOME/.local/bin"
  "$HOME/.local/share/mise/shims"
  "$HOME/.docker/bin"
  /opt/homebrew/bin
  /opt/homebrew/sbin
  $path
)
export PATH

# Docker Desktop em modo "User" (Mac gerenciado, sem sudo) nao cria
# /var/run/docker.sock: aponta CLI, SDKs e Testcontainers para o socket do usuario.
if [ ! -e /var/run/docker.sock ]; then
  export DOCKER_HOST="unix://$HOME/.docker/run/docker.sock"
  export TESTCONTAINERS_DOCKER_SOCKET_OVERRIDE=/var/run/docker.sock
fi
