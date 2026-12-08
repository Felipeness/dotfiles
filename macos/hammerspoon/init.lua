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
