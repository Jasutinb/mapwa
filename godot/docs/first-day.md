# First complete day in Godot

Implemented 2026-09-14 following the user's request to proceed with the first
playable home-to-campus day. This uses a study activity; scheduled classes and
the wider academic system remain later migration work.

## Player loop

Start at home, talk to Mom for ₱250, collect the notebook and bedroom Student ID,
take the ₱20 bus to Intramuros, explore the district, walk to campus for free,
pass the Muralla gate, study in the Main Building
lounge for 10 energy/10 academic XP, travel
home, and confirm sleep. Sleep advances the day, restores energy to 100, and
enables another allowance. Notebook, money, and XP survive travel and sleep.
Bus rides grant 5 commuting XP; sleep grants 10 health XP, matching the Pygame
constants. Repeated allowance/pickup interactions cannot duplicate those rewards.

The notebook prerequisite is a small new interaction for this day loop, not a
claim of exact Pygame item parity. It is automatically used at the study desk;
inventory slots and item actions are now implemented; consumables remain pending.
The current study action
awards its result immediately; the timed study animation remains future work.
The [Intramuros migration](intramuros.md) restores a separate explorable district
between home and campus. Bus rides connect home and the town stop; walking
connects the district and campus without another fare or commuting reward.
A free walking return in both town and outside the campus gate prevents insufficient fare from
stranding a student. These choices preserve a complete, repeatable day while the
remaining locations and systems are migrated.

The subsequent [admission implementation](campus-admission.md) places bus arrival
outside the gate. Students without ID can reach admin reception from the street
and get a free pass valid until sleep. Admin ID check-in grants +5 academic XP
once. Studying requires ID/day-pass permission, including use from inventory.

E and touch ACT share interaction, continuation, and sleep confirmation. Esc
and the touch BACK button dismiss dialogue or cancel sleep. Sleep never advances
the day merely by opening or cancelling its confirmation. Movement is locked
during dialogue and released when it closes.

## Ownership and authoring

- `day_game.tscn` is the default entry point. Its script owns a fresh `DaySession`
  per game, connects the level's action signals, and replaces levels on travel.
- `day_session.gd` is a `RefCounted` object with no scene-tree or file dependency.
  It owns the first-day rules and progress; there is no global session/autoload.
- Home, Intramuros, and campus use the existing student/input/HUD composition. Their worlds
  share a small `exploration_world.gd` contract for spawn and observation text.
- `day_action.gd` adds an Inspector-editable action identifier to an interaction
  target. Effects are handled by the game/session rather than prop-specific money
  or inventory copies. Existing exploration interactions remain text-based.
- `campus_activities.tscn` is an authored layer added by the day game to
  `campus_level.tscn`. `campus.tscn` runs the same game script with its starting
  location set to campus: F6 begins outside the gate with admission and inventory.
  Isolated geometry checks use the reusable level rather than the play entry point.
- `intramuros.tscn` starts the same game session at the town bus stop. Its reusable
  `intramuros_level.tscn` composes the district, student, and HUD; the town world
  provides bus and campus-side spawn markers for direction-aware return travel.
- `build_day_spaces.py` generates ordinary editable home, activity, and admission
  scenes using the existing campus authoring helpers. Regeneration replaces those files;
  it does not rewrite the courtyard or Main Building.
- Mom reuses the existing Godot campus character geometry with a blouse color
  and name variation. The home, furniture, and characters remain blockout art.

This follows the project's [best-practices review](best-practices-review.md):
authored scenes, explicit wiring, and session ownership independent of a level's
lifetime. AGENTS.md now links to that review and marks its older observations as
historical. Saving and the Notion workflow remain paused.

## Verification

The desktop and touch day suites start independent game sessions and inject
actual keyboard/touch events at interaction targets. They cover the complete
loop, duplicate reward prevention, insufficient fare/notebook/energy, exact fare,
free return travel, cancellation, and fresh-run state. Route tests separately
walk through the home doorways and from bus arrival to the lounge desk.

The launcher includes all day suites in `./run-godot.ps1 -Check`. Its process
tests must also pass because the suite list changed. Render captures from
`tools/capture_day.gd` inspect the home and touch dialogue/HUD at 1280×720;
they do not establish browser-export or physical-phone readiness.

Results on 2026-09-14:

- `./run-godot.ps1 -Check`: 114 checks passed across nine process-isolated suites.
- `./godot/tests/launcher_test.ps1`: all five process-boundary checks passed.
- `ruff check godot/tools/build_day_spaces.py`: passed.
- Inspected the rendered home, sleep confirmation, and study HUD captures. Moved
  the study desk deeper into the lounge to retain camera clearance, and placed
  campus arrival on the clear route past Research. Both walking paths pass.
- Godot reported the sandbox's already-allowlisted certificate-store/log-file
  warnings. No gameplay/script errors remained; the launcher returned success.

The available workspace virtualenv Python could not launch under the sandbox,
so the standard-library scene generator ran with the bundled Python runtime.
No Pygame gameplay code or release configuration changed. Browser exports,
physical-phone checks, save/load, and production publishing were not performed.
