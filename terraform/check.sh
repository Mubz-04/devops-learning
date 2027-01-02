#!/usr/bin/env bash
# Check both projects without signing in or deploying anything.
set -euo pipefail
cd "$(dirname "$0")"
export PATH="$HOME/.local/bin:$PATH"
export CHECKPOINT_DISABLE=1
if ! command -v terraform >/dev/null || ! command -v aws >/dev/null; then
  bash scripts/tools.sh
fi

export TF_PLUGIN_CACHE_DIR="${TF_PLUGIN_CACHE_DIR:-$HOME/.cache/terraform-web/terraform-plugins}"
mkdir -p "$TF_PLUGIN_CACHE_DIR"

for lab in assignment-2-cloud-init assignment-1-wordpress; do
  printf '\nChecking %s\n' "$lab"
  terraform -chdir="$lab" fmt -check -recursive
  terraform -chdir="$lab" init -backend=false -input=false -lockfile=readonly
  terraform -chdir="$lab" validate
  terraform -chdir="$lab" test
done

echo
echo "Both configurations passed. No AWS resources have been created."
echo "For this terminal, run  export PATH=\"\$HOME/.local/bin:\$PATH\""
echo "Check your AWS account and any existing state before planning. See README.md."
