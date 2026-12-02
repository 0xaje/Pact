#!/usr/bin/env bash
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
missing=0
for name in pact-logo-light.png pact-logo-dark.png pact-icon.png pact-hero.png; do
  path="apps/web/assets/$name"
  if [[ -s "$path" ]]; then
    file "$path"
    if ! file -b "$path" | grep -q 'PNG image data'; then
      echo "INVALID PNG: $path"; missing=1
    fi
  else
    echo "MISSING: $path"; missing=1
  fi
done
if ((missing)); then
  echo "Install original recovered assets at the exact paths above."
  exit 1
fi
echo "Asset presence and PNG signature checks passed; browser rendering still requires verification."
