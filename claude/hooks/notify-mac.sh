#!/bin/bash
# Aviso do Claude Code no macOS (Stop e Notification): notificacao via Hammerspoon + som.
# Fica quieto quando o Ghostty esta na frente: ai voce ja esta vendo a resposta.
# Uso: notify-mac.sh "<mensagem>"   (o JSON do hook chega no stdin; usa o cwd para nomear o projeto)

message="$1"
project=$(/usr/bin/python3 -c 'import json,os,sys; print(os.path.basename(json.load(sys.stdin).get("cwd","")))' 2>/dev/null)

lua_string() { /usr/bin/python3 -c 'import json,sys; print(json.dumps(sys.argv[1], ensure_ascii=False))' "$1"; }

/opt/homebrew/bin/hs -c "
if hs.application.frontmostApplication():bundleID() == 'com.mitchellh.ghostty' then return 'skip' end
hs.notify.new(function() focarGhostty($(lua_string "$project")) end, { title = 'Claude Code' .. ($(lua_string "${project:+ · $project}")), informativeText = $(lua_string "$message") }):send()
hs.sound.getByFile(os.getenv('HOME') .. '/.claude/songs/duolingo-correct.mp3'):play()
return 'sent'
"
