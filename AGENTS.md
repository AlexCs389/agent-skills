# AGENTS.md

Guidance for AI coding agents working in this repository.

## Repository Overview

Personal collection of Agent Skills — modular instruction sets that extend agent capabilities. Each skill is a directory with a `SKILL.md` file following the [Agent Skills specification](https://agentskills.io).

## Directory Structure

```
skills/
  {skill-name}/           # kebab-case directory name
    SKILL.md              # Required: skill definition
    reference.md          # Optional: detailed docs (loaded on demand)
    examples.md           # Optional: usage examples
    scripts/              # Optional: executable scripts
      {script-name}.sh
```

## Naming Conventions

- **Skill directory**: `kebab-case` (e.g., `code-review`, `commit-helper`)
- **SKILL.md**: Always uppercase, always this exact filename
- **Scripts**: `kebab-case.sh` or `kebab-case.mjs`

## SKILL.md Format

```markdown
---
name: {skill-name}
description: {One sentence with WHAT and WHEN. Include trigger phrases.}
---

# {Skill Title}

{Brief description.}

## When to Use

{Scenarios where this skill applies.}

## Instructions

{Step-by-step guidance for the agent.}
```

### Required frontmatter fields

- `name`: Unique identifier (lowercase, hyphens, max 64 chars)
- `description`: Brief explanation in third person, including trigger terms

### Optional frontmatter

- `metadata.internal: true` — hides skill from default discovery (for templates)

## Best Practices

- Keep `SKILL.md` under 500 lines; use `reference.md` for detailed content
- Write specific descriptions so agents know when to activate the skill
- Prefer scripts over inline code for repeatable operations
- File references should be one level deep from `SKILL.md`

## Creating a New Skill

```bash
./scripts/new-skill.sh my-skill
# or copy skills/_template/ to skills/my-skill/
```

Do **not** edit `skills/_template/` directly — it is marked as internal and serves as a copy source only.

## Testing Changes

After editing a skill, install and verify:

```bash
./scripts/install.sh --skill my-skill -y
npx skills list -g
```

## End-User Installation

For skills published to GitHub:

```bash
npx skills add AlexCs389/agent-skills --skill {skill-name} -g -y
```

For local development:

```bash
./scripts/install.sh --skill {skill-name} -y
```
