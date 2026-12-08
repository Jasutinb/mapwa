# Campus admission in Godot

Implemented 2026-10-01, following the user's request to connect bedroom ID pickup
to campus entry. Saving and Notion implementation remain paused.

## Player flow

The bus arrives in Intramuros. Walking from the district's campus approach
arrives on the street outside Muralla. A guard stands beside a gated
entrance. Carrying your Student ID opens the gate; E/ACT on the guard confirms
verification without consuming the card. Gate verification gives no XP.

Without ID, the guard explains the Admin Office route. Walk along the street to
the reception entrance, which is accessible before campus admission. Talk to
the attendant with E/ACT for a free temporary pass. The HUD displays "Pass: today"
and the gate opens. Repeated requests explain that the pass is already active.
A pass is a session permission, not a backpack item; it works with all five
inventory slots occupied.

Passes remain valid during same-day travel and expire after confirmed sleep.
The ID remains in your inventory across days. A fresh game resets both pass and
enrollment state. Students carrying ID can optionally check in at admin for the
Pygame one-time +5 academic XP enrollment reward; repeats give no extra XP.

The free routes to Intramuros and directly home are outside the gate. The paid
return bus is at the Intramuros stop. A student without admission or bus money
can always return home. Notebook study checks
admission as well as location, notebook ownership, and energy, so inventory use
cannot bypass entry requirements.

## Architecture and world adaptation

`DaySession` owns the credential rules, pass day, and one-time check-in state.
The game routes authored guard/admin actions into that session and refreshes
the HUD and admission scene after changes. Inventory changes also refresh the
current level, keeping ownership and gate permission synchronized.

All play entry points use that same game script. `day_game.tscn` starts at home;
`campus.tscn` starts a fresh visit outside Muralla with no credentials or money.
`intramuros.tscn` starts at the town bus stop and connects to the same campus gate.
The latter supports guard/admin actions, backpack controls, and free walking home.
The world/student/HUD composition is in `campus_level.tscn`, used by the game and
isolated geometry tests, rather than as the documented campus play entry point.

`campus_admission.tscn` owns the gate, perimeter railings, guard, and admin room.
Its script receives permission explicitly and updates the gate leaf/collider.
The same campus character scene is reused with role labels/actions through
`day_staff.gd`. The new room has an open doorway and ceiling clearance for the
third-person camera. `build_day_spaces.py` regenerates all admission geometry
as ordinary editable nodes. The existing campus building footprint is retained.

The reception room on the street side is a gameplay adaptation. Its location
and appearance are not asserted to match the real Mapúa admin office. The
current scene implements reception/check-in, rather than all campus office
services or the full first-day quest system.

## Verification

All 211 Godot gameplay checks across fourteen suites and all five launcher checks
passed on 2026-10-01. Guard, admin touch dialogue, and opened-gate views were
rendered and inspected separately from the headless checks.

`test_admission_pc.gd` and `test_admission_touch.gd` use named independent
scenarios through a fresh game/input fixture. They cover:

- Denial and guard guidance without ID; walking and jumping against the gate
  and perimeter; study denial without consuming energy or granting XP.
- Actual bedroom ID pickup, guard verification, and walking through the gate.
- Walking from bus arrival to the admin desk and back through the opened gate.
- Free pass issuance, HUD feedback, repeat requests, and full-backpack handling.
- Return travel, confirmed sleep/pass expiry, next-day denial, and free return
  for a student with no bus fare.
- One-time ID check-in rewards and fresh-game state.

The existing complete-day and walking-route suites now bring the bedroom ID
before campus travel. The launcher runs both new suites and rejects errors or
incomplete results. Rendered views are generated separately with
`--path godot --script res://tools/capture_admission.gd` without `--headless`;
they are written to ignored `godot/build/`. Browser/phone verification remains
separate from headless gameplay checks.

## Direct-campus entry regression (2026-10-01)

The user reported being able to enter freely. A differential walking test
reproduced a bypass in the direct `campus.tscn` launch: with no credentials,
100 forward physics frames moved from street z=31.8 to z=25.19 inside campus.
The home-to-campus game path stopped at z=28.72 outside the closed gate.
The direct scene omitted the game's admission layer and originally spawned
inside the grounds, so the previous day-game tests did not catch this path.

The campus play scene now uses the same `day_game.gd` session owner, with an
Inspector-exported starting location of campus. That script instantiates the
reusable `campus_level.tscn` and wires admission, actions, and inventory as for
normal travel. The default game still starts at home. No credentials are seeded
for direct play: the free admin pass or walking home provides access to the loop.

`test_campus_entry_points.gd` retains the failing walking scenario and independently
checks outside spawn, guard guidance, rejection without credentials, admin pass
entry, backpack controls, and free return on keyboard and touch. After the fix,
the same direct-scene walk stopped at z=28.72; all 17 focused checks passed.
The launcher includes this suite so both documented play entry points are checked.
Carrying ID or a valid pass still opens the gate automatically; guard dialogue
remains optional rather than an additional admission requirement.

Verification after the startup fix: `./run-godot.ps1 -Check` passed all 228
gameplay checks across fifteen suites; `./godot/tests/launcher_test.ps1` passed
all five launcher checks. This validates game behavior and process completion,
without adding a new browser-export or physical-phone verification claim.
