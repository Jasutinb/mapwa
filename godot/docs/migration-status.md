# Pygame to Godot migration status

Updated: 2026-12-05 after removing the 2D Pygame codebase and stale resources.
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

Evidence: [scripts](../scripts/), [scenes](../scenes/), [tests](../tests/), and
[campus implementation notes](campus-milestone-draft.md).

## Remaining for Pygame gameplay parity

| Area | Remaining Godot work | Pygame reference |
| --- | --- | --- |
| Session state | Stress, grade standing, remaining skills/items, and full quest/academic progression; the first-day state now survives location changes | `src/game_state.py` |
| Home and travel | Mom wandering and richer dialogue, a fuller home-side outside area, and further city detail; the old Intramuros bus/landmark/school route is now a walkable Godot district, with allowance, fares, sleep, and ID/day-pass admission | `src/game.py`, `src/room_factory.py`, `src/transport.py` |
| Campus activities | Programming/electronics labs, library, cafeteria, and richer admin services; Classroom 101 and basic admin reception/check-in work, while most other buildings have exterior shells only | `src/game.py`, `src/interaction_system.py` |
| Inventory and economy | Purchases, consumables/food effects, and daily paid activities; all six reusable item pickups, five-slot selection/use UI, home storage, battery/charging, budget feedback, allowance, and bus payments work | `src/inventory.py`, `src/game.py` |
| Academics | Full schedule/subject attendance, study/lesson animation, interactive practice, assignments/deadlines, exams/readiness confirmation, standing labels/rewards/consequences; basic study and one optional daily classroom lesson work | `src/academic_system.py`, `src/schedule.py`, `src/assignments.py`, `src/exams.py` |
| Skills and quests | Remaining skill activities and progression UI; full first-day onboarding, Hello World, lost-calculator, and classmate quest flows. Basic academic/commuting/health XP and laptop/calculator daily programming/mathematics practice are present | `src/skill_xp.py`, `src/quest_definitions.py`, `src/quests.py`, `src/game.py` |
| Interface | Student Planner and richer dialogue; pause/controls menu, backpack/storage UI, day HUD, objectives, and sleep confirmation have desktop/touch parity | `src/states.py`, `src/hud_renderer.py`, `src/mobile_controls.py` |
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
  command with artifact validation and zip packaging; pinned Godot 4.7.2 CI/CD workflow
  in `.github/workflows/ci-cd.yml` running launcher checks, headless Godot suites,
  Web export, and `master` itch.io deployment (`run-deploy.ps1`).
- Validate the exported web game, browser input, rendering, loading, and performance
  on desktop and physical phones, and verify the live hosted itch.io build after merging
  to `master`. Headless gameplay checks do not cover browser/device behavior.
- Native Android/iOS packaging remains separate work if those targets are chosen.

Visual completion also remains: character/environment art, building details,
entrances and railings, and visible bench/airplane actions. The current geometric
blockout and text-only object actions are documented in the campus notes.

## Suggested implementation order

1. Implemented: session state and one complete day with home, allowance, notebook,
   travel, studying, return home, and sleep, plus the minimal HUD and both input paths.
2. Add the remaining academic, skill, quest, NPC, and campus activity systems in
   playable increments, using Pygame behavior/tests as the reference.
3. Finish the planner and other menus, then persistence when its pause is lifted and
   the old-save compatibility policy is chosen.
4. Complete visual and device validation, then switch the production release.

Export/CI groundwork can start alongside the gameplay work so browser issues are
found early. Full migration is complete when retained gameplay works in Godot,
both control paths are covered, and the production release actually ships Godot.
Any intentionally dropped Pygame mechanics should be recorded explicitly.

## Verification scope

The initial audit inspected source, scenes, tests, documentation, and the Python
delivery workflow. The subsequent day implementation and its verification are
recorded in [first-day notes](first-day.md). Browser export and physical-phone
validation remain separate outstanding work.
