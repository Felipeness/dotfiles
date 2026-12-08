-- Atalhos globais do macOS, equivalente ao scripts/hotkeys.ps1 do Windows:
--   Ctrl+Alt+T = terminal (Ghostty)   Ctrl+Alt+N = Neovim no Ghostty
-- Linkado em ~/.hammerspoon pelo install.sh. Precisa de permissao de Acessibilidade.

hs.autoLaunch(true)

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

hs.hotkey.bind({ "ctrl", "alt" }, "T", function() ghostty() end)
hs.hotkey.bind({ "ctrl", "alt" }, "N", function() ghostty({ "-e", "/bin/zsh", "-lc", "nvim" }) end)

hs.alert.show("Hammerspoon: Ctrl+Alt+T terminal, Ctrl+Alt+N Neovim")
