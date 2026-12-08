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

## Export and deploy

Export a single-threaded Web build to `godot/build/web/` and package `godot/build/mapwa-web.zip`:

```powershell
./run-godot.ps1 -ExportWeb
```

Export and push the Web archive to itch.io (`jbautista/mapwa:web`, requires `butler` and authentication):

```powershell
./run-deploy.ps1
```

The GitHub Actions workflow in `.github/workflows/ci-cd.yml` runs launcher and Godot
integration checks on PRs and `master` pushes, exports and uploads `mapwa-web.zip`,
and deploys `master` builds to itch.io via `BUTLER_API_KEY`.

## Project structure

- `godot/` — Godot 4 project (`scenes/`, `scripts/`, `tests/`, `tools/`, `docs/`, `export_presets.cfg`).
- `run-godot.ps1` — Windows launcher for playing, opening the editor, running checks, and exporting Web builds.
- `run-deploy.ps1` — Exports and pushes the Web archive to itch.io via `butler`.
- `.github/workflows/ci-cd.yml` — Linux (`ubuntu-latest`) CI/CD pipeline for checks, Web export, and itch.io deployment.

## Contribution workflow

The Notion ticket implementation workflow is paused until explicitly resumed.
Current work follows:

`Conversation request and agreed scope → implementation → relevant tests → review and CI/CD when applicable`

Keep relevant plans and verification notes in project documentation or PRs.
See [AGENTS.md](AGENTS.md) for the authoritative development, design,
control-parity, testing, and workflow rules.
