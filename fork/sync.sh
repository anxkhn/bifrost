#!/usr/bin/env bash
# Brings the newest Bifrost code into this fork and keeps the paid pages out.
# Usage: fork/sync.sh [upstream branch or tag], dev by default. It commits, but does not push.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
ref="${1:-dev}"

[ -z "$(git status --porcelain --untracked-files=no)" ] || { echo "Commit or undo your changes first."; exit 1; }
[ "$(git branch --show-current)" = community ] || { echo "Switch to the community branch first."; exit 1; }
git remote get-url upstream >/dev/null 2>&1 || git remote add upstream https://github.com/maximhq/bifrost.git
git fetch --no-tags upstream "$ref"
new="$(git rev-parse --short FETCH_HEAD)"
if git merge-base --is-ancestor FETCH_HEAD HEAD; then
	echo "Already up to date with $ref ($new)."
	exit 0
fi

git merge --no-commit --no-ff FETCH_HEAD || true
# Bifrost still changes the files that this fork deleted. Delete them again, and keep our README.
xargs git rm -rfq --ignore-unmatch -- <fork/removed.txt
git checkout -q --ours -- README.md 2>/dev/null || true
git add README.md
if [ -n "$(git diff --name-only --diff-filter=U)" ]; then
	echo "Fix these files, then run: python3 fork/check.py && git commit"
	git diff --name-only --diff-filter=U
	exit 1
fi

python3 fork/check.py
(cd ui && npm ci --no-audit --no-fund && npx vite build && npx tsc --noEmit)
git add ui/app/routeTree.gen.ts 2>/dev/null || true
git commit -m "Merge Bifrost $ref ($new)"
echo "Done. Try it, then push."
