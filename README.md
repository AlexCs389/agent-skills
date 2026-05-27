# agent-skills

Repositorio personal de [Agent Skills](https://agentskills.io): instrucciones reutilizables que extienden las capacidades de agentes de IA (Cursor, Claude Code, Codex, Gemini CLI, etc.).

**Repositorio:** [github.com/AlexCs389/agent-skills](https://github.com/AlexCs389/agent-skills)

## Requisitos

- [Node.js](https://nodejs.org/) (para `npx skills`)

## Quick Start

```bash
# Listar skills disponibles
./scripts/list.sh

# Instalar interactivamente (elige skills y agentes)
./scripts/install.sh

# Instalar un skill específico
./scripts/install.sh --skill example -y

# Instalar todos los skills
./scripts/install.sh --all -y
```

## Skills disponibles

| Skill | Descripción | Comando |
|-------|-------------|---------|
| `example` | Skill mínimo para validar instalación | — |
| `git` | Genera branch, commit (Conventional Commits) y descripción de PR | `/git-pr`, `/git-pr-defaults` |

Ejecuta `./scripts/list.sh` para ver la lista actualizada con descripciones completas.

### git

Genera **branch**, **mensaje de commit** y **PR** (título + descripción en Markdown) a partir de `git status` y `git diff`.

```bash
# Instalar
npx skills add AlexCs389/agent-skills --skill git -g -y
# o localmente
./scripts/install.sh --skill git -y
```

**Uso:** dos comandos según lo que necesites:

| Comando | Comportamiento |
|---------|----------------|
| `/git-pr` | **Interactivo** — cuestionario iterativo (como Plan mode): una pregunta a la vez con UI de opciones; genera al terminar |
| `/git-pr-defaults` | **Rápido** — genera al instante con defaults (inglés, PR estructurado, commit corto, sin Task) |

Alias de defaults: `/git-pr defaults`

**Genera:**

1. Nombre de branch (`feat/my-feature`)
2. Mensaje de commit (Conventional Commits)
3. Título y descripción del PR (Summary, Motivation, Changes, Task)

## Instalación selectiva

Puedes instalar solo los skills que necesites:

```bash
# Un skill
./scripts/install.sh --skill git -y

# Varios skills
./scripts/install.sh --skill git --skill example -y

# Todos
./scripts/install.sh --all -y
```

## Crear un skill nuevo

```bash
# Opción A: scaffolding automático
./scripts/new-skill.sh mi-skill

# Opción B: copiar la plantilla
cp -r skills/_template skills/mi-skill
# Editar skills/mi-skill/SKILL.md
```

Después de crear o editar un skill, instálalo para probarlo:

```bash
./scripts/install.sh --skill mi-skill -y
npx skills list -g
```

## Compartir con compañeros

Tus compañeros pueden instalar skills sin clonar el repo:

```bash
npx skills add AlexCs389/agent-skills --skill git -g -y
```

O clonando el repo:

```bash
git clone git@github.com:AlexCs389/agent-skills.git
cd agent-skills
./scripts/install.sh --skill example -y
```

## Actualizar skills instalados

```bash
npx skills update -g -y

# Un skill específico
npx skills update example -g -y
```

## Rutas de instalación global por agente

La CLI `npx skills` instala en la ruta correcta de cada agente:

| Agente | Ruta global |
|--------|-------------|
| Cursor | `~/.cursor/skills/` |
| Claude Code | `~/.claude/skills/` |
| Codex | `~/.codex/skills/` |
| Cline / Warp | `~/.agents/skills/` |
| Gemini CLI | `~/.gemini/skills/` |
| OpenCode | `~/.config/opencode/skills/` |

## Estructura del repositorio

```
skills/                  # Fuente canónica de skills
  _template/             # Plantilla (no se instala)
  example/               # Skill de ejemplo
  git/                   # Branch, commit y PR generator
scripts/
  install.sh             # Instalador global
  list.sh                # Lista skills disponibles
  new-skill.sh           # Crea un skill nuevo
AGENTS.md                # Guía para agentes de IA
```

## Referencias

- [Agent Skills Specification](https://agentskills.io)
- [Skills CLI (npx skills)](https://github.com/vercel-labs/skills)
- [Skills Directory](https://skills.sh)
