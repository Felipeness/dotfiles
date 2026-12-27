# Dotfiles

Configuracoes e scripts para setup rapido de ambiente de desenvolvimento em Windows, macOS e Linux.

**Ultima atualizacao:** Dezembro 2026

## Quick Start

```powershell
# 1. Clone o repositorio
git clone https://github.com/Felipeness/dotfiles.git $HOME\dotfiles

# 2. Execute o instalador (como Admin)
Set-ExecutionPolicy Bypass -Scope Process -Force
& $HOME\dotfiles\install.ps1
```

## Quick Start (macOS)

```bash
git clone git@github.com:Felipeness/dotfiles.git ~/pessoal/dotfiles
git clone git@github.com:Felipeness/claude-statusline.git ~/pessoal/claude-statusline  # opcional, compila a statusline do main
~/pessoal/dotfiles/install.sh            # --skip-brew, --skip-claude, --preset plan|compact|gateway
```

Sem sudo: linguagens e CLIs (node, python, go, .NET, rust, bun, pnpm, gh, kubectl, awscli, terraform, mongosh, rtk...) vem do mise via `macos/mise.toml`.
Com brew (pede senha de admin): so `macos/Brewfile` (tmux, Ghostty, Maple Mono NF, Docker Desktop, MongoDB Compass, VS Code, Cursor, Postman).

O script liga `zsh/.zshrc`, starship, nvim, ghostty e tmux por symlink, aplica a parte portavel do `git/.gitconfig`
sem tocar em `user`/`includeIf`, copia `claude/` para `~/.claude` trocando os caminhos `C:/Users/felip` pelo `$HOME`,
mescla o `settings.json` com o que ja existe, instala statusline, MCPs e plugins. Pode rodar de novo.
Antes de trocar um arquivo em `~/.claude`, os dois instaladores guardam a versao anterior em `~/.claude/backups/dotfiles-<data>`.

## Quick Start (Linux)

```bash
git clone https://github.com/Felipeness/dotfiles.git ~/dotfiles
~/dotfiles/linux/install.sh
```

Para Ubuntu e Debian, e separado dos outros dois: a pasta `linux/` tem o proprio instalador e o proprio `.zshrc`, com Oh My Zsh e Powerlevel10k.
A ultima revisao e de fevereiro de 2026. O que ele instala esta em [linux/README.md](linux/README.md).

## O que e instalado

### Ferramentas CLI (via winget)

| Ferramenta | Descricao | Comando |
|------------|-----------|---------|
| [mise](https://mise.jdx.dev/) | Gerenciador de versoes | `mise` |
| [starship](https://starship.rs/) | Prompt customizado | `starship` |
| [fzf](https://github.com/junegunn/fzf) | Fuzzy finder | `fzf` |
| [zoxide](https://github.com/ajeetdsouza/zoxide) | Smart cd | `z` |
| [xh](https://github.com/ducaale/xh) | HTTP client | `xh` |
| [Helm](https://helm.sh/) | K8s package manager | `helm` |
| [pack](https://buildpacks.io/) | Buildpacks CLI | `pack` |
| [GitHub CLI](https://cli.github.com/) | GitHub na CLI | `gh` |

### Ferramentas via Mise

| Ferramenta | Descricao |
|------------|-----------|
| helmfile | Orquestracao Helm |
| node | Node.js LTS |
| python | Python 3.13 |
| go | Go 1.26 |
| typescript-language-server | Language server de TypeScript e JavaScript |
| pyright | Language server de Python |
| gopls | Language server de Go |

### Ferramentas via Cargo (Rust)

| Ferramenta | Descricao | Comando |
|------------|-----------|---------|
| [tailspin](https://github.com/bensadeh/tailspin) | Visualizador de logs | `tspin` |

### Apps Desktop

| App | Descricao |
|-----|-----------|
| Docker Desktop | Containers |
| Cursor | IDE |
| Postman | API testing |
| VS Code | Editor |

### Fonte

- **Maple Mono NF** - Nerd Font para desenvolvimento (configurada automaticamente no Windows Terminal)

## Estrutura

```
dotfiles/
├── install.ps1              # Script principal de instalacao
├── .mise.toml               # Config global do mise
├── .gitignore
├── powershell/
│   └── Microsoft.PowerShell_profile.ps1
├── bash/
│   └── .bashrc              # Git Bash config (GIT_OPTIONAL_LOCKS, aliases)
├── git/
│   └── .gitconfig           # Git config (fsmonitor, rerere, rebase, aliases)
├── starship/
│   └── starship.toml        # Minimal config (5 modules vs 20+)
├── terminal/
│   └── settings.json        # Windows Terminal (Atlas engine, dark theme)
├── claude/
│   ├── settings.json        # Full hooks, plugins, env
│   ├── settings.local.json.template  # Permissions template
│   ├── mcp-servers.json.template     # MCP server config template
│   ├── CLAUDE.md            # Jeito de trabalhar
│   ├── rules/codigo.md      # Regras de codigo, carregadas ao abrir arquivo de codigo
│   ├── hooks/               # Travas e gates, com teste ao lado
│   │   ├── trava-comandos.js    # + trava/, o leitor de shell e os 1.207 casos
│   │   ├── rede-git.js
│   │   ├── pre-pr-gate.js
│   │   ├── merge-verde.js
│   │   ├── stop-check.js
│   │   ├── piora-do-codigo.js
│   │   ├── vigia-ci.js
│   │   └── ...
│   ├── commands/            # Slash commands
│   ├── workflows/           # /revisar-pr, /investigar-bug, /auditar-modulos
│   ├── agents/              # pesquisa, so de leitura
│   ├── scripts/             # ralph-runner.js, motor dos Ralph Loops
│   ├── skills/              # 51 skills
│   └── songs/
│       └── duolingo-correct.mp3
├── nvim/                    # LazyVim + solarized-osaka transparente (Windows e macOS)
├── windows-terminal/
│   └── settings.fragment.json  # Esquema Solarized Osaka Vivid + opacidade 85%
├── ghostty/                 # Terminal do macOS com o mesmo visual
│   ├── config
│   └── themes/
├── linux/                   # Ubuntu e Debian: instalador, zsh, Ghostty e Cursor
├── tmux/
│   └── .tmux.conf           # Barra embaixo, cores solarized
└── scripts/
    ├── claude-workspace.bat
    └── claude-workspace.sh
```

## Neovim e terminal

Neovim 0.12 + LazyVim, tema `solarized-osaka` (vivid, fundo transparente), oil.nvim, codediff.nvim, copilot.lua e claudecode.nvim. Visual inspirado no setup do craftzdog.

**Windows**

```powershell
winget install Neovim.Neovim
Copy-Item -Recurse $HOME\dotfiles\nvim $env:LOCALAPPDATA\nvim
```

O `install.ps1` já aplica tudo: mescla `windows-terminal/settings.fragment.json` no Windows Terminal (tema `osaka` sem a faixa cinza, Solarized Osaka Vivid, 85% de opacidade, sempre como admin, perfil Neovim), copia o `nvim/` e cria os atalhos globais com `scripts/hotkeys.ps1`:

| Atalho | Abre |
|---|---|
| `Ctrl+Alt+T` | Windows Terminal (admin) |
| `Ctrl+Alt+N` | Neovim no Windows Terminal (admin) |

No macOS os atalhos sao `Ctrl+Cmd+T` (Ghostty) e `Ctrl+Cmd+N` (Neovim no Ghostty), via Hammerspoon (`macos/hammerspoon/init.lua`).

Para o desfoque (`useAcrylic`), ligar Personalização > Cores > Efeitos de transparência.

**macOS**

```bash
brew install neovim ghostty tmux lazygit ripgrep fd
ln -s ~/dotfiles/nvim ~/.config/nvim
ln -s ~/dotfiles/ghostty ~/.config/ghostty
ln -s ~/dotfiles/tmux/.tmux.conf ~/.tmux.conf
brew install --cask font-maple-mono-nf
```

Na primeira abertura do `nvim` o lazy.nvim instala tudo. Depois: `:Copilot auth`.

## Uso do Script

```powershell
# Instalacao completa
.\install.ps1

# Pular instalacao de fontes
.\install.ps1 -SkipFonts

# Pular apps desktop
.\install.ps1 -SkipApps

# Pular ferramentas Rust
.\install.ps1 -SkipRust

# Combinar flags
.\install.ps1 -SkipFonts -SkipApps
```

## Claude Code

O instalador configura automaticamente o Claude Code com settings, hooks, skills, commands, MCPs e plugins.

### Hooks

| Hook | Quando roda | O que faz |
|------|-------------|-----------|
| `trava-comandos.js` (+ `trava/`) | antes de Bash e PowerShell | Barra comando destrutivo, credencial na tela, commit e branch fora do padrao. Le o comando como o shell leria |
| `rede-git.js` | antes de `reset`, `clean`, `checkout`, `restore` e `rm` | Guarda o que nao foi commitado em `refs/resgate/` por 14 dias. Nunca bloqueia |
| `pre-pr-gate.js` | antes de `gh pr create` e `az repos pr create` | PR so abre com titulo e corpo no padrao, `verificar-entrega` sem falha e o check completo do repositorio verde |
| `merge-verde.js` | antes de `gh pr merge` | Merge so com o CI verde |
| `gate-comentario-pr.js` | antes de comentar em PR | Pede a skill de tom antes do primeiro comentario |
| `trava/mencao.js` | antes de escrever por MCP | A mesma regra de mencao dos commits, para card, pagina e mensagem |
| `despacho.js` | antes de abrir subagente | Completa o pedido com as skills que faltam, em vez de negar |
| `skills-gate.js` | antes de editar codigo | Pede a skill da linguagem antes da primeira edicao |
| `pipeline-precheck.js` | antes de executar plano | Plano arriscado so executa depois da auditoria |
| `piora-do-codigo.js` | depois de editar, pelo shell tambem, e antes de encerrar | Compara cada funcao com ela mesma antes da edicao. Ficou complexa demais ou trocou busca por laco: o aviso volta na hora, e o que continuar pior segura o fim do turno, uma vez |
| `lint-after-edit.js` | depois de editar | Biome, oxlint ou ESLint so nos arquivos editados |
| `csharp-after-edit.js` | depois de editar `.cs` | Aponta espera sincrona, `catch` vazio e configuracao que nenhum codigo le. Nunca bloqueia |
| `stop-check.js` | antes de encerrar | Roda o comando `rapido` do repositorio, so se algo mudou |
| `lembretes.js` | depois de ler documento, editar e receber revisao | Repete a regra na hora em que ela decide: quem vence quando documento e codigo discordam, nada de calar teste para passar, achado de revisao so vira edicao depois de falhar. Uma vez por agente. Nunca bloqueia |
| `fechamento.js` | antes de encerrar | Cobra uma vez o link da PR, a tela que ninguem olhou, o docker esquecido e o "passou" de quem editou depois do ultimo teste |
| `vigia-ci.js` | depois do push | Acompanha o CI em segundo plano e avisa se ficar vermelho |
| `mirror-pr-reminder.js` | depois de abrir PR | Lembra da PR espelho em repositorio com `master` e `develop` |
| `estado-apos-compactar.js` | depois do `/compact` | Mede o estado do git de novo e entrega medido |
| `trabalho-sem-push.js` | ao abrir uma conversa | Uma vez por semana, lista o que ficou sem push |

Os testes ficam na mesma pasta (`node --test claude/hooks/*.test.mjs claude/hooks/*.test.cjs claude/hooks/trava/*.test.mjs`).

Dois hooks leem `~/.claude/checks.json`, um arquivo seu, fora do repositorio, com os comandos que provam cada projeto:

```json
{
  "/caminho/do/projeto": {
    "rapido": "pnpm lint && pnpm test --changed",
    "completo": "pnpm lint && pnpm typecheck && pnpm test && pnpm build",
    "prova": "`pnpm test` e `pnpm build`"
  }
}
```

O `rapido` roda antes de encerrar o turno e o `completo` antes da PR. Projeto fora do arquivo nao trava nada.

### Plugins

| Plugin | Status | Descricao |
|--------|--------|-----------|
| `superpowers` (marketplace do autor) | Habilitado | Desenho e plano de produto novo, depuracao e revisao |
| `ponytail` | Habilitado | Solucao mais simples que funciona |
| `frontend-design` | Habilitado | Interfaces com alta qualidade visual |
| `security-guidance` | Habilitado | Aviso de seguranca durante a edicao |
| `typescript-lsp`, `gopls-lsp`, `pyright-lsp` | Habilitado | Diagnostico e navegacao no codigo |
| `claude-code-setup`, `claude-md-management`, `commit-commands`, `feature-dev`, `hookify`, `playground`, `pr-review-toolkit`, `skill-creator` | Desligado | Pouco uso |

### Skills (51)

**Fluxo:**

| Skill | Descricao |
|-------|-----------|
| `guidelines` | Do pedido a PR aberta, sem spec antes do codigo. So para quando o estrago continuaria depois de reverter |
| `guidelines-jira` | O mesmo, a partir de um card |
| `pre-implementation-audit` | Leitor novo confere o plano contra o codigo real, depois do ok |
| `constitution`, `phase-gate` | Fluxo com spec, opcional |

**Linguagem:**

| Skill | Linhas | Descricao |
|-------|--------|-----------|
| `typescript` | -- | TS/JS standards, type-safety, patterns |
| `react` | -- | React/Next.js, Server Components, hooks |
| `nestjs` | -- | So para servico que ja usa NestJS |
| `fastify` | -- | Servico Node novo, estilo funcional |
| `go` | -- | Go idiomatico, concorrencia, error handling |
| `csharp` | -- | C# 14 e .NET 10, analisador como erro de build |
| `python` | -- | Python 3.13/3.14, FastAPI, ruff, pyright |
| `rust` | -- | Rust para quem vem de Node/TS |

**Qualidade:**

| Skill | Descricao |
|-------|-----------|
| `code-quality` | CUPID/SOLID/DRY/KISS/YAGNI |
| `functional-programming` | Pure functions, ROP, CQS, imutabilidade |
| `ultrathink-review` | Audit profundo com analise defensiva |
| `refactoring` | Metodologia segura de refatoracao |
| `verificar-entrega` | Gate antes da PR, com um modulo por linguagem (`-node`, `-dotnet`, `-go`, `-python`, `-rust`) |
| `pr-jira-review` | Review de PR cruzando com o card |
| `codebase-analysis` | Analise de um repositorio por varios angulos |

**Arquitetura:**

| Skill | Descricao |
|-------|-----------|
| `architecture-patterns` | Holonomic, CQRS, Saga, Circuit Breaker |
| `holonomic-systems` | SCS, Janus Effect, holarchy |
| `api-design` | REST type-safe, webhooks, idempotencia |
| `planning` | Decisoes de arquitetura e tecnologia |
| `codebase-design`, `domain-modeling` | Modulo fundo e linguagem do dominio |
| `improve-codebase-architecture`, `grilling` | Achar onde aprofundar e questionar o desenho |
| `excalidraw-arquitetura` | Diagrama de arquitetura |

**Operacoes:**

| Skill | Descricao |
|-------|-----------|
| `observability` | Logging, tracing, metricas, alertas |
| `debugging` | Investigacao estruturada com MCP tools |

**Ralph Loops (autonomos):**

| Skill | Descricao |
|-------|-----------|
| `ralph-implement` | Card Jira -> implementacao com TDD |
| `ralph-review` | Review e fix automatico de PRs |
| `ralph-security` | Superficie de ataque -> checklist -> conserto com teste |
| `ralph-refactor` | Refatoracao incremental com testes |
| `ralph-test` | TDD loop: testes primeiro |
| `ralph-debug` | Bug report -> fix -> regression test |
| `ralph-perf` | Benchmark -> otimizacao -> re-benchmark |
| `ralph-migrate` | Migracoes incrementais com rollback |
| `ralph-docs` | Documentacao com analise de gaps |
| `ralph-cancel` | Parada segura de loops |

**Comunicacao:**

| Skill | Descricao |
|-------|-----------|
| `code-review-comments` | Tom humano para reviews |
| `mirror-pr` | PR espelho master->develop |

**Design:**

| Skill | Descricao |
|-------|-----------|
| `figma-to-code` | Pipeline pixel-perfect Figma |
| `figma-code-connect` | Mapeamento Figma <-> componentes |
| `ux-persona-design` | Persona, jornada e criterio antes da tela |

### Commands

| Comando | Descricao |
|---------|-----------|
| `/new-feat [desc]` | Cria branch + desenvolve feature |
| `/create-feature [desc]` | Branch + implementacao + QA |
| `/review` | Revisa codigo (type safety, OWASP, a11y) |
| `/review-staged` | Review de changes staged |
| `/ultrathink-review` | Review profundo |
| `/open-pr [titulo]` | Cria PR com summary e test plan |
| `/investigate` | Descoberta sistematica antes de planejar |
| `/investigate-batch` | Investigacao batched |
| `/trim` | Reduz PR description em 70% |
| `/readme` | Gera README com Mermaid, badges, tabelas |
| `/fp-audit` | Audit de violacoes de programacao funcional |
| `/budget`, `/treino` | Uso pessoal: consumo e treino |

### MCPs (7)

| MCP | Descricao |
|-----|-----------|
| Context7 | Docs atualizadas de libs (React, Next.js, Prisma, etc.) |
| DeepWiki | Wiki profunda de repositorios open-source |
| Playwright | Automacao de browser, testes E2E, medicao visual |
| Atlassian | Integracao Jira/Confluence (issues, boards, sprints) |
| Gmail | Leitura e rascunhos de email |
| Google Calendar | Agenda e eventos |
| Chrome | Automacao de browser via chrome-in-chrome |

### Variaveis de Ambiente

| Variavel | Valor | Descricao |
|----------|-------|-----------|
| `CLAUDE_CODE_NO_FLICKER` | `1` | Desabilita flicker no output |
| `CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS` | `1` | Habilita Agent Teams |
| `CLAUDE_CODE_SUBAGENT_MODEL` | `sonnet` | Modelo do subagente que nao escolhe um |
| `MAX_MCP_OUTPUT_TOKENS` | `100000` | Limite de tokens para output de MCPs |

## Git (.gitconfig)

Configuracao otimizada para performance e workflow.

### Performance

| Config | Descricao |
|--------|-----------|
| `core.fsmonitor = true` | Monitora filesystem para git status 2-5x mais rapido |
| `feature.manyFiles = true` | Otimizacoes para repos grandes |

### Workflow

| Config | Descricao |
|--------|-----------|
| `rerere.enabled = true` | Auto-resolve conflitos repetidos (REuse REcorded REsolution) |
| `pull.rebase = true` | Rebase ao inves de merge commit no pull |
| `push.autoSetupRemote = true` | Push automatico configura tracking |
| `merge.conflictstyle = zdiff3` | Mostra base comum em conflitos (3-way diff) |
| `diff.algorithm = histogram` | Algoritmo de diff mais preciso |

### Aliases

| Alias | Comando | Descricao |
|-------|---------|-----------|
| `git sw` | `switch` | Trocar branch |
| `git swc` | `switch -c` | Criar e trocar branch |
| `git lg` | `log --oneline --graph` | Log compacto com grafo |
| `git gone` | Limpa branches locais deletadas no remote | Cleanup |
| `git uncommit` | `reset --soft HEAD~1` | Desfaz ultimo commit mantendo changes |
| `git fixup` | `commit --fixup` | Commit fixup para rebase --autosquash |

## Bash (.bashrc)

Configuracao para Git Bash no Windows.

### Variaveis

| Variavel | Valor | Descricao |
|----------|-------|-----------|
| `GIT_OPTIONAL_LOCKS` | `0` | Evita locks opcionais (melhor para IDEs e editores) |

### Aliases Holonomic

Aliases para fluxo de trabalho com projetos Holonomic/Empresa.

## Windows Terminal

Configuracao otimizada para desenvolvimento.

| Config | Valor | Descricao |
|--------|-------|-----------|
| `useAtlasEngine` | `true` | Engine de renderizacao GPU-accelerated |
| `theme` | `dark` | Tema escuro (era legacyDark) |
| `padding` | `"8"` | Padding interno do terminal |
| `bellStyle` | `"taskbar"` | Notificacao de bell na taskbar |

## Starship

Config minimalista -- apenas 5 modulos habilitados (era 20+).

| Modulo | Descricao |
|--------|-----------|
| `directory` | Diretorio atual (truncado) |
| `git_branch` + `git_status` | Branch e status do git |
| `nodejs` | Versao do Node.js |
| `golang` | Versao do Go |
| `python` | Versao do Python |
| `cmd_duration` | Duracao do ultimo comando |

Todos os outros runtimes (Ruby, PHP, Java, Lua, Elixir, etc.) foram desabilitados para reduzir latencia do prompt.

## Tmux (WSL)

Configuracao otimizada para uso com Claude Code.

### Atalhos

| Atalho | Acao |
|--------|------|
| `Ctrl+a` | Prefixo (em vez de Ctrl+b) |
| `Ctrl+a \|` | Split vertical |
| `Ctrl+a -` | Split horizontal |
| `Alt+Setas` | Navegar entre paineis |
| `Ctrl+a z` | Zoom no painel atual |
| `Ctrl+a d` | Desconectar (sessao continua) |
| `Ctrl+a r` | Recarregar config |

### Scripts de Workspace

```bash
# Windows Terminal - abre 4 paineis
claude-workspace.bat

# WSL/Tmux - abre 4 paineis
~/claude-workspace.sh

# Com projetos especificos
~/claude-workspace.sh ~/proj1 ~/proj2 ~/proj3 ~/proj4

# Reconectar sessao tmux
tmux attach -t claude
```

## Aliases Configurados

| Alias | Comando |
|-------|---------|
| `g` | git |
| `k` | kubectl |
| `h` | helm |
| `d` | docker |
| `http` | xh |

## Funcoes Uteis

| Funcao | Descricao |
|--------|-----------|
| `gs` | git status |
| `gl` | git log (ultimos 20) |
| `dps` | docker ps formatado |
| `aliases` | Lista todos os aliases |

## Apos a Instalacao

1. **Reinicie o terminal**

2. **Verifique as instalacoes:**
   ```powershell
   mise doctor
   starship --version
   claude --version
   git config --list --global
   ```

3. **Teste o workspace:**
   ```powershell
   # Windows
   .\scripts\claude-workspace.bat

   # WSL
   ~/claude-workspace.sh
   ```

## Atualizando

```powershell
# Atualizar todas as ferramentas winget
winget upgrade --all

# Atualizar ferramentas mise
mise upgrade

# Atualizar pacotes cargo
cargo install-update -a

# Re-aplicar dotfiles
& $HOME\dotfiles\install.ps1
```

## Links Uteis

- [mise Documentation](https://mise.jdx.dev/)
- [Starship Presets](https://starship.rs/presets/)
- [Maple Font](https://github.com/subframe7536/Maple-font)
- [Claude Code Guide](https://docs.anthropic.com/en/docs/claude-code)
- [Tmux Cheat Sheet](https://tmuxcheatsheet.com/)
