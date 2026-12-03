#!/usr/bin/env bash
# Demo MM · Compara el acceso a registros de quien reporta y del usuario espejo sobre los registros que cita el issue
# (POL-xxx, SIN-xxx), con UserRecordAccess (sharing + permisos de objeto). El cuerpo del issue entra por stdin.
# Uso: gh issue view N --json body -q .body | demo-mm-acceso.sh <username reporter> <username espejo> [org]
# Imprime una línea para la evidencia. Sale con 0 si coincide (o no hay registros) y con 2 si no se reproduce.
set -euo pipefail
REPORTER=$1; ESPEJO=$2; ORG=${3:-demo-dev}
jq() { command jq "$@" | tr -d '\r'; }  # Git Bash en Windows devuelve CRLF
q() { sf data query -o "$ORG" --json -q "$1" | jq -c '.result.records'; }

# ponytail: solo pólizas y siniestros, que es lo que citan los issues; ampliar el regex y el mapa si citan otros objetos
REFS=$(grep -oE '\b(POL|SIN)-[0-9]{3,6}\b' | sort -u || true)
[ -n "$REFS" ] || { echo "**Acceso a registros:** el issue no cita registros; no se compara."; exit 0; }
lst() { grep "^$1-" <<<"$REFS" | sed "s/.*/'&'/" | paste -sd, -; }
IDS=$( { [ -z "$(lst POL)" ] || q "SELECT Id, Name FROM Poliza__c WHERE Name IN ($(lst POL))"
         [ -z "$(lst SIN)" ] || q "SELECT Id, Name FROM Siniestro__c WHERE Name IN ($(lst SIN))"; } | jq -s -c 'add // []')
[ "$(jq length <<<"$IDS")" -gt 0 ] || { echo "**Acceso a registros:** los registros citados ($(paste -sd' ' <<<"$REFS")) no existen en la org; no se compara."; exit 0; }
LISTA=$(jq -r 'map("'"'"'" + .Id + "'"'"'") | join(",")' <<<"$IDS")

acc() {
  q "SELECT RecordId, HasReadAccess, HasEditAccess FROM UserRecordAccess WHERE UserId = '$(q "SELECT Id FROM User WHERE Username = '$1'" | jq -r '.[0].Id')' AND RecordId IN ($LISTA)" |
    jq -c 'map({(.RecordId): (if .HasEditAccess then "edición" elif .HasReadAccess then "lectura" else "sin acceso" end)}) | add // {}'
}
A=$(acc "$REPORTER"); B=$(acc "$ESPEJO")
DIF=$(jq -r --argjson a "$A" --argjson b "$B" '.[] | select($a[.Id] != $b[.Id]) | "\(.Name) (quien reporta: \($a[.Id]) · espejo: \($b[.Id]))"' <<<"$IDS" | paste -sd';' - | sed 's/;/; /g')
if [ -z "$DIF" ]; then
  echo "**Acceso a registros:** igual que quien reporta en $(jq length <<<"$IDS") registro(s): $(jq -r --argjson a "$A" 'map("\(.Name) \($a[.Id])") | join(", ")' <<<"$IDS")"
else
  echo "**Acceso a registros:** ⚠️ no reproducido: $DIF. Los criterios sobre esos registros son NO CONCLUYENTE."
  exit 2
fi
