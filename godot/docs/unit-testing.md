# Godot unit testing and its application to Mapwa

Reviewed: 2026-09-06.

## Official guide summary

This page documents Godot engine development: C++ tests use doctest, and the
GDScript integration runner checks the language implementation. That runner is
not intended for testing a game's scripts. Engine tests require an editor build
with testing enabled; Linux, macOS, and Windows are supported. Export templates
are outside this test target. [Source](https://docs.godotengine.org/en/stable/engine_details/architecture/unit_testing.html)

### Build and run engine tests

Run from a configured Godot engine source checkout:

```sh
scons tests=yes
./bin/<godot_binary> --test
./bin/<godot_binary> --test --help
```

`dev_mode=yes` also enables tests. Doctest supports suite, case, and source-file
filters, exclusion filters, successful-assertion output, and alternate reporters.
[Running tests](https://docs.godotengine.org/en/stable/engine_details/architecture/unit_testing.html#running-tests)

### Writing engine tests

- Name test files with `test_`; include `tests/test_macros.h` and `TEST_FORCE_LINK()`.
- Use `TEST_CASE` for cases and `SUBCASE` for variations; each subcase reruns setup.
- `REQUIRE` stops a failing case; `CHECK` continues; `WARN` only reports.
- Special tags configure scene-tree, editor, audio, or navigation infrastructure.
- Signal helpers inspect emissions and arguments.
- Exercise failure paths; restore error logging after temporary suppression.
- Review generated GDScript expected-output files before accepting them.

[Writing tests and integration testing](https://docs.godotengine.org/en/stable/engine_details/architecture/unit_testing.html#writing-tests)

## Mapwa's current gameplay-test workflow

The following describes this repository, rather than additional instructions from
the engine guide.

From Mapwa's repository root on Windows:

```powershell
./run-godot.ps1 -Check
```

The launcher imports the project headlessly and then runs its own GDScript test
script. It does not build Godot's source or invoke doctest.
[Launcher](</C:/Users/My PC/PycharmProjects/mapwa/run-godot.ps1>)

The gameplay runner extends `SceneTree`, provides a check helper, advances physics
frames, and injects keyboard and touch events. These are project integration
checks, separate from the engine's GDScript language regression suite.
[Gameplay tests](</C:/Users/My PC/PycharmProjects/mapwa/godot/tests/test_interactions.gd>)

The gameplay suite is divided by responsibility:

- `test_movement_pc.gd` — desktop movement, sprint, jump, and camera input.
- `test_movement_touch.gd` — touch movement, multitouch camera input, and focus recovery.
- `test_world_traversal.gd` — collision, lounge and rooftop traversal, recovery, and authored placement.
- `test_campus_routes.gd` — Muralla entry, forecourt, both gym passages, touch access
  to Chapel walk, Research collision, and physical clearance for Mila and spawn.
- `test_interactions.gd` — Mila, bench, noticeboard, and rooftop interactions across PC and touch.
- `test_scene_composition.gd` — scene lifecycle, Inspector overrides, input reconnection, and HUD setup.
- `test_day_pc.gd` and `test_day_touch.gd` — complete-day gameplay, invalid
  actions, sleep confirmation/cancellation, and progress across travel.
- `test_day_routes.gd` — physical home doorways and campus arrival-to-study routes
  on both input paths.
- `test_inventory_model.gd` — slot capacity, duplicates, removal, and ownership isolation.
- `test_inventory_pc.gd` and `test_inventory_touch.gd` — pickup, selection/use,
  modal controls, dialogue isolation, and retention across travel and sleep.
- `support/inventory_test_base.gd` — fresh inventory scenarios shared by the two
  input suites; each scenario recreates the game and input state.
- `test_admission_pc.gd` and `test_admission_touch.gd` — guard, physical gate/fence,
  admin route, day passes, expiry, and one-time check-in rewards.
- `test_campus_entry_points.gd` — default-game gate rejection and direct campus
  play with outside spawn, guard/admin, inventory, and free return on both inputs.
- `test_intramuros_model.gd` — paid/free travel topology, invalid destinations,
  retained progress, and rejection of campus/home effects in town.
- `test_intramuros_pc.gd` and `test_intramuros_touch.gd` — town arrival, walking
  to campus/back to the bus, gate denial, free return, plaza interactions, wall
  ramp, collision, fall recovery, and inventory input isolation.
- `support/intramuros_test_base.gd` — independent town fixtures and scenarios
  shared by the two input suites.
- `test_classroom_model.gd` — free portal topology, admission, daily attendance,
  rejected effects, sleep reset, and notebook study in the classroom.
- `test_classroom_pc.gd` and `test_classroom_touch.gd` — physical lounge doorway,
  classroom aisle/return routes, professor lesson, furniture and wall collision,
  fall recovery, and direct-start admission protection.
- `test_equipment_model.gd` — capacity-safe pickup/storage, battery, daily
  practice limits, charger requirements, budgets, and isolated ownership.
- `test_equipment_pc.gd` and `test_equipment_touch.gd` — physical bedroom/shelf
  route, four pickups/actions, full-bag recovery, home storage, credentials,
  admission/town rejection, and retained equipment across travel/sleep.
- `test_pause_pc.gd` and `test_pause_touch.gd` — frozen airborne physics and
  timers, input cleanup, modal precedence, help pages, mouse/touch buttons,
  travel reconnection, and replacement of a paused game.
- `support/classroom_test_base.gd`, `support/equipment_test_base.gd`, and
  `support/pause_test_base.gd` — fresh behavioral scenarios shared by their
  corresponding input suites.
- `support/admission_test_base.gd` — fresh fixtures and physical walking scenarios
  shared by the two admission suites.
- `support/day_test_base.gd` — fresh day/session fixtures and shared behavioral
  scenarios driven by the two input paths.
- `support/exploration_test_base.gd` — shared fixture and assertion seam; it is not a gameplay suite.

## Recommendations for Mapwa

These are project recommendations, not requirements imposed by the linked page:

1. Keep tests focused on observable behavior: movement, collision, camera response,
   scene setup, and recovery from invalid states.
2. Check both desktop and touch paths whenever a player control changes.
3. Reset input and scene state between scenarios so earlier actions cannot alter
   later results.
4. Use physics-frame progression for physics assertions instead of arbitrary
   real-time delays.
5. Preserve nonzero failure exit codes so automated checks can reject regressions.
6. Validate browser exports and actual phone controls separately; a headless
   gameplay run cannot establish visual quality or device performance.

No testing framework was installed and no tests were executed while creating
this document. It records the documentation and repository workflow inspected
on the review date; the upstream `stable` page may change over time.

## Incorporated into Mapwa (2026-09-06)

The guidance is now referenced by `AGENTS.md` and the Godot README. Focused
gameplay suites recreate the campus, student, and HUD through the shared
`tests/support/exploration_test_base.gd` fixture, flush pending input, and release
the previous fixture's input state. Each suite runs in its own Godot process.
Physics assertions still advance physics frames, and existing desktop/touch
coverage is retained.

The launcher checks import errors and the test process exit status. It also
requires an explicit successful completion marker with a nonzero check count;
a process-frame cap bounds runs whose test coroutine stops unexpectedly.

Verification after incorporation:

- `./run-godot.ps1 -Check`: 40 gameplay integration checks across five isolated suites.
- `./godot/tests/launcher_test.ps1`: 5 process-boundary checks passed. These drive
  the real launcher with simulated engine output/status, including failure cases.

These results do not certify browser exports or physical-phone behavior.

## Campus blockout verification (2026-09-07)

- `./run-godot.ps1 -Check`: 49 checks passed across six process-isolated suites.
- `./godot/tests/launcher_test.ps1`: all 5 launcher checks passed.
- World traversal, campus routes, and interactions now have named scenario
  functions; each function creates a fresh fixture. Their `run()` functions only
  orchestrate these scenarios and finish the suite.
- Campus routes advance physics while injecting actual keyboard/touch events.
  Mila and spawn clearance use a standing capsule against world collision rather
  than only measuring distance from a tree origin.
- A wall-obstruction case verifies that an in-range noticeboard cannot be used
  from the other side of the Main Building wall.
- Separate rendered captures verify the footprint and player-camera view; these
  are visual evidence, not assertions that the finished campus matches a survey.

## Complete-day verification (2026-09-14)

- `./run-godot.ps1 -Check`: 114 checks passed across nine process-isolated suites.
- `./godot/tests/launcher_test.ps1`: all five launcher checks passed.
- Desktop/touch day suites cover progress across travel, daily reward limits,
  notebook pickup, study energy/XP, sleep confirmation/cancellation, invalid
  actions, and a free return route when bus money runs out.
- Physical walking scenarios cover home doorways and the route from campus bus
  arrival to the study desk with both input paths.
- See [first-day notes](first-day.md) for architecture, rendered verification,
  and the separate browser/phone/persistence work still pending.

## Inventory verification (2026-10-01)

- `./run-godot.ps1 -Check`: 165 checks passed across twelve process-isolated suites.
- `./godot/tests/launcher_test.ps1`: all five launcher checks passed.
- Inventory suites cover the bedroom ID, full-bag rejection without losing the
  world pickup, empty slots, item actions, keyboard/mouse/touch navigation, blocked
  movement/jump/camera input while browsing, and restored movement after closing.
- Travel, sleep, fresh-game reset, and dialogue/sleep-confirmation isolation are
  covered through fresh fixtures and actual player input events.
- Desktop and touch UI captures were rendered and inspected separately. These
  checks do not establish browser-export or physical-phone performance.

## Admission verification (2026-10-01)

- `./run-godot.ps1 -Check`: 211 checks passed across fourteen process-isolated suites.
- `./godot/tests/launcher_test.ps1`: all five launcher checks passed.
- Both input paths cover bedroom ID admission, guard denial, walking/jumping
  against the gate and perimeter, physical admin access and return to the gate,
  full-backpack pass issuance, sleep expiry, and a broke student's free return.
- Inventory study also rejects missing admission without partial energy/XP effects.
- Admin ID check-in grants +5 academic XP once; repeated requests cannot duplicate
  the reward. Existing day/route suites now carry the bedroom ID.
- Rendered guard, admin touch dialogue, and opened-gate views were inspected.
  The admin ceiling and sign were raised to improve camera clearance. Browser
  exports and physical phones remain separate verification targets.

## Campus startup regression (2026-10-01)

- `./run-godot.ps1 -Check`: 228 checks passed across fifteen process-isolated suites.
- `./godot/tests/launcher_test.ps1`: all five launcher checks passed.
- A failing direct-campus walking test reproduced admission bypass before the fix.
  The same scene now starts outside with the game session and admission wiring.
- The new entry-point suite covers keyboard/touch guard rejection, admin pass
  entry, backpack access, and free return. Isolated world tests explicitly load
  `campus_level.tscn`; player startup tests load the documented play entry point.

## Wider Intramuros verification (2026-10-03)

- `./run-godot.ps1 -Check`: 299 checks passed across eighteen process-isolated suites.
- `./godot/tests/launcher_test.ps1`: all five launcher checks passed.
- New session checks cover the restored home ↔ Intramuros bus and free town ↔
  campus walking graph, rejected transitions, and preserved credentials/progress.
- Desktop and touch suites physically walk from the town stop to campus and
  back to the bus, around the plaza fountain to the cathedral, and up/down the
  wall ramp. They also cover admission, broke return, dialogue, backpack input
  isolation, landmark/boundary collision, and fall recovery.
- Existing day, inventory, admission, and startup checks now include Intramuros
  instead of assuming a direct bus to campus. Rendered town and touch views were
  inspected separately; browser exports and physical phones remain unverified.

## Classroom, equipment, and pause verification (2026-10-04)

- `./run-godot.ps1 -Check`: **491 checks passed across 26 process-isolated suites**.
- `./godot/tests/launcher_test.ps1`: all five process-boundary checks passed.
- New classroom suites passed 20 model, 27 desktop, and 27 touch checks.
  They physically walk through the lounge portal, approach the professor along
  the central aisle, and return; also verify admission, one reward per day,
  tired-student rejection, sleep reset, collision, fall recovery, and F6 entry.
- New equipment suites passed 21 model, 27 desktop, and 27 touch checks.
  They cover physical bedroom/shelf access, visible pickups, full-bag recovery,
  home storage, daily practice/battery/charging/budget effects, returned ID,
  rejected campus/town use, travel/sleep retention, and fresh-game reset.
- New pause suites passed 21 desktop and 22 touch checks. They freeze an airborne
  player and a world timer, verify clean resumed input, modal precedence,
  keyboard/mouse/touch help and buttons, travel reconnection, and fixture reset.
- Existing 299 movement, campus, day, inventory, admission, and town checks
  passed with all three features integrated. Generator Ruff checks also passed.
- Actual Godot renders of the classroom, portal, equipment, backpack/storage,
  and pause/help pages were inspected. Menu text and buttons fit at 1280×720.
  The home camera still compresses close to the player near bedroom walls;
  interior camera comfort remains a polish target. Rendering produced sandbox
  log/certificate and shader-cache-write diagnostics; saved frames were available.
- These checks do not validate browser exports or physical phones. Lessons and
  practice currently apply effects immediately; interactive minigames and visible
  lesson animations remain future work. See [feature notes](student-features.md).
