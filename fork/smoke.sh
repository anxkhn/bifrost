#!/usr/bin/env bash
# Starts a build with an empty folder and checks that it answers. Usage: smoke.sh <program | docker:image> <version>
set -euo pipefail
what="$1" version="$2" url=http://127.0.0.1:18080
data="$(mktemp -d)"
export BIFROST_SETUP_TOKEN=smoke

if [[ "$what" == docker:* ]]; then
	id="$(docker run -d -p 127.0.0.1:18080:8080 -e BIFROST_SETUP_TOKEN "${what#docker:}")"
	trap 'docker logs "$id" 2>&1 | tail -20; docker rm -f "$id" >/dev/null' EXIT
else
	# The first start downloads the model list. On a slow machine that can run out of time, and then a second start finishes it.
	start() { "$what" -app-dir "$data" -port 18080 -host 127.0.0.1 >"$data/log" 2>&1 & pid=$!; }
	start
	trap 'kill $pid 2>/dev/null || true; tail -20 "$data/log"' EXIT
fi

starts=1
for _ in $(seq 150); do
	got="$(curl -fsS -m 5 "$url/api/version" 2>/dev/null || true)"
	[ -n "$got" ] && break
	if [ -n "${pid:-}" ] && ! kill -0 "$pid" 2>/dev/null; then
		echo "It stopped at start $starts:"
		tail -3 "$data/log"
		[ "$starts" -lt 3 ] || break
		starts=$((starts + 1))
		start
	fi
	sleep 2
done
[ "$got" = "\"$version\"" ] || { echo "Expected version $version, got: $got"; exit 1; }
[[ "$(curl -fsS -m 10 "$url/workspace/dashboard")" == *'<div id="root"'* ]] || { echo "The dashboard does not open"; exit 1; }
[ "$(curl -s -o /dev/null -w '%{http_code}' "$url/api/providers")" != 200 ] || { echo "The API must ask for the setup token"; exit 1; }
curl -fsS -m 10 -H "X-Bifrost-Setup-Token: smoke" "$url/api/providers" >/dev/null
echo "It works: $got (start $starts)"
