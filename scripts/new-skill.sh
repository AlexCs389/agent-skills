#!/usr/bin/env bash
#
# Scaffold a new skill in skills/<name>/.
#
# Usage:
#   ./scripts/new-skill.sh my-skill
#
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <skill-name>" >&2
  echo "Example: $0 my-skill" >&2
  exit 1
fi

name="$1"

if [[ ! "$name" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]]; then
  echo "Error: skill name must be kebab-case (lowercase letters, numbers, hyphens)" >&2
  exit 1
fi

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
target="$REPO_ROOT/skills/$name"

if [[ -e "$target" ]]; then
  echo "Error: $target already exists" >&2
  exit 1
fi

# npx skills init must run from skills/ with a relative name only.
# Absolute paths or paths like "skills/name" produce wrong directories
# and invalid frontmatter (name: skills/name or full path).
cd "$REPO_ROOT/skills"
npx skills init "$name"

echo ""
echo "Created: skills/$name/SKILL.md"
echo "Next: edit skills/$name/SKILL.md and run ./scripts/install.sh --skill $name -y"
