# Login shell. O PATH das ferramentas fica no .zshenv (lido por todo zsh);
# aqui so o resto do ambiente do Homebrew (MANPATH, INFOPATH).
[ -x /opt/homebrew/bin/brew ] && eval "$(/opt/homebrew/bin/brew shellenv)"
