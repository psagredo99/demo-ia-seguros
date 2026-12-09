#!/bin/bash
# Crea el entorno de la demo desde cero: org de desarrollo con datos y usuarios, y UAT simulada vacía.
# Uso: bash bin/install-scratch.sh [alias-desarrollo] [devhub] [alias-uat]
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
ALIAS=${1:-demo-dev}
DEVHUB=${2:-SF_DEVHUB}
UAT=${3:-demo-uat}

sf org delete scratch -p -o "$ALIAS" &>/dev/null || true
sf org create scratch -f config/project-scratch-def.json -a "$ALIAS" -v "$DEVHUB" -d -y 30 -w 15
ADMIN=$(sf org display -o "$ALIAS" --json | grep -oE '"username": *"[^"]+' | grep -oE '[^"]+$')
sf data update record -s User -w "Username=$ADMIN" -v "FirstName=Sergio LastName=Prieto TimeZoneSidKey=Europe/Madrid LocaleSidKey=es_ES LanguageLocaleKey=es" -o "$ALIAS"
sf project deploy start -o "$ALIAS" -w 15
sf org assign permset -n Seguros_Tramitador -n Asistente_IA -n Tickets_Ayentic -o "$ALIAS"
sf apex run -f scripts/apex/seed.apex -o "$ALIAS"
sf org create user -f config/users/tramitadora.json -o "$ALIAS" -a demo-tramitadora
sf org create user -f config/users/consulta.json -o "$ALIAS" -a demo-consulta
sf apex run -f scripts/apex/seed-volumen.apex -o "$ALIAS"   # después de los usuarios: reparte la cartera con Laura

# UAT simulada: vacía. Un --dry-run contra ella valida el proyecto completo; el despliegue real lo bloquea el hook
sf org list --json | grep -q "\"alias\": *\"$UAT\"" || sf org create scratch -f config/project-scratch-def.json -a "$UAT" -v "$DEVHUB" -y 30 -w 15

# Clave de Claude: solo desde la variable de entorno (por stdin, sin ficheros); nunca en el repositorio.
# No se usa ANTHROPIC_API_KEY porque Claude Code la leería para su propia facturación.
if [ -n "${CLAUDE_DEMO_API_KEY:-}" ]; then
  printf '{"externalCredential":"Anthropic","principalName":"Principal","principalType":"NamedPrincipal","authenticationProtocol":"Custom","credentials":{"ApiKey":{"value":"%s","encrypted":true}}}' "$CLAUDE_DEMO_API_KEY" \
    | sf api request rest "services/data/v64.0/named-credentials/credential" --method POST --body - -o "$ALIAS" > /dev/null
  CLAVE="puesta desde CLAUDE_DEMO_API_KEY"
else
  CLAVE="FALTA. Relanza con CLAUDE_DEMO_API_KEY=... o ponla en Setup > External Credentials > Anthropic > Principal > ApiKey"
fi

echo ""
echo "Entorno listo: sf org open -o $ALIAS -p lightning/app/c__Seguros"
echo "Clave de Claude: $CLAVE"
