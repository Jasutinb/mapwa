# Pygame to Godot migration status

Updated: 2026-12-21 after moving interactive classroom whiteboard questions and
choices directly onto the 3D wall whiteboard surface (`SubViewport` + focus
camera), refining the answering/retry/review flow, and tightening whiteboard copy.
Godot is Mapwa's sole active app. The Pygame reference paths below remain as
historical git references (prior to removal) for mechanics still planned for
porting; this checklist does not assume every old mechanic must survive
unchanged in the 3D exploration direction.

## Implemented in Godot

- Third-person camera-relative walking, running, jumping, camera orbit, collision,
  and fall recovery, with desktop and touch input.
- Editable campus, student, props, and HUD scenes with configurable movement.
- Campus footprint, entrance, covered routes, Main Building lounge, and rooftop.
- Nearby interactions, obstruction checks, dialogue dismissal, Mila's conversation,
  and repeatable noticeboard, bench, airplane, and doodle text interactions.
- Local launcher and integration suites for desktop/touch movement, traversal,
  campus routes, interactions, and scene composition; launcher process checks.
- One playable day: home/living room/bedroom, Mom's daily allowance, notebook
  pickup, paid bus trips, a free walk home, campus studying, and confirmed sleep.
- Wider Intramuros district between home and campus: stone plaza, cathedral
  exterior, heritage lanes, perimeter walls and a walkable wall overlook. The bus
  travels home ↔ Intramuros; free walking connects town ↔ campus. Inventory,
  credentials, and progress survive all three locations. See [town notes](intramuros.md).
- Session-owned day, location, money, energy, notebook, and academic/commuting/
  health XP survive location changes. HUD status and next-step guidance update
  after actions. A fresh app run starts fresh; save/load remains paused.
- Five-slot inventory, item descriptions, selection and Inspect/Study actions,
  with keyboard, mouse, and touch input. The bedroom Student ID pickup is restored;
  collected IDs remain in inventory across travel and sleep and disappear from
  the room for this session. See [inventory notes](inventory.md).
- Campus admission with Student ID or a current-day temporary pass, a physical
  entrance gate/perimeter, guard dialogue, and an accessible admin reception room.
  Passes expire after sleep. Admin ID check-in grants the Pygame one-time +5
  academic XP reward. Return travel remains accessible outside the gate.
  Direct campus play (F6 on `campus.tscn`) uses the same admission/session rules
  and starts outside the gate; the reusable geometry is in `campus_level.tscn`.
  See [admission notes](campus-admission.md).
- Walkable Classroom 101 connected to the Main Building lounge, with an optional
  daily lesson, admission checks, and a free return doorway.
- Laptop, calculator, charger, and wallet pickups, capacity-safe home storage,
  daily programming/mathematics practice, laptop battery/charging, and budget feedback.
- A true pause menu with Resume and Controls, keyboard/mouse/touch parity,
  frozen world simulation, and clean input recovery.
  See [student feature notes](student-features.md).
- Expanded student-life progression systems:
  - 10 tracked skills (`academics`, `math`, `science`, `discipline`, `programming`,
    `electronics`, `social`, `finance`, `commuting`, `health`), Stress (0–100,
    low-energy penalties, overnight recovery), and Grade Standing (0–100: Probation /
    Good Standing / Excellent Standing with daily ₱50 recognition bonus).
  - Walkable campus rooms grouped by classroom nature across real Mapúa Intramuros
    buildings with admission checks and return markers: Classroom 101 (Main Building
    lecture room: Academics, Math, GED), Chemistry Lab N401 (North Building wet lab),
    Programming Lab N302 (North Building workstations & exam terminal), Electronics
    Lab N305 (North Building circuit benches), Physics Lab W312 (West Building
    mechanics/optics lab), Cafeteria (South Building ₱50 meal restoring +40 energy &
    +5 finance XP), and Library (South Building quiet study, assignment drop-box,
    and Alex's lost calculator).
  - Interactive 3D class whiteboards (`props/whiteboard.tscn`,
    `whiteboard_surface.tscn`, and slim `whiteboard_panel.tscn` dock/pills)
    in all 5 classrooms covering 7 Mapúa BSCpE courses (`Academics`, `Math`, `GED`,
    `Chemistry`, `Physics`, `Programming`, `Electronics`; 28 quick board problems)
    rendered directly on the physical 3D board surface (ambient live question in
    room view; focused `BoardCamera` with raycast mouse/touch clicks and keyboard
    parity; no pre-selection, disabled red `✗` retry hints, locked green `✓`
    review with promoted `Next`, daily +5 skill XP bonuses at 0 energy, and
    Practice mode).
  - Weekly Mon–Sun Mapúa BSCpE class schedule across the 5 classrooms (Discipline
    course removed), 3 multi-day assignments with early-submission bonus and
    overnight overdue penalties, and 2 scheduled exams (Classroom 101 Midterm &
    Programming Lab Practical) with readiness confirmation, pass/fail standing &
    stress consequences, and retries.
  - Quest log (`First Day at Mapúa`, `Hello, World!`, `Lost Calculator`), Classmate
    Alex NPC on the campus forecourt, and post-quest daily Debug Code side hustle
    (+₱80, +10 programming XP, +5 finance XP, −10 energy).
  - Student Planner modal (`P` / `PLAN` touch button) with `Schedule`, `Tasks`,
    `Quests`, and `Skills` tabs and full desktop/touch modal exclusivity.
- Home life, procedural animations, visible world actions, and 3D environment polish:
  - Mom patrols the living room, pauses and turns to face the nearby student, waves,
    and delivers rotating weekday/status/inventory-aware allowance send-offs.
  - Expanded home exterior (porch, seated porch bench, yard fence, covered bus
    shelter) with zone-aware observations and tight-room camera comfort framing
    (bedroom, living room, Main Building lounge, and campus interiors).
  - Detailed student, NPC, bench, tree, campus, Intramuros, and interior geometry,
    plus billboarded markers and auto-sizing dialogue backdrops.
  - Procedural idle/stride/landing animations, NPC facing and wave/teach gestures,
    visible bench sitting/standing across home, Intramuros, and campus, visible
    `study`/`practice`/`lesson`/`meal` poses with notebook and meal props, and
    animated paper airplane/lesson glider flight.

Evidence: [scripts](../scripts/), [scenes](../scenes/), [tests](../tests/), and
[campus implementation notes](campus-milestone-draft.md).

## Remaining for Pygame gameplay parity

| Area | Remaining Godot work | Pygame reference |
| --- | --- | --- |
| Session state | Full session stats, 9 skills, academics, quests, and items are implemented in-memory; save/load remains deferred | `src/game_state.py` |
| Home and travel | Mom wandering and richer weekday/status-aware dialogue, expanded home porch/yard/bus-shelter exterior, Intramuros heritage detailing, allowance, fares, sleep, and ID/day-pass admission are implemented; further neighborhood detail is optional future polish | `src/game.py`, `src/room_factory.py`, `src/transport.py` |
| Campus activities | Classroom 101, Cafeteria, Programming Lab, Electronics Lab, Library, and Admin reception/check-in are implemented; remaining exterior wings and richer admin services are optional future polish | `src/game.py`, `src/interaction_system.py` |
| Inventory and economy | Reusable equipment, five-slot UI, home storage, battery/charging, budget feedback, allowance, bus fares, Cafeteria meals, Excellent Standing bonus, and Alex's side hustle are implemented | `src/inventory.py`, `src/game.py` |
| Academics | Weekly schedule, assignments/deadlines, exams/readiness confirmation, standing rewards/consequences, and study/practice/lesson poses + classroom glider flight are implemented; interactive minigames remain future polish | `src/academic_system.py`, `src/schedule.py`, `src/assignments.py`, `src/exams.py` |
| Skills and quests | 9-skill tracking, `First Day at Mapúa`, `Hello, World!`, `Lost Calculator`, Classmate Alex, and side hustle are implemented | `src/skill_xp.py`, `src/quest_definitions.py`, `src/quests.py`, `src/game.py` |
| Interface | Student Planner, pause/controls menu, backpack/storage UI, day HUD (with Stress & Standing), objectives, and sleep/exam confirmations have desktop/touch parity | `src/states.py`, `src/hud_renderer.py`, `src/mobile_controls.py` |
| Persistence | Save/load in desktop and browser exports; decide whether to import old Pygame saves or start fresh | `src/save_system.py`, `tests/test_save_system.py` |

Saving was explicitly paused for the campus milestone and remains deferred.
Listing it here records a full-migration gap; it does not resume that work.
Notion ticket implementation also remains paused.

The 2D Pygame codebase, assets, tests, and Python/pygbag CI workflow have been
removed from the repository; historical implementations remain in git history
for reference while porting remaining features.

## Remaining for delivery

- Implemented: Godot source and launcher committed; saved `Web` and `Windows Desktop`
  export presets in `godot/export_presets.cfg`; reproducible `./run-godot.ps1 -ExportWeb`
  command with artifact validation and zip packaging; pinned Godot 4.7.2 multi-environment
  CI/CD workflows in `.github/workflows/ci-cd.yml` and `.github/workflows/cleanup-dev-pages.yml`
  running launcher/deployment/gameplay checks, Web export, per-branch `feature/*` (`dev`)
  GitHub Pages previews with automatic deletion cleanup, `staging` itch.io deployment
  (`jbautista/mapwa-staging:web`), and `master` (`prod`) itch.io deployment
  (`jbautista/mapwa:web`) via `run-deploy.ps1`.
- Validate the exported web game, browser input, rendering, loading, and performance
  on desktop and physical phones, and verify the live hosted itch.io build after merging
  to `master`. Headless gameplay checks do not cover browser/device behavior.
- Native Android/iOS packaging remains separate work if those targets are chosen.

An initial 3D visual/animation pass is implemented: detailed blockout characters,
props, building facades, room trim, procedural animations, indoor camera comfort,
and visible bench, airplane, glider, and activity poses. Bespoke 3D art assets
remain optional future polish.

## Suggested implementation order

1. Implemented: session state and one complete day with home, allowance, notebook,
   travel, studying, return home, and sleep, plus the minimal HUD and both input paths.
2. Implemented: student stats (Stress, Grade Standing), 9 skills, Cafeteria,
   Programming Lab, Electronics Lab, Library, weekly schedule, assignments, exams,
   quests, Classmate Alex + side hustle, and the Student Planner UI.
3. Implemented: home-life polish (Mom patrol/dialogue, exterior yard/porch),
   procedural character/NPC animations, visible bench/airplane/activity actions,
   indoor camera comfort, and 3D architectural/prop detailing. Remaining: browser
   and physical-phone playtesting plus live itch.io verification.
4. Add save/load persistence when its pause is lifted and the old-save compatibility
   policy is chosen.

Export/CI groundwork can start alongside the gameplay work so browser issues are
found early. Full migration is complete when retained gameplay works in Godot,
both control paths are covered, and the production release actually ships Godot.
Any intentionally dropped Pygame mechanics should be recorded explicitly.

## Verification scope

The initial audit inspected source, scenes, tests, documentation, and the Python
delivery workflow. The subsequent day implementation and its verification are
recorded in [first-day notes](first-day.md). On 2026-12-21, `./run-godot.ps1 -Check`
passed 1,281 checks across 50 process-isolated suites, `./run-godot.ps1 -ExportWeb`
built `godot/build/mapwa-web.zip` cleanly, and `./godot/tests/launcher_test.ps1`
previously passed all 10 process-boundary checks. Browser export and
physical-phone validation remain separate outstanding work.
