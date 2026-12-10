#!/usr/bin/env bash
# Schiebt neue Daten und die Anmerkung in ein Datawrapper-Chart.
# Veröffentlicht nur, was schon einmal veröffentlicht wurde: Das erste Mal
# passiert im Editor, wenn der Titel steht.
#
# Aufruf: scripts/dw_aktualisieren.sh <chart_id> <daten.csv> <anmerkung.txt> [einstellungen.json]
# einstellungen.json: optional, Einstellungen, die mit den Daten wandern (Meereis: x-Bereich)
# Braucht den API-Key in der Umgebungsvariable DW_KEY.
set -euo pipefail

chart_id="$1"
daten="$2"
anmerkung="$3"
einstellungen="${4:-}"

api="https://api.datawrapper.de/v3/charts/$chart_id"
auth="Authorization: Bearer $DW_KEY"

# Vergleich mit dem Chart, nicht mit dem letzten Commit: So holt ein Lauf
# nach, was ein fehlgeschlagener liegen gelassen hat.
if curl --fail --silent --show-error "$api/data" --header "$auth" | cmp --silent - "$daten"; then
  echo "$chart_id: Daten unverändert, nichts zu tun"
  exit 0
fi

curl --fail --silent --show-error --output /dev/null --request PUT "$api/data" \
  --header "$auth" \
  --header "content-type: text/csv" \
  --data-binary "@$daten"

notiz=$(jq --raw-input --slurp '{metadata: {annotate: {notes: (. | rtrimstr("\n"))}}}' "$anmerkung")
curl --fail --silent --show-error --output /dev/null --request PATCH "$api" \
  --header "$auth" \
  --header "content-type: application/json" \
  --data "$notiz"

if [ -n "$einstellungen" ]; then
  curl --fail --silent --show-error --output /dev/null --request PATCH "$api" \
    --header "$auth" \
    --header "content-type: application/json" \
    --data "@$einstellungen"
fi

veroeffentlicht=$(curl --fail --silent --show-error "$api" --header "$auth" | jq --raw-output '.publishedAt // empty')
if [ -z "$veroeffentlicht" ]; then
  echo "$chart_id: Entwurf aktualisiert. Noch nie veröffentlicht, bleibt so."
  exit 0
fi

curl --fail --silent --show-error --output /dev/null --request POST "$api/publish" --header "$auth"
echo "$chart_id: aktualisiert und neu veröffentlicht"
