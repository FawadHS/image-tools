#!/usr/bin/env bash
# scripts/ci-local.sh: the gate for image-tools, run locally (no GitHub Actions run on push or PR).
# Runs the checks that work today, stops at the first failure, and ends with
#   CI-LOCAL: PASS <sha>   or   CI-LOCAL: FAIL <step>
# No output is not a pass. Run it from the repo root or any worktree, after `npm ci`.
set -uo pipefail
cd "$(git rev-parse --show-toplevel)" || { echo "CI-LOCAL: FAIL not-a-git-checkout"; exit 1; }
sha=$(git rev-parse --short HEAD)
[ -z "$(git status --porcelain)" ] || sha="$sha+dirty"
[ -d node_modules ] || { echo "CI-LOCAL: FAIL no node_modules (run: npm ci)"; exit 1; }
export CI=1

step() {
  local name=$1; shift
  local t0=$SECONDS
  echo "== $name: $*"
  if "$@"; then echo "   $name ok ($((SECONDS - t0))s)"; else echo "CI-LOCAL: FAIL $name"; exit 1; fi
}

# Not in the gate yet, printed on every run so the gap stays visible:
echo "SKIPPED lint: no eslint.config.js (ESLint 9 finds no config)"
echo "SKIPPED test:e2e: Playwright, needs browsers and a dev server; run npm run test:e2e by hand"

step test  npm test --silent
step build npm run -s build
echo "CI-LOCAL: PASS $sha"
