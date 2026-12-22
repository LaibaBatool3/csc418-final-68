#!/usr/bin/env bash
set -euo pipefail
url=http://${SHOPCALC_HOST:-127.0.0.1}:8068
curl -fsS --retry 15 --retry-all-errors --retry-delay 1 --max-time 3 "$url/health" | grep -x OK
for pair in 5:38 -2:-11; do
  x=${pair%:*}
  actual=$(curl -fsS --max-time 5 "$url/score?x=$x")
  echo "score($x) = $actual"
  [[ "$actual" == "${pair#*:}" ]]
done
