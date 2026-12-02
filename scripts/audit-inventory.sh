#!/usr/bin/env bash
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
OUT="$(mktemp -d /tmp/pact-audit.XXXXXX)"
{
echo "=== CHECKPOINT ==="
git rev-parse HEAD
git branch --show-current
git status --short
echo "=== TRACKED FILES ==="
git ls-files
echo "=== TRACKED FILE COUNTS ==="
git ls-files | awk -F/ '{print $1}' | sort | uniq -c
echo "=== CONFIGURATION AND MANIFESTS ==="
git ls-files | grep -Ei '(^|/)(package(-lock)?\.json|foundry\.toml|pyproject\.toml|requirements[^/]*\.txt|\.gitignore|\.gitmodules|.*\.ya?ml|.*\.json)$' || true
echo "=== SOURCE IMPORTS AND REFERENCES ==="
git grep -nE '^[[:space:]]*(import |from |require\()|<script|<link|<img' -- '*.sol' '*.py' '*.js' '*.html' || true
echo "=== POSSIBLE GENERATED OR TEMPORARY TRACKED FILES ==="
git ls-files | grep -Ei '(^|/)(node_modules|__pycache__|cache|out|dist|\.venv)(/|$)|\.(pyc|tmp|bak|swp)$' || true
echo "=== SENSITIVE FILENAME CANDIDATES (names only) ==="
git ls-files | grep -Ei '(^|/)(\.env($|\.)|.*keystore.*|.*private.?key.*|.*\.pem$)' || true
echo "=== ASSET CHECK ==="
bash scripts/check-web-assets.sh || true
} > "$OUT/inventory.txt"
echo "Inventory: $OUT/inventory.txt"
echo "No source files changed; no network transactions performed."
