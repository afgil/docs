#!/usr/bin/env bash
# Pushes the commit a workflow just made to main. main only takes commits with
# the `check-mdx` check, and a push made with GITHUB_TOKEN starts no workflow:
# so the check runs here and is reported on the commit before it reaches main.
# Needs GH_TOKEN and `contents: write`, `statuses: write`.
set -euo pipefail

deps=$(grep -oE '@mdx-js/mdx@.*$' .github/workflows/check-mdx.yml | head -1)
tool=$(mktemp -d)
# shellcheck disable=SC2086 — one argument per package
npm install --silent --no-save --no-package-lock --prefix "$tool" $deps
cp scripts/check_mdx.mjs "$tool/"
node "$tool/check_mdx.mjs"

sha=$(git rev-parse HEAD)
branch="generated/${GITHUB_RUN_ID:?}-${GITHUB_RUN_ATTEMPT:-1}"
git push --quiet origin "HEAD:refs/heads/$branch"
trap 'git push --quiet origin --delete "$branch" || true' EXIT
gh api -X POST "repos/${GITHUB_REPOSITORY:?}/statuses/$sha" \
  -f state=success -f context=check-mdx \
  -f description="Páginas revisadas al generar los archivos" --silent
git push origin "HEAD:refs/heads/main"
