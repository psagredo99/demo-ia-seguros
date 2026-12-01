#!/bin/bash
# Autocomprobación del hook. Ejecutar: bash .claude/hooks/sf-deploy-gate.test.sh
G="$(cd "$(dirname "$0")" && pwd)/sf-deploy-gate.sh"; fail=0
t() { echo "$3" | bash "$G" >/dev/null 2>&1; got=$?
  if [ "$got" = "$1" ]; then echo "ok   $2"; else echo "FAIL $2 (esperado $1, obtenido $got)"; fail=1; fi; }
b() { echo "{\"tool_name\":\"Bash\",\"tool_input\":{\"command\":\"$1\"}}"; }

t 2 "deploy a demo-uat"               "$(b 'sf project deploy start -o demo-uat')"
t 2 "deploy a PRO (flag largo)"       "$(b 'sf project deploy start --target-org mutua-prod -x package.xml')"
t 2 "deploy envuelto en bash -c"      "$(b 'bash -c sf project deploy start -o demo-uat')"
t 2 "MCP deploy_metadata a UAT"       '{"tool_name":"mcp__salesforce__deploy_metadata","tool_input":{"usernameOrAlias":"demo-uat"}}'
t 0 "validación dry-run a UAT"        "$(b 'sf project deploy start -o demo-uat --dry-run')"
t 0 "deploy a la scratch org"         "$(b 'sf project deploy start -o mutua-demo')"
t 0 "consulta, no deploy"             "$(b 'sf data query -q \"SELECT Id FROM Account\" -o demo-uat')"
t 0 "texto que solo menciona deploy"  "$(b 'echo usar sf project deploy start')"
exit $fail
