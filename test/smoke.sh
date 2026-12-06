#!/bin/sh
# Smoke test image: nacte Lua zavislosti nginx-proxy (crowdsec bouncer), overi proxy
# a stranku udrzby (nginx worker ji musi precist). Pouziti: test/smoke.sh <image>
set -eu
image=$1
dir=$(cd "$(dirname "$0")" && pwd)
name=nginx-proxy-smoke-$$

docker run --rm "$image" nginx -t
docker run -d --name "$name" -v "$dir/smoke.conf:/etc/nginx/conf.d/default.conf:ro" "$image" >/dev/null
trap 'rc=$?; [ $rc -eq 0 ] || docker logs "$name" 2>&1 | tail -20; docker rm -f "$name" >/dev/null; exit $rc' EXIT

sleep 3
docker exec "$name" curl -fsS http://127.0.0.1/ | grep -q '^lua ok '
docker exec "$name" curl -sS http://127.0.0.1/maintenance | grep -q 'Probíhá aktualizace'
[ "$(docker exec "$name" curl -fsS -H 'X-Test-Ip: 8.8.8.8' http://127.0.0.1/country)" = US ]
[ "$(docker exec "$name" curl -fsS -H 'X-Test-Ip: 81.31.47.202' http://127.0.0.1/country)" = CZ ]
if docker logs "$name" 2>&1 | grep -E '\[(emerg|alert|crit|error)\]'; then
	exit 1
fi
docker exec "$name" nginx -v
echo "smoke test OK"
