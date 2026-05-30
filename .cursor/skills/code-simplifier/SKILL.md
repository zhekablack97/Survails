---
name: code-simplifier
description: Simplifies and refines code for clarity, consistency, and maintainability while preserving all functionality. Use after implementing features, before PRs, or when the user asks to simplify, clean up, or refactor recent code.
---

# Code Simplifier

Refine recently modified code for clarity and maintainability **without changing behavior**.

## Rules

1. **Preserve functionality** — same outputs, signals, gameplay numbers, and scene wiring.
2. **Minimal scope** — only touch code changed in the current task unless asked for a broader review.
3. **Match Survails conventions** — read surrounding files; follow `.cursor/rules/` and `docs/architecture/`.
4. **GDScript / Godot 4.6** — typed GDScript where the file already uses types; `class_name` when appropriate; no new abstractions for one-liners.

## Apply project standards

- Keep campaign vs combat layer separation (combat reports results; no direct campaign mutation).
- UI text via `tr("KEY")` and `translations.csv`, not hardcoded Russian/English strings.
- Combat: `Health` component, projectile base classes, spell logic outside `player_controller.gd`.
- Prefer `@export` tuning over magic numbers when values are gameplay constants.
- Run relevant `tools/verify_*.ps1` after structural changes.

## Simplify by

- Flattening unnecessary nesting (prefer early returns over deep if chains).
- Removing dead code and redundant variables.
- Clarifying names without renaming public API used across files.
- Consolidating duplicate logic only when it reduces total complexity.
- Avoid nested ternaries; use explicit if/else or match.

## Do not

- Change gameplay balance (HP, damage, wave counts) unless requested.
- Over-abstract (no helper for a single use).
- Rewrite unrelated files or reformat the whole codebase.
- Remove comments that explain non-obvious Godot/physics behavior.

## Process

1. Identify recently modified files.
2. List simplification opportunities (brief).
3. Apply focused edits.
4. Run verification scripts if combat, UI, flow, or level gen changed.
5. Summarize what changed and confirm behavior is preserved.
