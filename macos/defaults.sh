#!/usr/bin/env bash
# Preferencias do macOS (rodado pelo install.sh). Idempotente.
set -euo pipefail

# Tema escuro
defaults write -g AppleInterfaceStyle Dark
osascript -e 'tell application "System Events" to tell appearance preferences to set dark mode to true' >/dev/null \
  || echo "  ! tema escuro vale no proximo login (System Events sem permissao)"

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
# Clique direito no canto inferior direito, em vez de dois dedos
for domain in com.apple.AppleMultitouchTrackpad com.apple.driver.AppleBluetoothMultitouch.trackpad; do
  defaults write "$domain" TrackpadCornerSecondaryClick -int 2
  defaults write "$domain" TrackpadRightClick -bool false
done
defaults -currentHost write -g com.apple.trackpad.trackpadCornerClickBehavior -int 1
defaults -currentHost write -g com.apple.trackpad.enableSecondaryClick -bool false

killall Finder cfprefsd 2>/dev/null || true  # nao estar rodando nao e erro
