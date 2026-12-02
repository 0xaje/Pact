#!/usr/bin/env bash
# Pact submission-critical repository inventory. Read-only; no installation, keys, or transactions.
set -euo pipefail
ROOT="$(git rev-parse --show-toplevel)"
cd "$ROOT"
echo "=== Repository ==="
printf 'Root: %s\n' "$ROOT"
git branch --show-current
git rev-parse --short HEAD
git status --short
echo "=== Tracked application/build files ==="
git ls-files | grep -E '(^|/)(package\.json|pnpm-lock\.yaml|vite\.config\.[^/]+|next\.config\.[^/]+|requirements\.txt|pyproject\.toml|Dockerfile|README\.md|index\.html|main\.(tsx|jsx|ts|js|py)|App\.(tsx|jsx)|LICENSE|.*\.test\.(ts|tsx|js))$' | head -120 || true
echo "=== Tracked app directories ==="
git ls-files | awk -F/ '/^(apps|web|frontend|ui|site)\// {print $1 "/" $2}' | sort -u
echo "=== Frontend package manifests ==="
while IFS= read -r file; do
  echo "--- $file"
  if command -v jq >/dev/null; then jq '{name,scripts,dependencies,devDependencies}' "$file" 2>/dev/null || echo "Manifest unreadable"; else sed -n '1,100p' "$file"; fi
done < <(git ls-files '*package.json' | grep -vE '(^|/)(node_modules|vendor)/' | head -20)
echo "=== Agent source and tests ==="
git ls-files 'apps/agent/*' 'apps/agent/**/*' | head -100
echo "=== Submission evidence and deployment artifacts ==="
git ls-files | grep -Ei '(deploy|address|evidence|demo|submission|license|video)' | head -120 || true
echo "=== Git tracked files by top-level directory ==="
git ls-files | awk -F/ '{print $1}' | sort | uniq -c | sort -nr | head -30
echo "INVENTORY COMPLETE: this is file presence only; no application functionality or live delivery verified."
