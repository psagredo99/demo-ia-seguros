#!/usr/bin/env bash
# Demo MM · Copia al usuario espejo el acceso de quien reporta (perfil, rol y permission sets) para que la prueba de
# usuario se haga con sus permisos. Uso: demo-mm-espejo.sh <username reporter> <username espejo> [org]
# Conserva siempre MM_PS_PruebasUsuario (acceso a la ECA por JWT). Si el perfil exige una licencia sin plazas libres,
# deja el perfil Platform y lo avisa: el resto (rol y permission sets) se copia igual. Imprime un resumen en markdown.
set -euo pipefail
REPORTER=$1; ESPEJO=$2; ORG=${3:-demo-dev}
KEEP=MM_PS_PruebasUsuario
jq() { command jq "$@" | tr -d '\r'; }  # Git Bash en Windows devuelve CRLF
q() { sf data query -o "$ORG" --json -q "$1" | jq -c '.result.records'; }

R=$(q "SELECT Id, ProfileId, Profile.Name, UserRoleId, UserRole.Name FROM User WHERE Username = '$REPORTER' AND IsActive = true" | jq -c '.[0] // empty')
[ -n "$R" ] || { echo "::warning::No existe o no está activo el usuario $REPORTER." >&2; exit 1; }
E=$(q "SELECT Id FROM User WHERE Username = '$ESPEJO'" | jq -r '.[0].Id')

# Perfil y rol (UserRoleId vacío = sin rol)
PERFIL=$(jq -r '.Profile.Name' <<<"$R"); ROL=$(jq -r '.UserRole.Name // "sin rol"' <<<"$R")
ROLID=$(jq -r '.UserRoleId // ""' <<<"$R")
NOTA=""
if ! sf data update record -o "$ORG" -s User -i "$E" -v "ProfileId=$(jq -r .ProfileId <<<"$R") UserRoleId='$ROLID'" >/dev/null 2>/tmp/espejo.err; then
  # ponytail: licencias agotadas en la scratch org; con más licencias Salesforce desaparece este caso
  sf data update record -o "$ORG" -s User -i "$E" -v "UserRoleId='$ROLID'" >/dev/null 2>&1
  NOTA=" (no copiado: $(grep -v Warning /tmp/espejo.err | grep -oE 'Error.*' | head -1); se mantiene $(q "SELECT Profile.Name FROM User WHERE Id = '$E'" | jq -r '.[0].Profile.Name'))"
fi

# Permission sets: igualar a los de quien reporta + KEEP
WANT=$(q "SELECT PermissionSetId, PermissionSet.Name FROM PermissionSetAssignment WHERE AssigneeId = '$(jq -r .Id <<<"$R")' AND PermissionSet.IsOwnedByProfile = false AND PermissionSet.PermissionSetGroupId = null")
HAVE=$(q "SELECT Id, PermissionSetId, PermissionSet.Name FROM PermissionSetAssignment WHERE AssigneeId = '$E' AND PermissionSet.IsOwnedByProfile = false AND PermissionSet.PermissionSetGroupId = null")
for id in $(jq -r --argjson w "$WANT" --arg k "$KEEP" '.[] | select(.PermissionSetId as $p | .PermissionSet.Name != $k and ([$w[].PermissionSetId] | index($p) | not)) | .Id' <<<"$HAVE"); do
  sf data delete record -o "$ORG" -s PermissionSetAssignment -i "$id" >/dev/null 2>&1
done
FALLOS=""
for ps in $(jq -r --argjson h "$HAVE" '.[] | select(.PermissionSetId as $p | [$h[].PermissionSetId] | index($p) | not) | .PermissionSet.Name + ":" + .PermissionSetId' <<<"$WANT"); do
  sf data create record -o "$ORG" -s PermissionSetAssignment -v "AssigneeId=$E PermissionSetId=${ps#*:}" >/dev/null 2>&1 || FALLOS+=" ${ps%%:*}"
done

echo "**Usuario de la prueba:** espejo de \`$REPORTER\` · perfil $PERFIL$NOTA · rol $ROL · permission sets: $(jq -r '[.[].PermissionSet.Name] | join(", ")' <<<"$WANT")${FALLOS:+ · sin poder asignar:$FALLOS}"
