#!/usr/bin/env bash
#
# List all installable skills in this repository.
#
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"

exec npx skills add "$REPO_ROOT" --list
