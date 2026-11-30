#!/usr/bin/env bash
# Wartet, bis raw.githubusercontent.com die gerade gepushte Datei ausliefert.
# GitHub hält Dateien dort bis zu fünf Minuten im Cache. Veröffentlicht man
# vorher, holt sich Datawrapper noch die alte Fassung.
#
# Aufruf: scripts/warte_auf_github.sh output/daily_sst/daily_sst.csv
set -euo pipefail

datei="$1"
url="https://raw.githubusercontent.com/${GITHUB_REPOSITORY:-RobinKohrs/climateTracker}/refs/heads/main/$datei"

for versuch in $(seq 1 30); do
  if curl --fail --silent --location "$url" | cmp --silent - "$datei"; then
    echo "GitHub liefert die neue Fassung von $datei aus"
    exit 0
  fi
  echo "Versuch $versuch: noch die alte Fassung, warte 20 Sekunden"
  sleep 20
done

echo "Nach zehn Minuten liefert GitHub noch die alte Fassung von $datei aus" >&2
exit 1
