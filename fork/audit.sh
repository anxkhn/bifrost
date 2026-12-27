#!/usr/bin/env bash
# Shows that this fork only changes the dashboard: no file of the gateway may differ from Bifrost.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
git fetch -q --no-tags https://github.com/maximhq/bifrost.git dev
base="$(git merge-base HEAD FETCH_HEAD)"
report="${GITHUB_STEP_SUMMARY:-/dev/stdout}"

other="$(git diff --name-only "$base" HEAD -- . ':!ui' ':!fork' ':!README.md' ':!.github' ':!tests/e2e')"
if [ -n "$other" ]; then
	printf 'These files should be the same as in Bifrost:\n%s\n' "$other"
	exit 1
fi

{
	echo "### Compared with [Bifrost ${base:0:9}](https://github.com/maximhq/bifrost/commit/$base)"
	echo
	echo "No file of the gateway is different (\`core\`, \`framework\`, \`plugins\`, \`transports\`, \`cli\`)."
	echo "Dashboard: $(git diff --shortstat "$base" HEAD -- ui)."
	echo
	echo "Every line that this fork adds to the dashboard:"
	echo
	echo '```diff'
	git diff "$base" HEAD -- ui | grep '^+' | grep -v '^+++' || true
	echo '```'
} >>"$report"
echo "base=$base" >>"${GITHUB_OUTPUT:-/dev/stdout}"
