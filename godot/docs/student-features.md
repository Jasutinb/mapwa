# Classroom, equipment, and pause menu

Implemented: 2026-10-04. This increment adds three independently developed
features to the Godot game. Save/load and the Notion ticket workflow stay paused.

## Classroom 101

The Main Building lounge has an E/ACT portal on its east side. It opens an
authored classroom with desks, a clear central aisle, a professor, and a lesson
board to read. The rear return marker takes you back beside the same lounge
portal. This separate interior does not change the approved campus footprint.

Entry needs your ID or a current-day campus pass. Direct play of classroom.tscn
starts a fresh session outside the campus gate rather than bypassing admission.
Walking between the lounge and classroom is free and preserves session progress.

The professor offers one lesson per day: +15 academic XP and −5 energy, with no
notebook requirement. Repeated or rejected attempts have no partial effects.
The +15 attendance reward follows Pygame; a single daily optional lesson is this
increment's adaptation. Full schedules, multiple subjects, grade effects,
assignments, and exams remain pending. The lesson is an immediate interaction
with feedback; its glider story has no flight animation or minigame yet.

## Equipment and storage

Four visible bedroom pickups add laptop, calculator, charger, and wallet to the
existing five-slot backpack. Ownership hides each collected object. A full bag
leaves the object at home, with instructions to free a slot at Return items.
That marker opens the familiar backpack with Return to shelf as its action.
Returning an item restores its home pickup; notebook and ID can also be returned
to their original places. Storage is restricted to home and costs nothing.

The laptop grants +10 programming XP once per day and consumes 25% battery.
The calculator grants +10 mathematics XP once per day. Both work at home and
on campus, including the classroom; campus practice needs valid admission.
Town practice is rejected. The carried charger restores a carried laptop to 100%
at home; the wallet reports money and affordable ₱20 bus rides. It does not gate
allowance or travel. Equipment stays reusable and is never consumed by practice.

Battery, daily limits, and both skills belong to a session-owned equipment
object. They persist through travel, storage, and sleep within this app run.
Practice is currently an immediate backpack action with feedback, not an
interactive coding or mathematics challenge. Purchases and food remain pending.

## Pause and input

Esc during exploration or the touch MENU button opens Resume and Controls.
The SceneTree pauses, including airborne movement and world timers, while the
menu remains interactive. Closing clears held movement, jumps, and camera input.
Existing Esc/BACK dialogue dismissal and inventory closure take precedence;
modals cannot stack. A newly loaded level receives its own explicit menu wiring.
Removing a paused game releases the tree so a fresh session can run normally.

The scene owns presentation, the input boundary owns desktop/touch events, and
day_game owns pausing and session composition. Raw reusable level tests keep
pause opt-in so isolated geometry does not depend on the game menu.

## Verification

Focused model, PC, and touch suites use named independent scenarios and fresh
scene/input state. Physical routes cover lounge-to-classroom, the central aisle,
return doorway, furniture/walls, and bedroom equipment access. Menu checks cover
frozen physics/timers, modal precedence, clean resume, controls pages, replacement,
and reconnection after travel. The launcher runs each suite in a separate process
and rejects failed assertions, engine errors, and incomplete runs.

Actual run totals and visual inspection results are recorded in
[unit-testing.md](unit-testing.md). Browser exports and physical-phone validation
remain separate work; desktop touch injection does not establish phone usability.

The integrated run passed 491 checks in 26 suites, plus five launcher checks.
Rendered classroom, entrance, equipment, backpack/storage, and pause/help views
were inspected. The bedroom camera remains tight against its existing walls;
camera comfort and finished character/environment art are still polish work.
