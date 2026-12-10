extends "res://tests/support/exploration_test_base.gd"
## Verify SkillTracker, StudentStats rules, and Campus Cafeteria scene geometry.

const SkillTracker = preload("res://scripts/skill_tracker.gd")
const StudentStats = preload("res://scripts/student_stats.gd")

func run() -> void:
	test_skill_tracker()
	test_student_stats_defaults_and_clamping()
	test_student_stats_standing_thresholds()
	test_student_stats_low_energy_and_sleep_recovery()
	await test_cafeteria_level_geometry()
	finish()

func test_skill_tracker() -> void:
	var tracker := SkillTracker.new()
	var snapshot := tracker.all()
	check(snapshot.size() == SkillTracker.TRACKED_SKILLS.size() and tracker.total_xp() == 0, "SkillTracker starts with all tracked skills at zero")
	var all_zero := true
	for skill in SkillTracker.TRACKED_SKILLS:
		if tracker.get_xp(skill) != 0 or int(snapshot.get(skill, -1)) != 0:
			all_zero = false
	check(all_zero, "Every tracked skill initializes to 0 XP")
	check(tracker.add("academics", 15) == 15 and tracker.get_xp("academics") == 15, "Adding positive XP updates a tracked skill and returns the new total")
	check(tracker.add("finance", 5) == 5 and tracker.total_xp() == 20, "total_xp sums XP across multiple tracked skills")
	check(tracker.add("unknown_skill", 25) == 0 and tracker.get_xp("unknown_skill") == 0 and tracker.total_xp() == 20, "Unknown skills are ignored and report 0 XP")
	check(tracker.add("academics", 0) == 15 and tracker.add("academics", -10) == 15 and tracker.total_xp() == 20, "Zero and negative XP additions are ignored")
	tracker.set_xp("health", 12)
	check(tracker.get_xp("health") == 12, "set_xp sets a known skill to a non-negative value")
	tracker.set_xp("health", -8)
	check(tracker.get_xp("health") == 0, "set_xp clamps negative values to 0")
	tracker.set_xp("unknown_skill", 50)
	check(tracker.get_xp("unknown_skill") == 0, "set_xp ignores unknown skills")
	var copy := tracker.all()
	copy["academics"] = 999
	copy["hacked"] = 42
	check(tracker.get_xp("academics") == 15 and not tracker.all().has("hacked"), "all() returns a defensive duplicate")
	var other := SkillTracker.new()
	check(other.total_xp() == 0 and other.get_xp("academics") == 0, "Separate SkillTracker instances are isolated")

func test_student_stats_defaults_and_clamping() -> void:
	var stats := StudentStats.new()
	check(stats.stress == StudentStats.STARTING_STRESS and stats.stress == 0, "StudentStats starts at 0 stress")
	check(stats.grade_standing == StudentStats.STARTING_GRADE_STANDING and stats.grade_standing == 75, "StudentStats starts at 75 grade standing")
	check(stats.standing_label() == "Good Standing", "Starting grade standing is Good Standing")
	check(stats.standing_feedback() == "Your academic standing is steady.", "Starting standing feedback matches Good Standing")
	check(stats.add_stress(40) == 40 and stats.stress == 40, "add_stress applies positive delta within bounds")
	check(stats.add_stress(80) == 60 and stats.stress == 100, "add_stress clamps at 100 and returns actual delta")
	check(stats.add_stress(-120) == -100 and stats.stress == 0, "add_stress clamps at 0 and returns actual delta")
	check(stats.adjust_standing(30) == 25 and stats.grade_standing == 100, "adjust_standing clamps at 100 and returns actual delta")
	check(stats.adjust_standing(-150) == -100 and stats.grade_standing == 0, "adjust_standing clamps at 0 and returns actual delta")
	var other := StudentStats.new()
	check(other.stress == 0 and other.grade_standing == 75, "Separate StudentStats instances are isolated")

func test_student_stats_standing_thresholds() -> void:
	var stats := StudentStats.new()
	stats.grade_standing = 59
	check(stats.standing_label() == "Probation" and stats.standing_feedback().contains("Probation"), "Grade standing 59 is Probation")
	stats.grade_standing = 60
	check(stats.standing_label() == "Good Standing" and stats.standing_feedback() == "Your academic standing is steady.", "Grade standing 60 is Good Standing")
	stats.grade_standing = 89
	check(stats.standing_label() == "Good Standing", "Grade standing 89 remains Good Standing")
	stats.grade_standing = 90
	check(stats.standing_label() == "Excellent Standing" and stats.standing_feedback().contains("₱50"), "Grade standing 90 is Excellent Standing with ₱50 bonus feedback")

func test_student_stats_low_energy_and_sleep_recovery() -> void:
	var stats := StudentStats.new()
	check(stats.apply_low_energy_stress(21) == 0 and stats.stress == 0, "Energy above threshold does not add low-energy stress")
	check(stats.apply_low_energy_stress(20) == 5 and stats.stress == 5, "Energy at threshold adds 5 low-energy stress")
	check(stats.apply_low_energy_stress(0) == 5 and stats.stress == 10, "Zero energy adds 5 low-energy stress")
	stats.stress = 98
	check(stats.apply_low_energy_stress(10) == 2 and stats.stress == 100, "Low-energy stress clamps at 100 and returns applied delta")
	stats.stress = 35
	stats.grade_standing = 89
	var regular_sleep := stats.apply_sleep_recovery()
	check(stats.stress == 15 and regular_sleep.stress_recovered == 20 and regular_sleep.recognition_bonus == 0, "Sleep recovers 20 stress and awards no recognition bonus below 90 standing")
	stats.stress = 12
	stats.grade_standing = 90
	var excellent_sleep := stats.apply_sleep_recovery()
	check(stats.stress == 0 and excellent_sleep.stress_recovered == 12 and excellent_sleep.recognition_bonus == 50, "Sleep clamps stress recovery at 0 and awards ₱50 bonus at Excellent Standing")
	var rested_sleep := stats.apply_sleep_recovery()
	check(stats.stress == 0 and rested_sleep.stress_recovered == 0 and rested_sleep.recognition_bonus == 50, "Sleep at 0 stress recovers 0 while keeping Excellent Standing recognition bonus")

func _hold_key(code: Key, physics_ticks: int) -> void:
	key(code, true)
	await ticks(physics_ticks)
	key(code, false)
	await ticks(10)

func test_cafeteria_level_geometry() -> void:
	Input.flush_buffered_events()
	campus = load("res://scenes/cafeteria_level.tscn").instantiate()
	root.add_child(campus)
	current_scene = campus
	player = campus.player
	controls = campus.controls
	controls.touch_visible = false
	await ticks(20)
	check(player.is_on_floor() and player.position.distance_to(Vector3(0, 0, 6)) < 0.3, "Cafeteria Spawn settles on the floor at the clear central aisle: %s" % player.position)
	check(campus.world.observation_at(player.global_position).contains("Campus Cafeteria"), "Cafeteria world reports its authored observation")
	await _hold_key(KEY_W, 135)
	check(campus.nearby != null and campus.nearby.action_id == "buy_meal" and campus.nearby.display_name == "Cafeteria vendor / hot meal (₱50)", "Walking forward along the central aisle reaches the cafeteria vendor: %s" % player.position)
	await _hold_key(KEY_S, 145)
	check(campus.nearby != null and campus.nearby.action_id == "leave_room" and campus.nearby.display_name == "Return to campus", "Walking back along the central aisle reaches LeaveCafeteria: %s" % player.position)
	player.position = Vector3(7.5, 0.1, -3.5)
	player.velocity = Vector3.ZERO
	await ticks(10)
	await _hold_key(KEY_D, 90)
	check(player.position.x > 8.4 and player.position.x < 8.75, "Cafeteria perimeter wall blocks exiting the room: %s" % player.position)
	player.position = Vector3(0, -10, 0)
	player.velocity = Vector3.ZERO
	await ticks(20)
	check(player.position.distance_to(Vector3(0, 0, 6)) < 0.4 and player.is_on_floor() and not player.movement_locked, "Falling below the cafeteria resets the student to Spawn: %s" % player.position)
	controls.clear_controls()
	campus.free()
	campus = null
	player = null
	controls = null
