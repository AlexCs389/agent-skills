---
name: git
description: >
  Generates git branch name, conventional commit message, and PR title/description from
  all current changes (staged, unstaged, and untracked). Uses git status and diff.
  Use /git-pr for interactive prompts or /git-pr-defaults for immediate output with
  defaults. Also activates when user asks for commit message + branch + PR description.
---

# Git PR Kit

Generate three copy-paste artifacts from the current working tree:

1. **Branch name** (Conventional Commits style)
2. **Commit message** (Conventional Commits)
3. **PR title + description** (Markdown)

## Trigger

Activate on either command (or when the user asks to generate commit, branch, and PR together):

| Command | Behavior |
|---------|----------|
| **`/git-pr`** | Interactive — gather git context, **ask all questions**, then generate after the user answers |
| **`/git-pr-defaults`** | Fast — gather git context and generate immediately with defaults (no questions) |

**Aliases for defaults mode:** `/git-pr defaults`, `/git-pr-defaults`, or user says "defaults" / "skip" / "just generate" alongside `/git-pr-defaults`.

## Workflow

### Step 1 — Gather git context (always)

Run in parallel when possible:

```bash
git status
git status --porcelain
git diff
git diff --staged
git log -5 --oneline
git branch --show-current
```

Build intent from the **full working tree** — do not prefer staged over unstaged:

| Source | What it covers |
|--------|----------------|
| `git diff --staged` | Tracked files already in the index |
| `git diff` | Tracked files modified but not staged |
| `git status` / `--porcelain` | Untracked and renamed files |

**Untracked files:** `git diff` omits them. For every untracked path in `git status`, read the file (or list directory contents) and treat it like any other change.

**Combined scope:** staged + unstaged + untracked = one picture. Staging is not required for generation; the user may commit later.

Only honor a **staged-only** scope if the user explicitly asks (e.g. "solo staged", "staged only").

### Step 2 — Questions (mode-dependent)

#### `/git-pr` — interactive (iterative questionnaire)

After Step 1, run a **one-question-at-a-time interview**. Do **not** generate branch, commit, or PR until all questions are answered.

**Use the AskQuestion tool when available** (Cursor Plan-style UI). Ask **one question per turn**, wait for the answer, then ask the next. Never dump all questions in a single plain-text block.

**Fallback without AskQuestion:** ask one question per chat message; wait for the user's reply before the next.

#### Question sequence

Ask in this order. Skip any question already answered in the user's invocation (e.g. `/git-pr español` → skip language).

| # | ID | AskQuestion prompt | Options |
|---|-----|-------------------|---------|
| 1 | `language` | PR and commit language? | English · Spanish |
| 2 | `pr-format` | PR description format? | Structured (sections) · Descriptive (prose) |
| 3 | `commit-style` | Commit message style? | Short (subject only) · Detailed (subject + body) |
| 4 | `extra-context` | Any extra context beyond the diff? | No extra context · Yes, I'll provide it |
| 5 | `task-link` | Task link (Notion, Jira, Linear)? | No task link · Yes, I'll provide it |

**Open-ended follow-ups (questions 4 and 5 only):**

- If the user picks **"Yes, I'll provide it"** for extra context → ask once in chat for free text (business reason, constraints, rollout). Default to none if they send empty or "skip".
- If the user picks **"Yes, I'll provide it"** for task link → ask once in chat for the URL. Default to none if empty or "skip".

**AskQuestion call shape (example for question 1):**

```json
{
  "title": "Git PR Kit",
  "questions": [{
    "id": "language",
    "prompt": "PR and commit language?",
    "options": [
      { "id": "english", "label": "English" },
      { "id": "spanish", "label": "Spanish" }
    ]
  }]
}
```

**Interactive rules:**

- **One question per turn** — never combine multiple AskQuestion calls in parallel during the interview.
- **Always run the full sequence** unless the user pre-answered an item in the invocation.
- Map option IDs to choices: `english`/`spanish`, `structured`/`descriptive`, `short`/`detailed`, `none`/`provide`.
- After the last answer (including any open-ended follow-ups), proceed to Step 3.
- Do not start another round unless the user invokes `/git-pr` again.

#### `/git-pr-defaults` — fast (never ask)

Skip questions entirely. Use all defaults from the table above and go straight to Step 3.

### Step 3 — Generate outputs

Infer `type`, `scope`, and summary from the **combined working tree** (staged, unstaged, and untracked). Follow [Conventional Commits](https://www.conventionalcommits.org/).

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

**Structured (default)** — use this template. Populate **New Files** and **Modified Files** from `git status` and the diff. Classify each path: added → New Files; modified/renamed → Modified Files; deleted → Modified Files.

**File list rules:**

- **One entry per path** — deduplicate; never list the same file twice.
- **Summary on the same line** — append an em dash and a brief summary of what changed in that file.
- Format: ``- `path/to/file` — summary of changes in this file``
- For new files: ``- `path/to/file` — what was added``
- For removed files: ``- `path/to/file` — removed (reason if clear from diff)``
- Omit **New Files** or **Modified Files** subsections when empty.
- Use backticks around file paths only — not around the summary.

English:

```markdown
## Summary

Brief explanation of what this PR does.

## Motivation

Why this change is needed.

## Changes

### New Files

- `app/serializers/user_profile_serializer.rb` — adds public-field serializer for profile responses

### Modified Files

- `config/routes.rb` — registers GET /users/:id/profile
```

Spanish:

```markdown
## Resumen

Breve explicación de qué hace este PR.

## Motivación

Por qué se necesita este cambio.

## Cambios

### Archivos nuevos

- `app/serializers/user_profile_serializer.rb` — agrega serializer de campos públicos para respuestas de perfil

### Archivos modificados

- `config/routes.rb` — registra GET /users/:id/profile
```

**Task section rules:**

- **Omit the Task section entirely** when the user did not provide a task link.
- When a link is provided, append a **Task** section with **only** the matching provider line.
- Infer provider from the URL when possible (notion.so → Notion, atlassian.net/jira → Jira, linear.app → Linear).

**Link format by provider:**

| Provider | Format | Example |
|----------|--------|---------|
| **Notion** | `- Notion: [text](url)` — use page or task title as link text | `- Notion: [Auth refactor spec](https://notion.so/...)` |
| **Jira** | `- Jira: [text](url)` — use issue key (and optional short title) as link text | `- Jira: [PROJ-456](https://company.atlassian.net/browse/PROJ-456)` |
| **Linear** | `- Linear: [issue-id](url)` | `- Linear: [ENG-123](https://linear.app/team/issue/ENG-123)` |

- **Notion** and **Jira** must always use markdown links `[text](url)` — never a bare URL.

**Descriptive (non-default):** 1–2 paragraphs of prose covering summary, motivation, and changes. Still include PR title. Append a **Task** section at the end only if a link was provided.

### Step 4 — Present output

Return all artifacts in **separate fenced code blocks** ready to copy-paste:

1. `Branch`
2. `Commit`
3. `PR` (title on first line, blank line, then description body)

Prefix with a one-line note **only** for `/git-pr-defaults` (e.g. "Se usaron los valores por defecto."). Do **not** warn about missing staging — unstaged and untracked files are in scope by design.

**Do not** run `git commit`, `git checkout -b`, or `gh pr create` unless the user explicitly asks.

## Examples

### User: `/git-pr-defaults`

Agent runs git commands, skips questions, outputs immediately:

```
Branch
feat/add-user-profile-endpoint

Commit
feat(api): add GET /users/:id/profile

PR
feat(api): add user profile endpoint

## Summary
...
```

### User: `/git-pr`

Agent runs git commands, then starts the interview with **AskQuestion** (one question at a time):

1. AskQuestion → language (English / Spanish)
2. AskQuestion → PR format (Structured / Descriptive)
3. AskQuestion → commit style (Short / Detailed)
4. AskQuestion → extra context (No / Yes, I'll provide it) → if Yes, one chat turn for free text
5. AskQuestion → task link (No / Yes, I'll provide it) → if Yes, one chat turn for URL

Agent **stops after each question** — no Branch/Commit/PR until the interview finishes.

### User completes `/git-pr` interview

User picks Spanish, structured, detailed; provides context "mobile team needs smaller payload" and a Linear link.

Agent generates: structured PR in Spanish, detailed commit with body, branch + title aligned with changes.

## Boundaries

- Only generates text artifacts; does not mutate git state or open PRs.
- Does not replace code review — file lists are derived from git status/diff.
- If the working tree is clean (no staged, unstaged, or untracked changes), say so and ask what changes to base the output on.
