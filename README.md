# Mapwa

Mapwa is a third-person 3D student-life game built with Godot 4.7.2 (GDScript,
Compatibility renderer) centered on freely exploring home, Intramuros, and the
Mapúa campus.

Start at home with a playable day: collect Mom's daily allowance, pick up your
notebook, Student ID, and bedroom equipment, take the bus to Intramuros, walk
through the plaza and heritage streets to campus, pass the admission gate, study
or join Classroom 101's daily lesson, return home, and sleep to advance the day.

See [godot/README.md](godot/README.md) for full controls, scene editing, and
authoring details, and [godot/docs/migration-status.md](godot/docs/migration-status.md)
for implemented features and remaining gameplay/release milestones.

## Run locally

From the repository root on Windows:

```powershell
./run-godot.ps1
```

Open the project in the Godot editor:

```powershell
./run-godot.ps1 -Editor
```

Run the headless gameplay/input integration checks:

```powershell
./run-godot.ps1 -Check
```

Run the launcher process-boundary checks:

```powershell
./godot/tests/launcher_test.ps1
```

## Project structure

- `godot/` — Godot 4 project (`scenes/`, `scripts/`, `tests/`, `tools/`, `docs/`).
- `run-godot.ps1` — Windows launcher for playing, opening the editor, and running checks.

## Contribution workflow

The Notion ticket implementation workflow is paused until explicitly resumed.
Current work follows:

`Conversation request and agreed scope → implementation → relevant tests → review and CI/CD when applicable`

Keep relevant plans and verification notes in project documentation or PRs.
See [AGENTS.md](AGENTS.md) for the authoritative development, design,
control-parity, testing, and workflow rules.
