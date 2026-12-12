#!/usr/bin/env bash
# Preferencias do macOS (rodado pelo install.sh). Idempotente.
set -euo pipefail

# Tema escuro
defaults write -g AppleInterfaceStyle Dark
osascript -e 'tell application "System Events" to tell appearance preferences to set dark mode to true' >/dev/null \
  || echo "  ! tema escuro vale no proximo login (System Events sem permissao)"

# Teclado: repeticao rapida; segurar a tecla repete em vez de abrir o menu de acentos
defaults write -g KeyRepeat -int 2
defaults write -g InitialKeyRepeat -int 15
defaults write -g ApplePressAndHoldEnabled -bool false

# Sem aspas/travessoes "inteligentes": comando colado no Slack volta intacto pro terminal
defaults write -g NSAutomaticQuoteSubstitutionEnabled -bool false
defaults write -g NSAutomaticDashSubstitutionEnabled -bool false

# Finder: extensao sempre visivel, barra de caminho e de status
defaults write -g AppleShowAllExtensions -bool true
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder ShowStatusBar -bool true

# Trackpad: tocar para clicar
defaults write com.apple.AppleMultitouchTrackpad Clicking -bool true
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad Clicking -bool true
defaults -currentHost write -g com.apple.mouse.tapBehavior -int 1

# Dock: esconde sozinho, sem secao de apps recentes
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock show-recents -bool false

# Caps Lock -> Esc. hidutil nao sobrevive ao reboot, por isso o LaunchAgent reaplica no login.
caps_to_esc='{"UserKeyMapping":[{"HIDKeyboardModifierMappingSrc":0x700000039,"HIDKeyboardModifierMappingDst":0x700000029}]}'
hidutil property --set "$caps_to_esc" >/dev/null
agent="$HOME/Library/LaunchAgents/local.capslock-to-esc.plist"
mkdir -p "$(dirname "$agent")"
cat > "$agent" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key><string>local.capslock-to-esc</string>
  <key>ProgramArguments</key>
  <array><string>/usr/bin/hidutil</string><string>property</string><string>--set</string><string>$caps_to_esc</string></array>
  <key>RunAtLoad</key><true/>
</dict>
</plist>
PLIST

killall Dock Finder cfprefsd 2>/dev/null || true  # nao estar rodando nao e erro
