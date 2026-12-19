# Mapwa — Godot app

Mapwa's third-person 3D student-life game, with a playable home–Intramuros–campus day.
Uses GDScript and the Compatibility renderer. Use standard
Godot 4.7.2, the version used to author and check these scenes.

See [migration status](docs/migration-status.md) for the remaining work to bring
the Pygame student-life systems and production delivery into Godot.

## Play

From the repository root on Windows:

```powershell
./run-godot.ps1
```

The launcher finds the workspace's portable Godot or `godot`/`godot4` on PATH.
On another machine, [download standard Godot 4](https://godotengine.org/download/)
and use `./run-godot.ps1 -GodotPath 'C:/path/to/Godot.exe'`, or import
`godot/project.godot` in the editor and press F5 to start at home.
F6 with `campus.tscn` open starts a fresh campus visit outside the admission gate.
Visit admin for a free day pass, or walk home to pick up your bedroom ID.
F6 with `intramuros.tscn` open starts at the town bus stop with the same session,
backpack, campus connection, and free return controls.
`./run-godot.ps1 -Editor` opens the editor.

| Action | Desktop | Touch |
| --- | --- | --- |
| Move relative to camera | WASD / arrows | Left stick |
| Run | Hold Shift | Hold RUN |
| Jump | Space | JUMP |
| Orbit camera | Hold right mouse button and drag | Drag on the right side |
| Interact / continue / confirm sleep or exam | E | ACT |
| Dismiss dialogue / cancel sleep or exam | Esc | BACK (shown during dialogue) |
| Open / close backpack | I | BAG / Close |
| Select an inventory slot | 1–5, left/right arrows, or click | Tap a slot |
| Use / inspect selected item | E, Enter, or click its action | Tap its action |
| Open / close Student Planner | P / Esc | PLAN / Close |
| Switch Student Planner tabs | 1–4, left/right arrows, or click | Tap a tab |
| Pause / resume exploration | Esc / Resume | MENU / Resume |

## Play a complete day

1. Talk to Mom beside the sofa for the daily ₱250 allowance.
2. Pick up the notebook from the desk. The HUD shows it in your backpack.
   Your Student ID is on the bedroom's bedside table; pick it up with E/ACT.
3. Walk through the front door to the bus marker outside. The ₱20 trip arrives
   at the Intramuros bus stop. Explore the stone plaza, cathedral forecourt,
   heritage lanes, and the wall overlook, reached by the steps on the west side.
4. Follow the campus signs along the southern street to the approach arch.
   E/ACT on Walk to campus takes you to the street outside Muralla for free.
   Carry your ID to enter, or visit the Admin Office outside the gate for a day pass.
5. On campus, follow the path past Research to the forecourt, enter the Main
   Building lounge, and use the study desk on the left. Your notebook is used
   automatically; studying costs 10 energy and gives 10 academic XP.
   Classroom 101 is on the lounge's right side. Enter with E/ACT, walk up the
   central aisle to the professor, and join the optional daily lesson (+15
   academic XP, 5 energy). Use the rear doorway to return to the lounge.
6. Explore as long as you like, then use Walk to Intramuros outside the Muralla
   gate. You arrive on the town's campus side; walk back along the street to the
   bus stop for the ₱20 ride home. Both town and campus have a free Walk home
   marker if money runs out. Walking between town and campus awards no bus XP.
7. At home, walk through the central bedroom doorway to the bed. Confirm sleep
   with E/ACT, or cancel with Esc/BACK. Sleep advances the day, restores energy,
   and makes the next daily allowance available.

Repeated notebook pickups and same-day allowance conversations cannot duplicate
their rewards. Studying can be repeated while energy remains. Successful bus
rides award 5 commuting XP and sleep awards 10 health XP, matching Pygame.
Progress survives home/town/campus changes for this run; closing the app starts fresh.
Save/load remains paused. See [the first-day implementation notes](docs/first-day.md).

The backpack has five slots with item descriptions and context-sensitive actions.
Inspecting your ID keeps it in the bag. Using the notebook on campus studies,
spending energy and granting academic XP; at home or in Intramuros it explains
where to study.
Inventory survives travel and sleep during this run. Opening the backpack
suspends movement, jumping, camera orbit, and world interactions. Close it to
resume exploring. See [inventory notes](docs/inventory.md) for scope and checks.

Temporary passes expire after sleep. Bringing your ID avoids another admin stop.
Optional admin check-in with an ID grants +5 academic XP once per game session.
The routes to Intramuros and directly home are outside the gate, so a student
denied entry can still get home. The return bus is at the town stop.
See [admission notes](docs/campus-admission.md).

The bedroom also has a laptop, calculator, charger, and wallet. Pick them up
with E/ACT and use their backpack actions for daily practice, home charging,
and commute budgeting. The backpack still holds five items; the Return items
marker beside the bedroom shelf opens a panel to put selected items back home.
They can be collected again later, including your notebook and ID.
Practice and lessons apply their effects with visible activity poses (and a
glider launch in Classroom 101 on a completed daily lesson); interactive
minigames remain future work.

Esc opens the pause menu during exploration; MENU does the same on touch.
Resume returns to play, and Controls explains the current input mode. Dialogue
and backpack dismissal retain their existing controls. The pause menu freezes
the world and clears held inputs when you resume.
See [classroom, equipment, and menu notes](docs/student-features.md).

The wider district restores the old Pygame Intramuros room's bus, stone paving,
walls, cathedral landmark, and school connection, with more space to explore.
Its compressed layout and exterior shells are game adaptations, not a survey
of the whole real city. See [Intramuros notes](docs/intramuros.md).

Walk from the Muralla entrance around the Research Building into the forecourt,
meet Mila, enter the Main Building lounge, and climb to the rooftop. Covered side
passages lead alongside the gym; the Chapel sits beside the slanted street edge.
The blockout follows the user's supplied site-plan arrangement. Dimensions,
heights, entrances, and roof access are gameplay adaptations, not a campus survey.
See [the campus implementation notes](docs/campus-milestone-draft.md).

The first playable visit includes one optional conversation, a bench, a
noticeboard, a paper airplane, and a rooftop doodle. Interactions are repeatable
for the current session. Bench interactions visibly seat the student, the lounge
paper airplane and Classroom 101 lesson launch gliding paper airplanes, and Mom
patrols the living room with rotating weekday/status-aware send-offs.
The campus also includes walkable interior portals for the Cafeteria (₱50 meal
restoring +40 energy), Programming Lab, Electronics Lab, and Library (quiet
study, assignment drop-box, and Alex's lost calculator), plus Classmate Alex on
the campus forecourt for the `Lost Calculator` quest and daily Debug Code side
hustle. Press `P` (or tap `PLAN`) to open the Student Planner for weekly classes,
assignments/exams, quests, and all 9 tracked skills with Stress and Academic
Standing. Save/load remains paused.

## Edit the game visually

Open `./run-godot.ps1 -Editor`, then open the relevant scene in the FileSystem
dock. The world, character, props, and HUD exist in the editor before play starts.

| Scene | What to edit |
| --- | --- |
| `scenes/day_game.tscn` | Default entry point; owns the session and replaces home/town/campus levels. Press F5 to play. |
| `scenes/home.tscn`, `scenes/home_world.tscn` | Home composition, living room, bedroom, Mom, notebook, and bus stop. |
| `scenes/campus.tscn` | Campus visit entry point. F6 runs the same session/admission rules, starting outside the gate. |
| `scenes/campus_level.tscn` | Reusable campus World, Student, and Hud composition for world editing and isolated geometry checks. |
| `scenes/intramuros.tscn` | Town play entry point; F6 starts a fresh session at the bus stop. |
| `scenes/intramuros_level.tscn`, `scenes/intramuros_world.tscn` | Town composition and editable plaza, landmark, heritage shells, wall ramp, bus, and route markers. |
| `scenes/campus_activities.tscn` | Study desk, campus facility portals, Classmate Alex, and return-travel markers added by the day game. |
| `scenes/classroom_world.tscn`, `scenes/classroom_level.tscn` | Classroom 101 furniture, professor, exam desk, and return doorway. |
| `scenes/classroom.tscn` | Direct classroom entry redirects a fresh student to the campus admission gate. |
| `scenes/cafeteria_world.tscn`, `scenes/cafeteria_level.tscn`, `scenes/cafeteria.tscn` | Campus Cafeteria tables, meal vendor, and return doorway. |
| `scenes/programming_lab_world.tscn`, `scenes/programming_lab_level.tscn`, `scenes/programming_lab.tscn` | Programming Lab workstations, exam terminal, and instructor. |
| `scenes/electronics_lab_world.tscn`, `scenes/electronics_lab_level.tscn`, `scenes/electronics_lab.tscn` | Electronics Lab workbenches and instructor. |
| `scenes/library_world.tscn`, `scenes/library_level.tscn`, `scenes/library.tscn` | Library stacks, study tables, assignment drop-box, librarian, and Alex's calculator. |
| `scenes/classmate_alex.tscn` | Classmate Alex forecourt NPC (`Lost Calculator` quest and side hustle). |
| `scenes/student_planner.tscn` | Student Planner modal (`Schedule`, `Tasks`, `Quests`, `Skills`). |
| `scenes/home_equipment.tscn` | Bedroom equipment pickups and the return-items marker. |
| `scenes/pause_menu.tscn` | Pause and controls pages. |
| `scenes/campus_admission.tscn` | Guard, gate/fences, admin reception, and attendant added by the day game. |
| `scenes/courtyard.tscn` | Building positions, paths, trees, benches, lighting, and the Spawn marker. |
| `scenes/main_building.tscn` | Campus-sized lounge, furniture, collision slope, landing, and rooftop. |
| `scenes/lounge.tscn` | Original lounge template used when rebuilding Main Building geometry. |
| `scenes/student.tscn` | Model and collision; select Student for movement speed, acceleration, jump, gravity, and look sensitivity. |
| `scenes/exploration_hud.tscn` | Heading, observation, control-hint layout, and input surface. |
| `scenes/props/bench.tscn`, `scenes/props/tree.tscn`, `scenes/props/paper_airplane.tscn` | Reusable props (slatted bench, clustered tree, gliding paper airplane). Saved edits update their instances throughout the worlds. |

In `student.tscn`, select `CameraPivot/SpringArm` to change Spring Length, or its
Camera child to change FOV. Save a change and press F5 to try it in the day game,
or F6 with `campus.tscn` open to start at the campus gate.
The red shirt, blue trousers, and backpack remain simple blockout geometry.

The campus script connects the player's typed input dependency after child scenes
are ready. An isolated student stays idle until configured, so it can be opened
and instantiated safely. The level's Spawn marker supplies both initial position
and fall recovery. The current location-text bounds remain in `courtyard.gd`;
update those if changing room boundaries substantially.

## Verify

Follow [the testing guidance](docs/unit-testing.md). These are Mapwa integration
checks, separate from Godot's own engine unit tests; no engine compilation or
doctest installation is needed.

```powershell
./run-godot.ps1 -Check
```

When changing the launcher or deployment scripts, also run their process-boundary
checks (no Godot or Butler installation required):

```powershell
./godot/tests/launcher_test.ps1
./godot/tests/deploy_test.ps1
```

Checks drive actual keyboard/mouse and touch events through Godot, then verify
movement, sprint, jumps, interactions, simultaneous touch controls, focus loss, wall collision,
the lounge entrance, ramp/rooftop traversal, camera collision, and fall recovery.
They also check scene startup order, independent student instances, Inspector
overrides, input reconnection, HUD hint changes, and edited spawn markers.
The day suites exercise allowance, pickup, travel, study, sleep confirmation,
insufficient funds/energy, fresh sessions, and actual routes through home/town/campus
using both desktop and touch events.
The suites are split by domain: desktop movement, touch movement, world
traversal, campus routes, interactions, and scene composition. Each suite receives fresh
campus, player, HUD, and input state in its own Godot process. The launcher
rejects engine errors, failed assertions, and runs that exit without a suite's
successful completion marker. A process-frame limit also prevents an interrupted
test coroutine from running indefinitely.
Physical phone/browser playtesting remains necessary for comfort and performance.

## Rebuild and preview the campus blockout

`python godot/tools/build_campus.py` (from the repository root) rewrites
`courtyard.tscn` and `main_building.tscn` as ordinary editable nodes. It shares
identical mesh/material resources and bakes Main Building dimensions into meshes
and shapes so collision bodies keep unit scale. Runtime play needs no Python.
For reproducible changes, edit this authoring script or the lounge template;
regeneration overwrites direct changes to the two generated scenes.

Run the engine with `--path godot --script res://tools/capture_campus.gd` to
capture actual overhead, oblique, and third-person frames into `godot/build/`.
Use a rendering backend, without `--headless`. Overhead labels are review
annotations added by the capture script, not gameplay overlays.

`python godot/tools/build_day_spaces.py` regenerates `home_world.tscn` and
`campus_activities.tscn`. Make reproducible geometry changes in that script;
regeneration overwrites direct edits to those two scenes. It reuses the campus
authoring helpers and does not rewrite the existing campus. Runtime needs no Python.
Use `--path godot --script res://tools/capture_day.gd` with a rendering backend
to capture the home view and touch dialogue layouts into `godot/build/`.

`python godot/tools/build_classroom.py` and
`python godot/tools/build_home_equipment.py` regenerate their respective authored
interior/equipment scenes. Use `res://tools/capture_student_features.gd` with a
rendering backend to preview the integrated classroom, equipment, and menu UI.

## Export

Saved export presets live in `godot/export_presets.cfg` (`Web` and `Windows Desktop`).
With Godot 4.7.2 export templates installed (under **Editor → Manage Export Templates**,
or `.tools/godot/editor_data/export_templates/4.7.2.stable/` for the workspace portable build),
export and package the Web build from the repository root:

```powershell
./run-godot.ps1 -ExportWeb
```

This writes the Web build to `godot/build/web/` and archives `godot/build/mapwa-web.zip`
(both ignored by Git). The `Web` preset uses Compatibility rendering with thread
support disabled for simple static hosting (itch.io, GitHub Pages, Cloudflare Pages).
Serve the exported `index.html` over HTTP(S), not by double-clicking it.

Push a Web build to itch.io locally with `./run-deploy.ps1` (`prod`: `jbautista/mapwa:web`)
or `./run-deploy.ps1 -Environment staging` (`staging`: `jbautista/mapwa-staging:web`),
using `butler`. `.github/workflows/ci-cd.yml` runs launcher, deployment, and Godot checks,
exports `mapwa-web.zip`, publishes isolated `feature/*` (`dev`) Web previews to GitHub Pages
(`gh-pages` branch under `dev/<branch-slug>/`, cleaned up on branch deletion by
`.github/workflows/cleanup-dev-pages.yml`), deploys `staging` builds to
`jbautista/mapwa-staging:web`, and deploys `master` (`prod`) builds to `jbautista/mapwa:web`.
Android and iOS use their own export presets and platform SDK/toolchain setup; native mobile
and browser-on-mobile remain separate test targets.

## First playtest

- Does moving and turning feel comfortable?
- Does the courtyard make you curious about the lounge and rooftop?
- Does walking around feel enjoyable without a quest log?

Use those answers to choose the next change before expanding the map.
