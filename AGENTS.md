# Development Guide for mapwa

This document provides project-specific information for developers working on the **mapwa** Student RPG.

## Godot app

Mapwa is a third-person 3D Godot game in `godot/` using GDScript and Compatibility
rendering for desktop and web. Refer to it as the Godot app or Godot game, not a
prototype. Track remaining migration/feature work in `godot/docs/migration-status.md`.
Run `./run-godot.ps1`, open the editor with `./run-godot.ps1 -Editor`, and run
Godot gameplay/input checks with `./run-godot.ps1 -Check`. See `godot/README.md`.

### Controls and touch parity

Every player-facing desktop control must have a corresponding touch control.
Implement desktop/touch parity in `godot/scripts/exploration_input.gd` and test
both paths in `godot/tests/test_movement_pc.gd` and the other focused desktop and
touch test suites in `godot/tests/`.

### Player-facing wording

Keep wordings on any part of the game simple and easy to comprehend. Do not
bombard the users with useless words.

### Godot design guidance

Use [the Godot best-practices review](godot/docs/best-practices-review.md) as
project design context. Its original code observations are historical; consult
the current scenes and scripts before applying a recommendation. Prefer authored
reusable scenes, explicit dependency wiring, and narrowly owned session state.
The review links to the official Godot best-practices guide; verify version-specific
APIs against documentation matching the project's engine when needed.

### Godot testing conventions

Follow `godot/docs/unit-testing.md` for gameplay-test work. Its linked engine
guide covers Godot's own C++/language tests; Mapwa uses project integration checks
through `./run-godot.ps1 -Check`, without compiling the engine or using doctest.
Test observable behavior, cover matching desktop/touch paths, start independent
scenarios with fresh scene and input state, and advance physics frames for
physics assertions. Failures and incomplete runs must return a nonzero exit code.
When editing the launcher, run `./godot/tests/launcher_test.ps1` to verify success,
failure-code propagation, engine errors, and incomplete-run rejection.
Keep browser-export, visual, and physical-phone checks separate from headless
gameplay validation.

## Code Style

- **Clean Code**: Write readable, maintainable, and well-structured code.
- **KISS & YAGNI**: Keep designs and implementations simple; build only what is needed for the current requirement and avoid speculative abstractions or unused hooks.
- **DRY Principle**: Avoid code duplication through reusable scenes, classes, and helpers.
- **Naming**: Use `snake_case` for functions, variables, and files; `PascalCase` for classes and scene nodes; `UPPER_SNAKE_CASE` for constants.

## Project Structure

- `godot/scenes/`: Authored 3D world, character, prop, and UI scenes.
- `godot/scripts/`: GDScript gameplay, session, input, and HUD scripts.
- `godot/tests/`: Isolated desktop, touch, model, route, and composition test suites.
- `godot/tools/`: Stdlib Python scene-generation scripts and Godot capture scripts.
- `godot/docs/`: Architecture, feature, testing, and migration documentation.
- `run-godot.ps1`: Windows launcher for play, editor, and automated checks.

## Current Development Workflow

The Notion ticket implementation workflow is paused until the user explicitly
asks to resume it. Do not automatically fetch, implement, or update Notion
tickets as part of development while this pause is active.

Use the user's requests and agreed scope in the conversation to guide current
work. Record relevant plans and verification notes in project documentation or
PRs, run appropriate tests, and follow review and CI/CD checks when applicable.
Development does not require a Notion ticket.

### Atomic Commits

- Practice **atomic commits**: each commit should represent a single,
  self-contained logical change (e.g., one feature increment, bug fix, refactor,
  CI update, or documentation change).
- Keep unrelated edits in separate commits so changes are easy to review,
  bisect, and revert independently.
- Ensure every commit leaves the project in a clean, working state and uses a
  clear, concise commit message explaining the change.
