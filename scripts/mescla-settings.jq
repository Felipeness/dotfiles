# Entrada: [settings da maquina, settings do repo]. O repo vence; chave que so existe na maquina fica.
# Nos hooks, sai o que este repo instalou (agora ou em versao anterior) e o da maquina continua ao lado.
def aposentados: [
  "cleanup-temp-files.sh", "enforce-design-first.js", "guard-fork-dispatch.js", "guard-skills-dispatch.js",
  "pipeline-gate.js", "post-compact-context.sh", "ralph-stop-hook.js", "skills-obrigatorias.js",
  "task-completed-verify.js", "task-created-validate.js", "teammate-idle-check.js",
  "typecheck-after-edit.js", "validate-pr-body.js"
];
def script: [.command // "", (.args // [])[]] | join(" ") | split("/") | last;

.[0] as $maquina | .[1] as $repo
| (aposentados + [$repo.hooks[][].hooks[] | script]) as $nossos
| ($maquina.hooks // {} | map_values(map(.hooks |= map(select(script as $s | $nossos | index($s) | not)) | select(.hooks != [])))) as $da_maquina
| ($maquina * $repo)
| .hooks = (reduce ($da_maquina, $repo.hooks | to_entries[] | select(.value != [])) as $evento ({}; .[$evento.key] += $evento.value))
