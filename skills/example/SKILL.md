---
name: example
description: Minimal example skill demonstrating the Agent Skills format. Use when testing skill installation or as a reference for creating new skills.
---

# Example Skill

This is a minimal skill to validate that installation works correctly across AI agents.

## When to Use

- Testing `./scripts/install.sh` or `npx skills add`
- Verifying that an agent loads skills from the global directory
- As a starting point when authoring a new skill

## Instructions

When this skill is invoked:

1. Confirm the skill loaded successfully
2. Report which agent is running (Cursor, Claude Code, Codex, etc.)
3. Summarize what this skill demonstrates: YAML frontmatter, markdown body, and progressive disclosure pattern

## Output Format

```
Skill "example" loaded successfully.
Agent: [agent name]
Purpose: Validates Agent Skills installation and format.
```
