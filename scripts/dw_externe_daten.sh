#!/usr/bin/env bash
# Für Grafiken, die ihre CSV von GitHub lesen (externe Daten): lässt
# Datawrapper die Datei sofort neu holen und wartet, bis im Chart dieselben
# Daten liegen wie im Repo. Von sich aus holt Datawrapper sie erst nach dem
# Veröffentlichen (am ersten Tag jede Minute, danach stündlich).
#
# Aufruf: scripts/dw_externe_daten.sh <chart_id> <daten.csv>
# Braucht den API-Key in der Umgebungsvariable DW_KEY.
set -euo pipefail

chart_id="$1"
daten="$2"

api="https://api.datawrapper.de/v3/charts/$chart_id"
auth="Authorization: Bearer $DW_KEY"

# GitHub liefert eine frisch gepushte Datei bis zu fünf Minuten lang alt aus
for versuch in $(seq 1 30); do
  curl --fail --silent --show-error --output /dev/null --request POST "$api/data/refresh" --header "$auth"
  if curl --fail --silent --show-error "$api/data" --header "$auth" | cmp --silent - "$daten"; then
    echo "$chart_id: Datawrapper hat die Daten aus dem Repo"
    exit 0
  fi
  echo "Versuch $versuch: Datawrapper hat noch die alte Fassung, warte 20 Sekunden"
  sleep 20
done

echo "$chart_id: Nach zehn Minuten liegt in Datawrapper noch die alte Fassung" >&2
exit 1
