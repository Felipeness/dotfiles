-- Atalhos globais do macOS, equivalente ao scripts/hotkeys.ps1 do Windows:
--   Ctrl+Cmd+T = terminal (Ghostty)   Ctrl+Cmd+N = Neovim no Ghostty
-- (no Windows sao Ctrl+Alt+T/N; no Mac a combinacao natural e Ctrl+Cmd)
-- Linkado em ~/.hammerspoon pelo install.sh. hs.hotkey nao precisa de Acessibilidade
-- (so mover janela ou interceptar tecla precisaria).

hs.autoLaunch(true)
hs.dockIcon(false)        -- roda em segundo plano; o icone da barra de menu basta
hs.consoleOnTop(false)
hs.uploadCrashData(false) -- maquina da empresa: nada de dado saindo
require("hs.ipc") -- permite `hs -c "hs.reload()"` pelo terminal

-- -n abre janela nova mesmo com o Ghostty aberto; shell de login para o nvim
-- herdar o PATH do .zshenv (mise, homebrew), como no terminal normal
local function ghostty(extraArgs)
  local args = { "-na", "Ghostty" }
  if extraArgs then
    table.insert(args, "--args")
    for _, a in ipairs(extraArgs) do table.insert(args, a) end
  end
  hs.task.new("/usr/bin/open", nil, args):start()
end

hs.hotkey.bind({ "ctrl", "cmd" }, "T", function() ghostty() end)
hs.hotkey.bind({ "ctrl", "cmd" }, "N", function() ghostty({ "-e", "/bin/zsh", "-lc", "nvim" }) end)

hs.alert.show("Hammerspoon: Ctrl+Cmd+T terminal, Ctrl+Cmd+N Neovim")

-- Lembrete de treino (guia-neovim/treino-mac.md) as 11h e as 21h; clicar abre o treino.
local treinoUrl = "https://github.com/Felipeness/guia-neovim/blob/main/treino-mac.md"

local function lembrarTreino()
  hs.notify.new(function() hs.urlevent.openURL(treinoUrl) end, {
    title = "Hora do treino",
    informativeText = "15 min de Mac + Neovim. Clique para abrir o treino do dia.",
    withdrawAfter = 0,
  }):send()
end

-- Global de proposito: timer sem referencia viva e coletado pelo GC do Lua e para de disparar.
treinoTimers = {
  hs.timer.doAt("11:00", "1d", lembrarTreino),
  hs.timer.doAt("21:00", "1d", lembrarTreino),
}

-- Clique no aviso do Claude (claude/hooks/notify-mac.sh): traz o Ghostty para a frente,
-- de preferencia a janela cujo titulo cita o projeto. Global: o hook chama via `hs -c`.
-- Limite: o Claude poe o nome da conversa no titulo, nao o da pasta; com varias janelas,
-- o clique pode cair numa que nao e a da conversa que avisou.
function focarGhostty(projeto)
  local app = hs.application.get("com.mitchellh.ghostty")
  if not app then return hs.application.launchOrFocusByBundleID("com.mitchellh.ghostty") end
  for _, w in ipairs(app:allWindows()) do
    if projeto ~= "" and w:title():find(projeto, 1, true) then return w:focus() end
  end
  app:activate(true)
end
