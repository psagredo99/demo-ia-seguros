#!/bin/bash
# PreToolUse: bloquea despliegues REALES a UAT/PRE/PRO. Las validaciones (--dry-run) siempre pasan.
# Solo cuenta un deploy en posición de comando: leer logs, consultar o citar el texto no se bloquea.
# ponytail: coincidencia de texto, no un parser de shell; basta para la política y para la demo.
raw=$(cat)
in=$(printf '%s' "$raw" | tr -d '\134"')

DEPLOY='(project[[:space:]]+deploy|project[[:space:]]+delete[[:space:]]+source)'
WRAP='(bash|sh|env|xargs|nohup|time|timeout|winpty)'

# 1. ¿es un despliegue?
mcp=0
printf '%s' "$raw" | grep -qE '"tool_name"[[:space:]]*:[[:space:]]*"mcp__salesforce__deploy_metadata"' && mcp=1
if [ "$mcp" = 0 ]; then
  cmd=$(printf '%s' "$raw" | sed -n 's/.*"command":[[:space:]]*"//p' | sed 's/\(.*\)"[[:space:]]*}*[[:space:]]*$/\1/' | tr -d '\134')
  [ -z "$cmd" ] && cmd=$in
  segs=$(printf '%s\n' "$cmd" | sed 's/[;|&()`]/\n/g')
  echo "$segs" | grep -qE "^[[:space:]]*['\"]?(sf|sfdx)[[:space:]]+$DEPLOY" \
    || echo "$segs" | grep -qE "^[[:space:]]*$WRAP([[:space:]]+[^[:space:]]+)*[[:space:]]+['\"]?(sf|sfdx)[[:space:]]+$DEPLOY" \
    || exit 0
fi

# 2. validaciones: siempre permitidas (solo CLI; el deploy por MCP no tiene modo validación)
[ "$mcp" = 0 ] && echo "$in" | grep -qiE 'dry.?run|check.?only' && exit 0

# 3. org destino: flag explícito, clave del MCP o, si no hay, la org por defecto
target=""
[ "$mcp" = 0 ] && target=$(echo "$in" | grep -oiE '(--target-org|-o)[= ]+[A-Za-z0-9_.@-]+' | head -1 | grep -oE '[A-Za-z0-9_.@-]+$')
[ -z "$target" ] && target=$(echo "$in" | grep -oiE '(usernameOrAlias|targetOrg|target_org) *: *[A-Za-z0-9_.@-]+' | head -1 | grep -oE '[A-Za-z0-9_.@-]+$')
if [ -z "$target" ]; then
  for f in ./.sf/config.json "$HOME/.sf/config.json"; do
    [ -f "$f" ] && target=$(grep -oE '"target-org" *: *"[^"]+' "$f" | grep -oE '[^"]+$') && [ -n "$target" ] && break
  done
fi

# 4. veredicto
if echo "$target" | grep -qiE 'pre|uat|prod'; then
  echo "BLOQUEADO POR POLÍTICA: despliegue real contra '$target'. En UAT, PRE y PRO el agente solo puede validar (--dry-run). El despliegue lo hace una persona." >&2
  exit 2
fi
exit 0
