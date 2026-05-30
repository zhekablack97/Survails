# Survails — Agent Instructions

Godot 4.6 survival-action roguelite. Read `docs/project-context.md` first for any non-trivial task.

## Installed agent tooling (this repo)

| Tool | Location | When to use |
|------|----------|-------------|
| **Superpowers skills** | `.cursor/skills/` | Planning, TDD, debugging, code review workflows |
| **Code simplifier** | `.cursor/skills/code-simplifier/` | After features — simplify recent code without behavior changes |
| **Context7 MCP** | `.cursor/mcp.json` | Godot/library API docs — use before guessing APIs |
| **Project rules** | `.cursor/rules/` | Always-on Survails architecture and conventions |

## Superpowers workflow (summary)

1. **brainstorming** — before new features
2. **writing-plans** — after design approval
3. **executing-plans** / **subagent-driven-development** — implement in small steps
4. **test-driven-development** — when adding testable logic
5. **systematic-debugging** — for bugs
6. **verification-before-completion** — before claiming done
7. **code-simplifier** — refine recent changes

Invoke applicable skills before jumping to code. User instructions in this file and `.cursor/rules/` override skill defaults.

## Context7

For Godot 4, GDScript, or third-party library APIs:

1. Use Context7 MCP to resolve library ID and fetch docs.
2. Prefer official Godot docs over training-data guesses.
3. Example library hints: Godot engine docs, Jolt physics if needed.

## Verification

After structural changes, run matching scripts in `tools/verify_*.ps1`.

After any UI text or menu change, run `tools/verify_localization_display.ps1` and add keys to `game/localization/translations.csv`.

## Language

Respond in Russian and English when communicating with the user. UI strings stay in localization keys (`translations.csv`).
