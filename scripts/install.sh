#!/usr/bin/env bash
#
# Install skills from this repository globally.
# Wraps `npx skills add` with sensible defaults:
#   - Global scope (-g)
#   - Auto-detect installed agents (no -a flag)
#   - Local repo as source
#
# Usage:
#   ./scripts/install.sh                          # interactive
#   ./scripts/install.sh --skill example          # install one skill
#   ./scripts/install.sh --skill a --skill b -y   # non-interactive
#   ./scripts/install.sh --all -y                 # install all skills
#
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"

args=()
interactive=true

while [[ $# -gt 0 ]]; do
  case "$1" in
    --all)
      args+=(--skill '*')
      shift
      ;;
    -y|--yes)
      interactive=false
      args+=(-y)
      shift
      ;;
    -h|--help)
      sed -n '2,14p' "$0" | sed 's/^# \?//'
      exit 0
      ;;
    *)
      args+=("$1")
      shift
      ;;
  esac
done

cmd=(npx skills add "$REPO_ROOT" -g)

if [[ ${#args[@]} -gt 0 ]]; then
  cmd+=("${args[@]}")
fi

echo "Installing skills from: $REPO_ROOT"
echo "Scope: global (auto-detect agents)"
echo ""

exec "${cmd[@]}"
