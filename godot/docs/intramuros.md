# Wider Intramuros migration

Implemented: 2026-10-03. Godot now has a separate walkable district between
home and the campus entrance. Saving and Notion ticket implementation remain paused.

## Migration scope

The old Pygame `Game.create_intramuros()` supplies stone paving, top/bottom
walls, a Manila Cathedral placeholder, a bus stop, and a connection to the
school entrance. The Godot district preserves these functions and expands
their presentation into an 84-by-84-unit space with a plaza, fountain, trees,
benches, cathedral exterior, heritage facade rows, boundary walls, and a
walkable wall promenade. Optional cathedral, bench, and wall interactions
provide short dialogue without quests, required completion order, or XP rewards.

This is a compact game adaptation inspired by the existing room. It does not
reproduce the whole real Intramuros street network, establish geographic
accuracy, or claim that the campus and cathedral are adjacent in real life.
Landmark and heritage buildings remain exterior shells. Shop services,
additional city interiors, and finished environment art are separate work.
The previously approved campus footprint remains intact.

## Player route

```mermaid
flowchart LR
    Home[Home] -->|Bus: 20 pesos| Town[Intramuros bus stop]
    Town --> Explore[Plaza, cathedral, lanes, and wall walk]
    Explore -->|Walk to campus: E / ACT, free| Gate[Street outside Muralla gate]
    Gate -->|ID or today's pass| Campus[Campus exploration]
    Gate -->|Walk to Intramuros: E / ACT, free| Approach[Town campus approach]
    Approach --> Town
    Town -->|Bus: 20 pesos| Home
    Town -->|Walk home: free| Home
    Gate -->|Walk home: free| Home
```

The home bus arrives at the town stop. Follow the southern street to the campus
approach arch and use E/ACT on Walk to campus. Arrival remains outside the
admission gate; a town visit grants neither ID nor a temporary pass. The guard
and street-side admin reception work as before. On return, Walk to Intramuros
outside Muralla places the player at the town's campus-side approach rather than
at the bus stop. Walk back through town for the home bus or explore some more.

Paid bus trips connect only home and Intramuros: each successful trip charges
₱20 and grants 5 commuting XP. The campus bus marker is now a free walking
connection to town. Town/campus walks cost no money or energy and grant no XP.
Both places retain a free return home, so a student without ID or fare can
always leave. Failed or invalid transitions must not partially change progress.

Inventory, money, XP, energy, and current-day passes survive all three locations.
Sleep still happens only at home and expires the pass. Notebook use in town
explains the campus requirement without spending energy or awarding study XP.
The backpack and dialogue retain desktop/touch parity and modal input isolation.

## Scene ownership and authoring

- `intramuros.tscn`: F6 play entry, using the same `day_game.gd` session owner
  with `starting_location = "intramuros"`. It starts fresh without money or ID.
- `intramuros_level.tscn`: reusable world, student, and HUD composition.
- `intramuros_world.tscn`: editable district geometry, lighting, props, route
  markers, optional interactions, and the bus/campus-side spawn markers.
- `intramuros.gd`: location observations through the existing world contract.
- `DaySession.travel()`: paid home/town transitions; `walk_to()`: free town/campus
  transitions. Neither duplicates inventory or permission state in the level.
- `DayGame`: selects the level and the appropriate return spawn, wires the
  existing E/ACT actions and inventory, and clears held input on transitions.

Run `build_intramuros.py` to regenerate the authored town world. Geometry is
saved as ordinary nodes rather than generated while the game runs. Paving seams
are visual only; one ground collider and a smooth ramp avoid snagging the player
on individual stones or stair treads. The ramp meets the promenade without
requiring jumping. The bus model and sign sit clear of the travel paths.

For normal play use `./run-godot.ps1` or F5. For a direct town visit use F6 on
`intramuros.tscn`. Edit the actual world in `intramuros_world.tscn`; the reusable
level alone does not provide the complete day/session loop.

## Verification

The focused suites have named independent scenarios and fresh scene/session/input
fixtures, following [unit-testing.md](unit-testing.md):

- `test_intramuros_model.gd`: fare boundaries, rejected and repeated transitions,
  the restored transport graph, retained credentials/progress, and denial of
  campus study/admin or home sleep effects while in town.
- `test_intramuros_pc.gd` and `test_intramuros_touch.gd`: actual bus arrival,
  physical walking across town to campus and back to the bus, gate rejection
  without credentials, pass retention, broke/free return, notebook use, plaza
  dialogue, walking up/down the wall ramp, landmark/boundary collision, fall
  recovery, and backpack movement isolation.
- Existing complete-day, route, inventory, admission, and campus-entry suites now
  follow the town connection instead of assuming a direct home-to-campus bus.

Run all gameplay suites with `./run-godot.ps1 -Check`; the launcher includes the
three new suites. Use `./godot/tests/launcher_test.ps1` for launcher completion,
error, and exit-code handling. Rendered views are captured separately with:

```powershell
& '.tools/godot/Godot_v4.7.2-stable_win64_console.exe' --path godot --script res://tools/capture_intramuros.gd
```

Captures are written to ignored `godot/build/`: `intramuros-third-person.png`,
`intramuros-touch.png`, `intramuros-overview.png`, and `intramuros-wall-walk.png`.
Browser export and actual phone input/performance still need separate validation.

Verified on 2026-10-03: all 299 gameplay checks across eighteen suites and all
five launcher checks passed. Both scene generators passed Ruff. Rendered district,
player-camera, touch-dialogue, and wall views were inspected separately from
the headless checks. The walking scenarios exposed obstructions near the bus;
the sign and free-return marker were moved to keep those routes clear.
After the final wall interaction placement adjustment, the six focused
wall/collision checks passed again on each input path. Temporary verification
scripts were removed.
