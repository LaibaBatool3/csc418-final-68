#!/usr/bin/env bash
set -euo pipefail
name=shopcalc-68
image="$name:${BUILD_NUMBER:?missing Jenkins build number}"
docker image inspect "$image" >/dev/null
if docker container inspect "$name" >/dev/null 2>&1; then
  docker rm -f "$name"
fi
docker run -d --name "$name" --restart unless-stopped -p "${SHOPCALC_BIND:+$SHOPCALC_BIND:}8068:8080" -e REG_NO=FA23-BSE-068 "$image"
