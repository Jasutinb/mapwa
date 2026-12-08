# Godot inventory

Implemented: 2026-10-01. The backpack is owned by the current game session.

## Player behavior

- Pick up your Student ID from the bedroom bedside table with E/ACT. Its card
  and interaction disappear after successful pickup and stay gone when returning
  home or sleeping during this run. A fresh app run restores it.
- Keep the notebook pickup at the living-room desk for the existing study loop.
- Open the five-slot backpack with I or BAG. Select with 1–5, arrows, mouse, or
  touch. Read the description and use the selected item's action.
- Inspect the ID without consuming it. Study with the notebook on campus using
  the existing location, energy and XP rules. At home or in Intramuros, notebook use explains
  its campus requirement. Empty slots disable the action.
- Close with I/Esc or the Close button. Movement, jumping, world interactions
  and camera orbit are suspended while browsing; gravity continues to settle
  the player. Closing clears held controls so they do not leak into exploration.
- Dialogues and sleep confirmation retain their input until dismissed; opening
  the backpack cannot interrupt or confirm sleep.
- Full inventory rejects a pickup with feedback and leaves its world item in
  place. Unique items cannot duplicate. There is no player-facing discard action.

## Ownership and scene organization

`scripts/inventory.gd` owns five ordered slots and definitions. Each game gets
its own instance through `DaySession`. Add/remove operations notify presentation;
returned item lists and definitions are copies. Removal preserves other slot
positions and subsequent additions fill vacancies.

`scenes/inventory_panel.tscn` is an authored, reusable UI with five buttons,
description, feedback, and action/close buttons. Its script owns selection and
emits requests. `day_game.gd` explicitly connects it to input and session effects
when creating a home/Intramuros/campus level. The panel is recreated with the level; carried
items survive in the game-owned session. No inventory autoload is introduced.

`exploration_input.gd` maps desktop and touch actions and routes modal input to
the panel. `campus.gd` stops polling world interactions while the backpack is
open. The HUD summarizes carried items. The home scene generator includes the
bedroom card, so regeneration retains this pickup.

## Verification

Verified on 2026-10-01: all 165 gameplay checks across twelve suites and all five
launcher checks passed. Desktop and touch inventory captures were rendered in
Godot and inspected for selection, descriptions, action buttons, and layout.

Focused suites use independent scenario functions and fresh fixtures:

- `test_inventory_model.gd`: capacity, unknown/duplicate rejection, slot removal
  and reuse, and isolation of session ownership and returned data.
- `test_inventory_pc.gd`: bedroom pickup, keyboard/mouse navigation and use,
  modal input, full-bag rejection, dialogue isolation, and travel/sleep retention.
- `test_inventory_touch.gd`: matching pickup, slot/action/close taps, input
  isolation, full-bag rejection, dialogue isolation, and travel/sleep retention.

Run `./run-godot.ps1 -Check` for all gameplay checks and
`./godot/tests/launcher_test.ps1` for process-boundary checks. Render UI previews
using Godot with `--path godot --script res://tools/capture_inventory.gd`, without
`--headless`. Images are written to ignored `godot/build/`.

## Remaining migration work

The catalog includes wallet, laptop, calculator, and charger definitions, but
their world pickups and related campus activities remain to be migrated.
Purchases and consumables/food effects remain in the migration inventory.
The ID now grants campus admission; the guard/admin temporary-pass flow is
covered in [admission notes](campus-admission.md). A pass is a day permission,
so a full backpack does not prevent issuance. Save/load remains paused;
progress lasts for this app run.
Browser exports and physical-phone input/performance need separate validation.
