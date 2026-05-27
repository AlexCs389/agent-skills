---
name: git
description: >
  Generates git branch name, conventional commit message, and PR title/description from
  current changes. Uses git status and diff. Optional prompts for context, language, PR
  format, task links, and commit verbosity. Use when user invokes /git-pr, asks for
  commit message + branch + PR description, or wants copy-paste git/PR artifacts.
---

# Git PR Kit

Generate three copy-paste artifacts from the current working tree:

1. **Branch name** (Conventional Commits style)
2. **Commit message** (Conventional Commits)
3. **PR title + description** (Markdown)

## Trigger

Activate when the user invokes **`/git-pr`** or asks to generate commit, branch, and PR description together.

## Workflow

### Step 1 — Gather git context (always)

Run in parallel when possible:

```bash
git status
git diff
git diff --staged
git log -5 --oneline
git branch --show-current
```

Prefer **staged diff** for commit/PR intent. If nothing is staged, use unstaged diff and note it in the output.

### Step 2 — Optional questions (skippable)

Ask **once**, in a single message. The user may answer selectively, say **"defaults"**, or **"skip"** to use all defaults.

| # | Question | Default if skipped |
|---|----------|-------------------|
| 1 | Any extra context to consider? (business reason, constraints, rollout notes) | None — rely on git diff only |
| 2 | PR description format: **structured** (sections) or **descriptive** (prose)? | **structured** |
| 3 | Language: **English** or **Spanish**? | **English** |
| 4 | Task link from Notion, Jira, or Linear? (fills matching line in **Task** section) | None — all three lines empty |
| 5 | Commit message style: **short** (subject only) or **detailed** (subject + body)? | **short** |

**Rules for questions:**

- All questions are optional — never block generation if the user wants to proceed immediately.
- If the user already specified any option in their message, do not re-ask it; apply it and only ask the rest.
- If the user says "defaults", "skip", "just generate", or similar — skip all questions and use defaults.
- Do not ask more than one round of questions unless the user initiates another `/git-pr`.

### Step 3 — Generate outputs

Infer `type`, `scope`, and summary from the diff. Follow [Conventional Commits](https://www.conventionalcommits.org/).

**Types:** `feat`, `fix`, `refactor`, `perf`, `docs`, `test`, `chore`, `build`, `ci`, `style`, `revert`

#### Branch name

Format: `<type>/<short-kebab-summary>`

- Lowercase, hyphens only, no spaces
- Max ~50 chars, drop filler words
- Examples: `feat/user-profile-endpoint`, `fix/auth-token-expiry`, `chore/update-deps`

#### Commit message

**Short (default):** subject line only

```
<type>(<scope>): <imperative summary>
```

- Imperative mood: "add", "fix", "remove" — not "added" or "adding"
- Scope optional; omit if unclear
- ≤72 chars; no trailing period
- No body unless **detailed** mode

**Detailed:** subject + blank line + body

- Body explains **why**, not what (the diff shows what)
- Wrap at 72 chars
- Include `BREAKING CHANGE:` footer when applicable
- Reference task link at end if provided: `Refs LINEAR-123`, `Closes JIRA-456`

#### PR title

One line, concise, same language as the PR body.

- Pattern: `<type>(<scope>): <summary>` or a clear feature/fix title matching team convention
- ≤72 chars when possible

#### PR description

**Structured (default)** — use this template. Populate **New Files** and **Modified Files** from `git status` and the diff. Classify each path: added → New Files; modified/renamed → Modified Files; deleted → list under Modified Files as `Removed \`path\``.

English:

```markdown
## Summary

Brief explanation of what this PR does.

## Motivation

Why this change is needed.

## Changes

### New Files

- Added `path/to/file`

### Modified Files

- Updated `path/to/file`
- Refactored `path/to/file`

## Task

- Notion:
- Jira:
- Linear:
```

Spanish:

```markdown
## Resumen

Breve explicación de qué hace este PR.

## Motivación

Por qué se necesita este cambio.

## Cambios

### Archivos nuevos

- Agregado `path/to/file`

### Archivos modificados

- Actualizado `path/to/file`
- Refactorizado `path/to/file`

## Tarea

- Notion:
- Jira:
- Linear:
```

**Task section rules:**

- Always include all three lines (Notion, Jira, Linear).
- If the user provided a task link, fill **only** the matching line; leave the other two empty after the colon.
- Infer provider from the URL when possible (notion.so → Notion, atlassian.net/jira → Jira, linear.app → Linear).

**Link format by provider:**

| Provider | Format | Example |
|----------|--------|---------|
| **Notion** | `[text](url)` — use page or task title as link text | `- Notion: [Auth refactor spec](https://notion.so/...)` |
| **Jira** | `[text](url)` — use issue key (and optional short title) as link text | `- Jira: [PROJ-456](https://company.atlassian.net/browse/PROJ-456)` |
| **Linear** | `[issue-id](url)` | `- Linear: [ENG-123](https://linear.app/team/issue/ENG-123)` |

- **Notion** and **Jira** must always use markdown links `[text](url)` — never a bare URL.
- **Linear** keeps the `[issue-id](url)` format above.

- Omit **New Files** or **Modified Files** subsections when empty; do not leave placeholder backticks or brackets in final output.
- Use backticks around file paths in list items.

**Descriptive (non-default):** 1–2 paragraphs of prose covering summary, motivation, and changes. Still include PR title. Append a **Task** block at the end if a link was provided.

### Step 4 — Present output

Return all artifacts in **separate fenced code blocks** ready to copy-paste:

1. `Branch`
2. `Commit`
3. `PR` (title on first line, blank line, then description body)

Prefix with a one-line note if nothing was staged or if defaults were used.

**Do not** run `git commit`, `git checkout -b`, or `gh pr create` unless the user explicitly asks.

## Examples

### User: `/git-pr` then `defaults`

Agent runs git commands, skips questions, outputs:

```
Branch
feat/add-user-profile-endpoint

Commit
feat(api): add GET /users/:id/profile

PR
feat(api): add user profile endpoint

## Summary

Adds a lightweight profile endpoint that returns public user fields only.

## Motivation

The mobile client needs profile data without the full user payload to reduce bandwidth on cold-launch screens.

## Changes

### New Files

- Added `app/controllers/users/profile_controller.rb`
- Added `app/serializers/user_profile_serializer.rb`

### Modified Files

- Updated `config/routes.rb`

## Task

- Notion:
- Jira:
- Linear:
```

### User: `/git-pr` with context

User: `/git-pr` → adds context "mobile team needs smaller payload" → Spanish → Linear link → detailed commit

Apply: structured PR in Spanish, detailed commit with body, branch + short PR title aligned with changes.

## Boundaries

- Only generates text artifacts; does not mutate git state or open PRs.
- Does not replace code review — file lists are derived from git status/diff.
- If the diff is empty, say so and ask what changes to base the output on.
