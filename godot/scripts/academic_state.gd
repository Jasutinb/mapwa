extends RefCounted
## Session-owned academic state: weekly class schedule, assignments, and exams.

const WEEKDAYS := ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"]

const CLASS_ENERGY_COST := 5
const CLASS_XP_REWARD := 15
const CLASS_STANDING_GAIN := 1

const ASSIGNMENT_ENERGY_COST := 10
const ASSIGNMENT_XP_REWARD := 20
const ASSIGNMENT_STANDING_GAIN := 3
const ASSIGNMENT_EARLY_BONUS := 1
const ASSIGNMENT_MISSED_STRESS := 10
const ASSIGNMENT_MISSED_STANDING := 5

const EXAM_ENERGY_COST := 20
const EXAM_XP_REWARD := 30
const EXAM_STANDING_PASS := 5
const EXAM_STANDING_FAIL := 6
const EXAM_STRESS_FAIL := 12

const WEEKLY_SCHEDULE := [
	{"id": "mon-academics", "course": "Academics", "weekday": "Monday", "time": "08:00-09:30", "room": "classroom", "room_label": "Classroom 101", "skill": "academics"},
	{"id": "mon-programming", "course": "Programming", "weekday": "Monday", "time": "10:00-11:30", "room": "programming_lab", "room_label": "Programming Lab (N302)", "skill": "programming"},
	{"id": "tue-math", "course": "Math", "weekday": "Tuesday", "time": "08:00-09:30", "room": "classroom", "room_label": "Classroom 101", "skill": "math"},
	{"id": "tue-physics", "course": "Physics", "weekday": "Tuesday", "time": "10:00-11:30", "room": "physics_lab", "room_label": "Physics Lab (W312)", "skill": "science"},
	{"id": "wed-electronics", "course": "Electronics", "weekday": "Wednesday", "time": "10:00-11:30", "room": "electronics_lab", "room_label": "Electronics Lab (N305)", "skill": "electronics"},
	{"id": "thu-chemistry", "course": "Chemistry", "weekday": "Thursday", "time": "08:00-09:30", "room": "chemistry_lab", "room_label": "Chemistry Lab (N401)", "skill": "science"},
	{"id": "thu-ged", "course": "GED", "weekday": "Thursday", "time": "10:00-11:30", "room": "classroom", "room_label": "Classroom 101", "skill": "academics"},
	{"id": "fri-academics", "course": "Academics", "weekday": "Friday", "time": "09:00-10:30", "room": "classroom", "room_label": "Classroom 101", "skill": "academics"},
]

var _attended_by_day: Dictionary = {}
var _assignments: Array[Dictionary] = []
var _exams: Array[Dictionary] = []

func _init() -> void:
	_attended_by_day = {}
	_assignments = [
		{"id": "academics-reflection", "title": "Academics Reflection", "skill": "academics", "assigned_day": 1, "due_day": 2, "reward_xp": ASSIGNMENT_XP_REWARD, "status": "active"},
		{"id": "programming-practice-sheet", "title": "Programming Practice Sheet", "skill": "programming", "assigned_day": 2, "due_day": 4, "reward_xp": ASSIGNMENT_XP_REWARD, "status": "active"},
		{"id": "math-problem-set", "title": "Math Problem Set", "skill": "math", "assigned_day": 3, "due_day": 5, "reward_xp": ASSIGNMENT_XP_REWARD, "status": "active"},
	]
	_exams = [
		{"id": "academics-midterm", "title": "Academics Midterm", "skill": "academics", "room": "classroom", "room_label": "Classroom 101", "scheduled_day": 5, "recommended_xp": 30, "reward_xp": EXAM_XP_REWARD, "energy_cost": EXAM_ENERGY_COST, "stress_penalty": EXAM_STRESS_FAIL, "status": "pending", "attempts": 0},
		{"id": "programming-practical", "title": "Programming Practical", "skill": "programming", "room": "programming_lab", "room_label": "Programming Lab", "scheduled_day": 6, "recommended_xp": 35, "reward_xp": EXAM_XP_REWARD, "energy_cost": EXAM_ENERGY_COST, "stress_penalty": EXAM_STRESS_FAIL, "status": "pending", "attempts": 0},
	]

func weekday_for_day(day: int) -> String:
	return WEEKDAYS[posmod(maxi(day, 1) - 1, WEEKDAYS.size())]

func classes_for_day(day: int) -> Array[Dictionary]:
	var weekday := weekday_for_day(day)
	var result: Array[Dictionary] = []
	for entry in WEEKLY_SCHEDULE:
		if entry["weekday"] == weekday:
			result.append(entry.duplicate())
	return result

func is_class_attended(day: int, class_id: String) -> bool:
	if not _attended_by_day.has(day):
		return false
	var attended: Array[String] = _attended_by_day[day]
	return attended.has(class_id)

func next_unattended_class(day: int, room: String) -> Dictionary:
	for entry in classes_for_day(day):
		if entry["room"] == room and not is_class_attended(day, entry["id"]):
			return entry
	return {}

func attend_scheduled_class(day: int, room: String, energy: int) -> Dictionary:
	var next_class := next_unattended_class(day, room)
	if next_class.is_empty():
		for entry in classes_for_day(day):
			if entry["room"] == room:
				return {
					"ok": false,
					"reason": "already_attended",
					"message": "You already attended today's %s class." % entry["course"],
				}
		return {
			"ok": false,
			"reason": "no_class",
			"message": "No class is scheduled in this room on %s." % weekday_for_day(day),
		}
	if energy < CLASS_ENERGY_COST:
		return {
			"ok": false,
			"reason": "low_energy",
			"message": "You're too tired for class. Eat at the cafeteria or rest at home first.",
		}
	if not _attended_by_day.has(day):
		var day_list: Array[String] = []
		_attended_by_day[day] = day_list
	var attended: Array[String] = _attended_by_day[day]
	attended.append(next_class["id"])
	return {
		"ok": true,
		"class_id": next_class["id"],
		"course": next_class["course"],
		"skill": next_class["skill"],
		"xp_reward": CLASS_XP_REWARD,
		"energy_cost": CLASS_ENERGY_COST,
		"standing_delta": CLASS_STANDING_GAIN,
		"message": "Attended %s in %s. +%d %s XP · +%d Standing · -%d Energy." % [
			next_class["course"],
			next_class["room_label"],
			CLASS_XP_REWARD,
			String(next_class["skill"]).capitalize(),
			CLASS_STANDING_GAIN,
			CLASS_ENERGY_COST,
		],
	}

func schedule_summary(day: int) -> String:
	var weekday := weekday_for_day(day)
	var classes := classes_for_day(day)
	if classes.is_empty():
		return "%s: No classes scheduled." % weekday
	var parts := PackedStringArray()
	for entry in classes:
		var status := "Attended" if is_class_attended(day, entry["id"]) else String(entry["time"])
		parts.append("%s (%s, %s)" % [entry["course"], status, entry["room_label"]])
	return "%s: %s" % [weekday, " · ".join(parts)]

func available_assignments(day: int) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for entry in _assignments:
		if entry["status"] == "active" and int(entry["assigned_day"]) <= day and day <= int(entry["due_day"]):
			result.append(entry.duplicate())
	result.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if int(a["due_day"]) != int(b["due_day"]):
			return int(a["due_day"]) < int(b["due_day"])
		return int(a["assigned_day"]) < int(b["assigned_day"])
	)
	return result

func all_assignments() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for entry in _assignments:
		result.append(entry.duplicate())
	return result

func submit_next_assignment(day: int, energy: int) -> Dictionary:
	var ready := available_assignments(day)
	if ready.is_empty():
		return {
			"ok": false,
			"reason": "none",
			"message": "No assignments are ready to submit right now.",
		}
	if energy < ASSIGNMENT_ENERGY_COST:
		return {
			"ok": false,
			"reason": "low_energy",
			"message": "You're too tired to finish the assignment right now.",
		}
	var target := _find_assignment(String(ready[0]["id"]))
	target["status"] = "completed"
	var early_bonus := ASSIGNMENT_EARLY_BONUS if day < int(target["due_day"]) else 0
	var standing_delta := ASSIGNMENT_STANDING_GAIN + early_bonus
	var bonus_note := " (Early bonus +%d)" % early_bonus if early_bonus > 0 else ""
	return {
		"ok": true,
		"id": target["id"],
		"title": target["title"],
		"skill": target["skill"],
		"xp_reward": int(target["reward_xp"]),
		"energy_cost": ASSIGNMENT_ENERGY_COST,
		"standing_delta": standing_delta,
		"early_bonus": early_bonus,
		"message": "Submitted %s. +%d %s XP · +%d Standing%s · -%d Energy." % [
			target["title"],
			int(target["reward_xp"]),
			String(target["skill"]).capitalize(),
			standing_delta,
			bonus_note,
			ASSIGNMENT_ENERGY_COST,
		],
	}

func resolve_overdue_on_new_day(new_day: int) -> Dictionary:
	var titles: Array[String] = []
	for entry in _assignments:
		if entry["status"] == "active" and int(entry["due_day"]) < new_day:
			entry["status"] = "missed"
			titles.append(String(entry["title"]))
	var missed_count := titles.size()
	var stress_delta := missed_count * ASSIGNMENT_MISSED_STRESS
	var standing_delta := -missed_count * ASSIGNMENT_MISSED_STANDING
	var message := ""
	if missed_count > 0:
		message = "Missed assignment(s): %s. +%d Stress · %d Standing." % [
			", ".join(PackedStringArray(titles)),
			stress_delta,
			standing_delta,
		]
	return {
		"missed_count": missed_count,
		"titles": titles,
		"stress_delta": stress_delta,
		"standing_delta": standing_delta,
		"message": message,
	}

func available_exam(day: int, room: String) -> Dictionary:
	var exam := _find_available_exam(day, room)
	return exam.duplicate() if not exam.is_empty() else {}

func all_exams() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for entry in _exams:
		result.append(entry.duplicate())
	return result

func readiness_prompt(exam: Dictionary, current_xp: int) -> String:
	if exam.is_empty():
		return ""
	var recommended := int(exam["recommended_xp"])
	var energy_cost := int(exam["energy_cost"])
	var skill_label := String(exam["skill"]).capitalize()
	var summary := "%s (%s) · Energy: %d · Recommended %s XP: %d (Current: %d)." % [
		exam["title"],
		exam["room_label"],
		energy_cost,
		skill_label,
		recommended,
		current_xp,
	]
	if current_xp < recommended:
		return "%s Warning: underprepared. You may fail and gain Stress — proceed anyway?" % summary
	return "%s You meet the recommended preparation — proceed?" % summary

func attempt_exam(day: int, room: String, current_xp: int, energy: int) -> Dictionary:
	var exam := _find_available_exam(day, room)
	if exam.is_empty():
		return {
			"ok": false,
			"reason": "no_exam",
			"message": "No exam is available in this room right now.",
		}
	var energy_cost := int(exam["energy_cost"])
	if energy < energy_cost:
		return {
			"ok": false,
			"reason": "low_energy",
			"message": "You're too tired to take the exam. Rest or eat first.",
		}
	exam["attempts"] = int(exam["attempts"]) + 1
	if current_xp >= int(exam["recommended_xp"]):
		exam["status"] = "passed"
		return {
			"ok": true,
			"passed": true,
			"id": exam["id"],
			"title": exam["title"],
			"skill": exam["skill"],
			"xp_reward": int(exam["reward_xp"]),
			"energy_cost": energy_cost,
			"standing_delta": EXAM_STANDING_PASS,
			"stress_delta": 0,
			"message": "Passed %s! +%d %s XP · +%d Standing · -%d Energy." % [
				exam["title"],
				int(exam["reward_xp"]),
				String(exam["skill"]).capitalize(),
				EXAM_STANDING_PASS,
				energy_cost,
			],
		}
	var stress_penalty := int(exam["stress_penalty"])
	return {
		"ok": true,
		"passed": false,
		"id": exam["id"],
		"title": exam["title"],
		"skill": exam["skill"],
		"xp_reward": 0,
		"energy_cost": energy_cost,
		"standing_delta": -EXAM_STANDING_FAIL,
		"stress_delta": stress_penalty,
		"message": "Failed %s. Study more %s and try again. -%d Standing · +%d Stress · -%d Energy." % [
			exam["title"],
			String(exam["skill"]).capitalize(),
			EXAM_STANDING_FAIL,
			stress_penalty,
			energy_cost,
		],
	}

func format_schedule(day: int) -> String:
	var weekday := weekday_for_day(day)
	var lines := PackedStringArray()
	lines.append("Day %d (%s) — Today's Classes" % [day, weekday])
	var today_classes := classes_for_day(day)
	if today_classes.is_empty():
		lines.append("  No classes scheduled today.")
	else:
		for entry in today_classes:
			var status := "Attended" if is_class_attended(day, entry["id"]) else "Upcoming"
			lines.append("  [%s] %s · %s · %s" % [status, entry["time"], entry["course"], entry["room_label"]])
	lines.append("")
	lines.append("Weekly Schedule")
	for entry in WEEKLY_SCHEDULE:
		var marker := "*" if entry["weekday"] == weekday else " "
		lines.append(" %s %s · %s · %s (%s)" % [marker, entry["weekday"], entry["time"], entry["course"], entry["room_label"]])
	return "\n".join(lines)

func format_tasks(day: int, skill_xp_lookup: Dictionary) -> String:
	var lines := PackedStringArray()
	lines.append("Assignments (Day %d)" % day)
	for entry in _assignments:
		var status := String(entry["status"])
		var tag := ""
		if status == "completed":
			tag = "Completed"
		elif status == "missed":
			tag = "Missed"
		elif day < int(entry["assigned_day"]):
			tag = "Starts Day %d" % int(entry["assigned_day"])
		elif day == int(entry["due_day"]):
			tag = "Due Today"
		elif day < int(entry["due_day"]):
			tag = "Due Day %d" % int(entry["due_day"])
		else:
			tag = "Overdue"
		lines.append("  [%s] %s (%s · +%d XP)" % [tag, entry["title"], String(entry["skill"]).capitalize(), int(entry["reward_xp"])])
	lines.append("")
	lines.append("Exams")
	for entry in _exams:
		var current_xp := int(skill_xp_lookup.get(entry["skill"], 0))
		var recommended := int(entry["recommended_xp"])
		var status := String(entry["status"])
		var tag := ""
		if status == "passed":
			tag = "Passed"
		elif day < int(entry["scheduled_day"]):
			tag = "Day %d" % int(entry["scheduled_day"])
		elif current_xp >= recommended:
			tag = "Ready"
		else:
			tag = "Underprepared"
		var attempts_note := " · Attempts: %d" % int(entry["attempts"]) if int(entry["attempts"]) > 0 else ""
		lines.append("  [%s] %s · %s · %s XP %d/%d%s" % [
			tag,
			entry["title"],
			entry["room_label"],
			String(entry["skill"]).capitalize(),
			current_xp,
			recommended,
			attempts_note,
		])
	return "\n".join(lines)

func _find_assignment(assignment_id: String) -> Dictionary:
	for entry in _assignments:
		if entry["id"] == assignment_id:
			return entry
	return {}

func _find_available_exam(day: int, room: String) -> Dictionary:
	for entry in _exams:
		if entry["status"] == "pending" and int(entry["scheduled_day"]) <= day and entry["room"] == room:
			return entry
	return {}
