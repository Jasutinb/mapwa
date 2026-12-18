extends RefCounted
## In-memory student progress, owned by one game and independent of level lifetime.

const Inventory = preload("res://scripts/inventory.gd")
const Equipment = preload("res://scripts/equipment.gd")
const SkillTracker = preload("res://scripts/skill_tracker.gd")
const StudentStats = preload("res://scripts/student_stats.gd")
const AcademicState = preload("res://scripts/academic_state.gd")
const QuestLog = preload("res://scripts/quest_log.gd")
const WhiteboardState = preload("res://scripts/whiteboard_state.gd")

const ALLOWANCE := 250
const BUS_FARE := 20
const MAX_ENERGY := 100
const STUDY_ENERGY := 10
const STUDY_XP := 10
const CLASS_ENERGY := 5
const CLASS_XP := 15
const LAB_ENERGY := 15
const LAB_XP := 15
const LIBRARY_STUDY_ENERGY := 10
const LIBRARY_STUDY_XP := 10
const LIBRARY_DISCIPLINE_XP := 5
const CAMPUS_ROOMS := ["classroom", "cafeteria", "programming_lab", "electronics_lab", "chemistry_lab", "physics_lab", "library"]

var day := 1
var location := "home"
var money := 0
var energy := MAX_ENERGY
var skills := SkillTracker.new()
var stats := StudentStats.new()
var academics := AcademicState.new()
var quests := QuestLog.new()
var whiteboard := WhiteboardState.new()

var academic_xp: int:
	get:
		return skills.get_xp("academics")
	set(value):
		skills.set_xp("academics", value)

var health_xp: int:
	get:
		return skills.get_xp("health")
	set(value):
		skills.set_xp("health", value)

var commuting_xp: int:
	get:
		return skills.get_xp("commuting")
	set(value):
		skills.set_xp("commuting", value)

var last_allowance_day := 0
var last_study_day := 0
var last_class_day := 0
var last_side_hustle_day := 0
var met_alex := false
var inventory := Inventory.new()
var equipment := Equipment.new(inventory)
var temporary_pass_day := 0
var admin_checked_in := false

func can_enter_campus() -> bool:
	return inventory.has("student_id") or temporary_pass_day == day

func is_campus_room(room_id: String) -> bool:
	return room_id in CAMPUS_ROOMS

func talk_to_guard() -> String:
	if location != "campus":
		return "The guard is at the Muralla campus entrance."
	if inventory.has("student_id"):
		return "Guard: Student ID verified. You may proceed through the gate."
	if temporary_pass_day == day:
		return "Guard: Temporary campus pass verified. You may enter today."
	return "Guard: Please bring your Student ID, or visit the Admin Office along Muralla for a temporary campus pass. The office entrance is outside the gate."

func visit_admin() -> String:
	if location != "campus":
		return "The Admin Office is beside the campus entrance."
	if inventory.has("student_id"):
		if admin_checked_in:
			return "Admin: Your enrollment record is already active."
		admin_checked_in = true
		academic_xp += 5
		var note := _apply_quest_progress(QuestLog.FIRST_DAY, QuestLog.OBJ_ENTER_CAMPUS)
		return "Admin: Student ID verified. Your enrollment record is now active. +5 academic XP." + note
	if temporary_pass_day == day:
		return "Admin: Your temporary campus pass is already active for today. You can use the gate."
	temporary_pass_day = day
	var pass_note := _apply_quest_progress(QuestLog.FIRST_DAY, QuestLog.OBJ_ENTER_CAMPUS)
	return "Admin: Here is a temporary campus pass for today. Bring your Student ID tomorrow. Return to the Muralla gate when you're ready." + pass_note

func collect_allowance() -> String:
	if last_allowance_day == day:
		return "Mom: You already have today's allowance. Spend it wisely!"
	money += ALLOWANCE
	last_allowance_day = day
	var note := _apply_quest_progress(QuestLog.FIRST_DAY, QuestLog.OBJ_TALK_TO_MOM)
	var sendoffs := [
		"Monday is a fresh start. Take your time.",
		"Tuesday brings another chance to follow your curiosity.",
		"Make Wednesday your own, one small step at a time.",
		"Thursday is a good day to notice how far you've come.",
		"Have a thoughtful Friday, and remember to pace yourself.",
		"Saturday can be for exploring at your own speed.",
		"A quiet Sunday is still a good day to make progress.",
	]
	var weekday := academics.weekday_for_day(day)
	var progress := "You have not studied today yet; leave a little time for your notebook."
	if last_study_day == day:
		progress = "I hear you already studied today—well done."
	elif last_class_day == day:
		progress = "You already made it to class today; keep that good rhythm."
	var energy_note := "You have plenty of energy for the day."
	if energy <= 20:
		energy_note = "You look low on energy; please rest or stop for a meal."
	elif energy <= 45:
		energy_note = "Keep an eye on your energy and take a break when you need one."
	var stress_note := "Your stress is staying manageable."
	if stats.stress >= 60:
		stress_note = "You seem stressed; take a quiet moment between classes."
	elif stats.stress >= 30:
		stress_note = "A little breathing room may help with the stress."
	var standing_note := "Your academic standing is steady."
	if stats.grade_standing >= StudentStats.EXCELLENT_MINIMUM:
		standing_note = "Excellent Standing—I'm proud of the care you're putting into school."
	elif stats.grade_standing < StudentStats.GOOD_MINIMUM:
		standing_note = "You're on %s; your standing needs care, but you can build it back one class at a time." % stats.standing_label()
	var items_note := "Remember to pack your Student ID and notebook before you leave."
	if inventory.has("student_id") and inventory.has("notebook"):
		items_note = "You have your Student ID and notebook with you—you're ready to go."
	elif inventory.has("student_id"):
		items_note = "Your Student ID is ready; don't forget your notebook."
	elif inventory.has("notebook"):
		items_note = "Your notebook is packed; remember to bring your Student ID."
	var sendoff: String = sendoffs[posmod(day - 1, sendoffs.size())]
	return "Mom: Happy %s! Here's ₱250 for today. %s %s %s %s %s" % [
		weekday,
		sendoff,
		progress,
		energy_note,
		stress_note,
		standing_note + " " + items_note,
	] + note

func collect_notebook() -> String:
	if inventory.has("notebook"):
		return "Your notebook is already in your backpack."
	if not inventory.add("notebook"):
		return "Your backpack is full. The notebook stays on the desk."
	return "Notebook added to your backpack. Take it to the study desk in the Main Building lounge."

func collect_student_id() -> String:
	if inventory.has("student_id"):
		return "Your Student ID is already in your backpack."
	if not inventory.add("student_id"):
		return "Your backpack is full. Your Student ID stays on the bedside table."
	var note := _apply_quest_progress(QuestLog.FIRST_DAY, QuestLog.OBJ_PICK_UP_ID)
	return "Student ID added to your backpack. Keep it with you on campus." + note

func use_item(item_id: String) -> String:
	if not inventory.has(item_id):
		return "That item is not in your backpack."
	if item_id == "notebook":
		return study()
	if item_id in ["laptop", "calculator", "charger", "wallet"]:
		if item_id in ["laptop", "calculator"] and (location == "campus" or is_campus_room(location)) and not can_enter_campus():
			return "Bring your Student ID or today's temporary pass before practicing on campus."
		var prev_prog := equipment.programming_xp
		var prev_math := equipment.mathematics_xp
		var message := equipment.use(item_id, location, day, money)
		if equipment.programming_xp > prev_prog:
			skills.add("programming", equipment.programming_xp - prev_prog)
		if equipment.mathematics_xp > prev_math:
			skills.add("math", equipment.mathematics_xp - prev_math)
		return message
	return inventory.definition(item_id).get("message", "You inspect the item.")

func collect_equipment(item_id: String) -> String:
	return equipment.collect(item_id, location)

func store_item(item_id: String) -> String:
	return equipment.store(item_id, location)

func travel(destination: String) -> bool:
	if [location, destination] not in [["home", "intramuros"], ["intramuros", "home"]] or money < BUS_FARE:
		return false
	money -= BUS_FARE
	commuting_xp += 5
	location = destination
	if destination == "intramuros":
		_apply_quest_progress(QuestLog.FIRST_DAY, QuestLog.OBJ_RIDE_BUS)
	return true

func walk_to(destination: String) -> bool:
	if [location, destination] not in [["intramuros", "campus"], ["campus", "intramuros"]]:
		return false
	location = destination
	if destination == "campus" and can_enter_campus():
		_apply_quest_progress(QuestLog.FIRST_DAY, QuestLog.OBJ_ENTER_CAMPUS)
	return true

func enter_room(room_id: String) -> bool:
	if not is_campus_room(room_id) or location != "campus" or not can_enter_campus():
		return false
	location = room_id
	_apply_quest_progress(QuestLog.FIRST_DAY, QuestLog.OBJ_ENTER_CAMPUS)
	if room_id == "programming_lab":
		_apply_quest_progress(QuestLog.HELLO_WORLD, QuestLog.OBJ_ENTER_PROGRAMMING_LAB)
	return true

func leave_room() -> bool:
	if not is_campus_room(location):
		return false
	location = "campus"
	return true

func enter_classroom() -> bool:
	return enter_room("classroom")

func leave_classroom() -> bool:
	return leave_room() if location == "classroom" else false

func attend_class() -> String:
	if location != "classroom":
		return "Meet the professor in the Main Building classroom."
	if not can_enter_campus():
		return "Bring your Student ID or today's temporary pass before joining class."
	if last_class_day == day:
		return "You've joined today's lesson. Feel free to look around or explore campus."
	if energy < CLASS_ENERGY:
		return "You're too tired for class. Head home and rest first."
	energy -= CLASS_ENERGY
	academic_xp += CLASS_XP
	last_class_day = day
	stats.adjust_standing(AcademicState.CLASS_STANDING_GAIN)
	if not academics.next_unattended_class(day, "classroom").is_empty():
		academics.attend_scheduled_class(day, "classroom", energy + CLASS_ENERGY)
	return "You try a paper glider with the class and compare how far it travels. Lesson complete! +15 academic XP · −5 energy. You're free to explore." + _apply_low_energy_note()

func attend_room_class() -> String:
	if not is_campus_room(location):
		return "Enter a campus classroom, lab, or the library to attend scheduled classes."
	if not can_enter_campus():
		return "Bring your Student ID or today's temporary pass before joining class."
	var result := academics.attend_scheduled_class(day, location, energy)
	if not bool(result.get("ok", false)):
		return String(result.get("message", "No class is scheduled here right now."))
	energy -= int(result["energy_cost"])
	skills.add(String(result["skill"]), int(result["xp_reward"]))
	stats.adjust_standing(int(result["standing_delta"]))
	return String(result["message"]) + _apply_low_energy_note()

func study() -> String:
	if location != "campus" and not is_campus_room(location):
		return "The study desk is on campus."
	if not can_enter_campus():
		return "Campus entry needs your Student ID or today's temporary pass. Visit the guard or Admin Office first."
	if not inventory.has("notebook"):
		return "You need your notebook. Pick it up from the desk at home."
	if energy < STUDY_ENERGY:
		return "You're too tired to study. Head home and sleep to recover energy."
	energy -= STUDY_ENERGY
	academic_xp += STUDY_XP
	last_study_day = day
	var quest_note := _apply_quest_progress(QuestLog.FIRST_DAY, QuestLog.OBJ_STUDY)
	return "Study complete! +10 academic XP · −10 energy. You can explore, study again, or take the bus home." + _apply_low_energy_note() + quest_note

func buy_meal() -> String:
	if location != "cafeteria":
		return "Visit the campus Cafeteria to buy a meal."
	if not can_enter_campus():
		return "Bring your Student ID or today's temporary pass to use the Cafeteria."
	if energy >= MAX_ENERGY:
		return "You're already at full energy. Save your ₱%d for later." % StudentStats.MEAL_PRICE
	if money < StudentStats.MEAL_PRICE:
		return "A cafeteria meal costs ₱%d, and you have ₱%d." % [StudentStats.MEAL_PRICE, money]
	money -= StudentStats.MEAL_PRICE
	var before := energy
	energy = mini(MAX_ENERGY, energy + StudentStats.MEAL_ENERGY_RECOVERY)
	var gained := energy - before
	skills.add("finance", StudentStats.MEAL_FINANCE_XP)
	return "You enjoy a hot cafeteria meal! +%d energy · +%d finance XP · −₱%d." % [gained, StudentStats.MEAL_FINANCE_XP, StudentStats.MEAL_PRICE]

func practice_programming_lab() -> String:
	if location != "programming_lab":
		return "Head to the Programming Lab to use the workstations."
	if not can_enter_campus():
		return "Bring your Student ID or today's temporary pass to use the Programming Lab."
	if energy < LAB_ENERGY:
		return "You're too tired to code right now. Eat at the Cafeteria or sleep at home."
	energy -= LAB_ENERGY
	skills.add("programming", LAB_XP)
	var quest_note := _apply_quest_progress(QuestLog.HELLO_WORLD, QuestLog.OBJ_PRACTICE_PROGRAMMING)
	return "You build and test a campus utility script. +%d programming XP · −%d energy." % [LAB_XP, LAB_ENERGY] + _apply_low_energy_note() + quest_note

func practice_electronics_lab() -> String:
	if location != "electronics_lab":
		return "Head to the Electronics Lab to use the workbenches."
	if not can_enter_campus():
		return "Bring your Student ID or today's temporary pass to use the Electronics Lab."
	if energy < LAB_ENERGY:
		return "You're too tired for circuit work. Eat at the Cafeteria or sleep at home."
	energy -= LAB_ENERGY
	skills.add("electronics", LAB_XP)
	return "You wire and verify a sensor breadboard. +%d electronics XP · −%d energy." % [LAB_XP, LAB_ENERGY] + _apply_low_energy_note()

func practice_chemistry_lab() -> String:
	if location != "chemistry_lab":
		return "Head to the Chemistry Lab (N401) to use the wet lab benches."
	if not can_enter_campus():
		return "Bring your Student ID or today's temporary pass to use the Chemistry Lab."
	if energy < LAB_ENERGY:
		return "You're too tired for chemistry lab work. Eat at the Cafeteria or sleep at home."
	energy -= LAB_ENERGY
	skills.add("science", LAB_XP)
	return "You complete a titration and log reagent measurements. +%d science XP · −%d energy." % [LAB_XP, LAB_ENERGY] + _apply_low_energy_note()

func practice_physics_lab() -> String:
	if location != "physics_lab":
		return "Head to the Physics Lab (W312) to use the apparatus benches."
	if not can_enter_campus():
		return "Bring your Student ID or today's temporary pass to use the Physics Lab."
	if energy < LAB_ENERGY:
		return "You're too tired for physics experiments. Eat at the Cafeteria or sleep at home."
	energy -= LAB_ENERGY
	skills.add("science", LAB_XP)
	return "You measure motion and optics trials on the lab track. +%d science XP · −%d energy." % [LAB_XP, LAB_ENERGY] + _apply_low_energy_note()

func whiteboard_data(course := "") -> Dictionary:
	if not can_enter_campus() or not whiteboard.has_whiteboard(location):
		return {}
	var courses := whiteboard.courses_for_room(location)
	if courses.is_empty():
		return {}
	var weekday := academics.weekday_for_day(day)
	var active_course := course if course in courses else whiteboard.default_course_for_room(location, weekday)
	var problem := whiteboard.current_problem(active_course, day)
	var course_entries: Array[Dictionary] = []
	for entry_id in courses:
		course_entries.append({
			"id": entry_id,
			"label": whiteboard.course_label(entry_id),
			"bonus_claimed": whiteboard.is_daily_bonus_claimed(entry_id, day),
		})
	var bonus_claimed := whiteboard.is_daily_bonus_claimed(active_course, day)
	var skill := whiteboard.skill_for_course(active_course)
	return {
		"room": location,
		"room_nature": whiteboard.room_nature(location),
		"courses": course_entries,
		"active_course": active_course,
		"course_label": whiteboard.course_label(active_course),
		"skill": skill,
		"problem": problem,
		"bonus_claimed": bonus_claimed,
		"daily_xp_reward": WhiteboardState.DAILY_XP_REWARD,
		"solved_count": whiteboard.solved_count(active_course),
		"total_count": whiteboard.total_count(active_course),
	}

func submit_whiteboard_answer(course: String, choice_index: int) -> Dictionary:
	if not can_enter_campus() or not whiteboard.has_whiteboard(location):
		return {
			"ok": false,
			"correct": false,
			"xp_reward": 0,
			"skill": "",
			"daily_bonus_awarded": false,
			"message": "Bring your Student ID or today's temporary pass to use the classroom whiteboard.",
		}
	if not (course in whiteboard.courses_for_room(location)):
		return {
			"ok": false,
			"correct": false,
			"xp_reward": 0,
			"skill": "",
			"daily_bonus_awarded": false,
			"message": "That course is not on this room's whiteboard.",
		}
	var result := whiteboard.submit_answer(course, day, choice_index)
	var reward := int(result.get("xp_reward", 0))
	if reward > 0:
		skills.add(String(result["skill"]), reward)
	return result

func next_whiteboard_problem(course: String) -> Dictionary:
	if not can_enter_campus() or not whiteboard.has_whiteboard(location):
		return {}
	if not (course in whiteboard.courses_for_room(location)):
		return {}
	whiteboard.advance_problem(course, day)
	return whiteboard_data(course)

func whiteboard_wall_summary(active_course := "") -> Dictionary:
	if not whiteboard.has_whiteboard(location):
		return {}
	return whiteboard.board_summary(location, day, academics.weekday_for_day(day), active_course)

func study_library() -> String:
	if location != "library":
		return "Head to the Library for quiet study."
	if not can_enter_campus():
		return "Bring your Student ID or today's temporary pass to study in the Library."
	if energy < LIBRARY_STUDY_ENERGY:
		return "You're too tired to focus in the Library. Eat at the Cafeteria or sleep at home."
	energy -= LIBRARY_STUDY_ENERGY
	skills.add("academics", LIBRARY_STUDY_XP)
	skills.add("discipline", LIBRARY_DISCIPLINE_XP)
	last_study_day = day
	var quest_note := _apply_quest_progress(QuestLog.FIRST_DAY, QuestLog.OBJ_STUDY)
	return "Quiet Library study complete! +%d academic XP · +%d discipline XP · −%d energy." % [LIBRARY_STUDY_XP, LIBRARY_DISCIPLINE_XP, LIBRARY_STUDY_ENERGY] + _apply_low_energy_note() + quest_note

func submit_assignment() -> String:
	if location != "library":
		return "Submit assignments at the Library drop-box."
	if not can_enter_campus():
		return "Bring your Student ID or today's temporary pass to submit assignments."
	var result := academics.submit_next_assignment(day, energy)
	if not bool(result.get("ok", false)):
		return String(result.get("message", "No assignments are ready to submit right now."))
	energy -= int(result["energy_cost"])
	skills.add(String(result["skill"]), int(result["xp_reward"]))
	stats.adjust_standing(int(result["standing_delta"]))
	return String(result["message"]) + _apply_low_energy_note()

func exam_prompt() -> Dictionary:
	if not is_campus_room(location):
		return {"available": false, "message": "Enter Classroom 101 or the Programming Lab to take a scheduled exam."}
	if not can_enter_campus():
		return {"available": false, "message": "Bring your Student ID or today's temporary pass before taking an exam."}
	var exam := academics.available_exam(day, location)
	if exam.is_empty():
		return {"available": false, "message": "No exam is open in this room today. Check your Student Planner (P) for dates."}
	var cost := int(exam["energy_cost"])
	if energy < cost:
		return {"available": false, "message": "You're too tired to take %s. It requires %d energy." % [exam["title"], cost]}
	var current_xp := skills.get_xp(String(exam["skill"]))
	return {
		"available": true,
		"message": academics.readiness_prompt(exam, current_xp),
		"exam": exam,
	}

func attempt_room_exam() -> String:
	if not is_campus_room(location):
		return "Enter Classroom 101 or the Programming Lab to take an exam."
	if not can_enter_campus():
		return "Bring your Student ID or today's temporary pass before taking an exam."
	var exam := academics.available_exam(day, location)
	if exam.is_empty():
		return "No exam is open in this room today."
	var current_xp := skills.get_xp(String(exam["skill"]))
	var result := academics.attempt_exam(day, location, current_xp, energy)
	if not bool(result.get("ok", false)):
		return String(result.get("message", "Unable to take exam right now."))
	energy -= int(result["energy_cost"])
	if int(result["xp_reward"]) > 0:
		skills.add(String(result["skill"]), int(result["xp_reward"]))
	stats.adjust_standing(int(result["standing_delta"]))
	if int(result["stress_delta"]) > 0:
		stats.add_stress(int(result["stress_delta"]))
	return String(result["message"]) + _apply_low_energy_note()

func should_show_alex_calculator() -> bool:
	return quests.is_active(QuestLog.LOST_CALCULATOR) and not inventory.has("alex_calculator") and not quests.is_objective_done(QuestLog.LOST_CALCULATOR, QuestLog.OBJ_PICK_UP_CALCULATOR)

func pickup_alex_calculator() -> String:
	if location != "library":
		return "Alex's calculator is inside the Library."
	if not can_enter_campus():
		return "Bring your Student ID or today's temporary pass to enter the Library."
	if not quests.is_active(QuestLog.LOST_CALCULATOR):
		return "A forgotten scientific calculator sits on the table. You leave it where it is."
	if inventory.has("alex_calculator") or quests.is_objective_done(QuestLog.LOST_CALCULATOR, QuestLog.OBJ_PICK_UP_CALCULATOR):
		return "You already picked up Alex's calculator."
	if not inventory.add("alex_calculator"):
		return "Your backpack is full. Free a slot before picking up Alex's calculator."
	_apply_quest_progress(QuestLog.LOST_CALCULATOR, QuestLog.OBJ_PICK_UP_CALCULATOR)
	return "Picked up Alex's Calculator! Return it to Alex in the campus forecourt."

func talk_to_alex() -> String:
	if location != "campus":
		return "Alex hangs out in the campus forecourt."
	if not can_enter_campus():
		return "Enter campus through the Muralla gate first."
	if not met_alex:
		met_alex = true
		skills.add("social", QuestLog.CLASSMATE_SOCIAL_XP)
		quests.start_quest(QuestLog.LOST_CALCULATOR)
		return "Alex: Hey! Good to meet another student. I left my scientific calculator in the Library — could you grab it for me? +%d social XP · Quest started: Lost Calculator." % QuestLog.CLASSMATE_SOCIAL_XP
	if quests.is_active(QuestLog.LOST_CALCULATOR):
		if inventory.has("alex_calculator"):
			inventory.remove("alex_calculator")
			var quest_note := _apply_quest_progress(QuestLog.LOST_CALCULATOR, QuestLog.OBJ_RETURN_CALCULATOR)
			return "Alex: You found my calculator! Huge thanks — stop by anytime if you want to help debug code for ₱%d." % QuestLog.SIDE_HUSTLE_MONEY + quest_note
		return "Alex: Still looking for my calculator? Check the reading tables inside the Library."
	if last_side_hustle_day == day:
		return "Alex: Thanks for helping debug my project today! Come back tomorrow for the next task."
	if energy < QuestLog.SIDE_HUSTLE_ENERGY:
		return "Alex: You look too tired to debug right now. Eat at the Cafeteria or sleep first."
	energy -= QuestLog.SIDE_HUSTLE_ENERGY
	money += QuestLog.SIDE_HUSTLE_MONEY
	skills.add("programming", QuestLog.SIDE_HUSTLE_PROGRAMMING_XP)
	skills.add("finance", QuestLog.SIDE_HUSTLE_FINANCE_XP)
	last_side_hustle_day = day
	return "Alex: Great catch on that bug! Here's ₱%d for helping out. +%d programming XP · +%d finance XP · −%d energy." % [
		QuestLog.SIDE_HUSTLE_MONEY,
		QuestLog.SIDE_HUSTLE_PROGRAMMING_XP,
		QuestLog.SIDE_HUSTLE_FINANCE_XP,
		QuestLog.SIDE_HUSTLE_ENERGY,
	] + _apply_low_energy_note()

func walk_home() -> void:
	location = "home"

func sleep() -> String:
	if location != "home":
		return "Head home to sleep."
	day += 1
	temporary_pass_day = 0
	energy = MAX_ENERGY
	health_xp += 10
	var notes := PackedStringArray()
	var overdue := academics.resolve_overdue_on_new_day(day)
	if int(overdue["missed_count"]) > 0:
		stats.add_stress(int(overdue["stress_delta"]))
		stats.adjust_standing(int(overdue["standing_delta"]))
		notes.append(String(overdue["message"]))
	var recovery := stats.apply_sleep_recovery()
	if int(recovery["stress_recovered"]) > 0:
		notes.append("Stress eased by %d." % int(recovery["stress_recovered"]))
	if int(recovery["recognition_bonus"]) > 0:
		money += int(recovery["recognition_bonus"])
		notes.append("Excellent Standing recognition bonus: +₱%d." % int(recovery["recognition_bonus"]))
	var message := "Good morning! Day %d (%s) begins. Energy restored. Mom has a new allowance for you." % [day, academics.weekday_for_day(day)]
	if not notes.is_empty():
		message += " " + " ".join(notes)
	return message

func format_skills() -> String:
	var lines := PackedStringArray()
	lines.append("Student Status")
	lines.append("  Energy: %d / %d" % [energy, MAX_ENERGY])
	lines.append("  Stress: %d / %d" % [stats.stress, StudentStats.MAX_STRESS])
	lines.append("  Standing: %s (%d/100)" % [stats.standing_label(), stats.grade_standing])
	lines.append("  %s" % stats.standing_feedback())
	lines.append("")
	lines.append("Skills (Total XP: %d)" % skills.total_xp())
	for skill: String in SkillTracker.TRACKED_SKILLS:
		lines.append("  %s: %d XP" % [skill.capitalize(), skills.get_xp(skill)])
	return "\n".join(lines)

func planner_data() -> Dictionary:
	return {
		"header": "Day %d (%s) · %s (%d) · Energy %d/100 · Stress %d/100 · ₱%d" % [
			day,
			academics.weekday_for_day(day),
			stats.standing_label(),
			stats.grade_standing,
			energy,
			stats.stress,
			money,
		],
		"schedule": academics.format_schedule(day),
		"tasks": academics.format_tasks(day, skills.all()),
		"quests": quests.format_quests(),
		"skills": format_skills(),
	}

func objective() -> String:
	if location == "classroom":
		if last_class_day == day:
			return "Today's lesson is done. Take an open exam, explore the room, or return to the lounge."
		return "Try the professor's lesson, check the exam desk, or use the doorway to return to the lounge."
	if location == "cafeteria":
		return "Buy a ₱50 meal to restore energy, or return to the campus courtyard."
	if location == "programming_lab":
		return "Practice at a workstation, attend scheduled class, check the exam terminal, or return to campus."
	if location == "electronics_lab":
		return "Practice at a workbench, attend scheduled class, solve the whiteboard, or return to campus."
	if location == "chemistry_lab":
		return "Run a titration at the wet bench, attend Chemistry lab, solve the whiteboard, or return to campus."
	if location == "physics_lab":
		return "Run experiments at the apparatus bench, attend Physics lab, solve the whiteboard, or return to campus."
	if location == "library":
		return "Study quietly, submit due assignments, or return to campus."
	if location == "intramuros":
		return "Explore the plaza and wall walk. Follow the campus signs, or return to the bus stop for home."
	if location == "campus":
		if not can_enter_campus():
			return "Visit the guard at Muralla, or the Admin Office outside the gate for today's pass."
		if last_study_day == day:
			return "Walk back to Intramuros for the bus stop when you're ready to go home."
		if not inventory.has("notebook"):
			return "Explore campus, visit labs/library/cafeteria, or join a lesson in Classroom 101."
		return "Explore campus, join classes or labs, or study at the desk in the Main Building lounge."
	if last_study_day == day:
		return "Your study is done. Sleep in your bed to start the next day."
	if last_allowance_day != day:
		return "Talk to Mom for today's allowance."
	if not inventory.has("notebook"):
		return "Pick up your notebook from the desk."
	if not inventory.has("student_id"):
		return "Your Student ID is on the bedroom bedside table. Bring it to campus."
	return "The bus stop outside takes you to Intramuros for ₱20. Follow the street to campus."

func _apply_quest_progress(quest_id: String, objective_id: String) -> String:
	var result := quests.complete_objective(quest_id, objective_id)
	if bool(result.get("completed_quest", false)):
		skills.add(String(result["reward_skill"]), int(result["reward_xp"]))
		return " " + String(result["message"])
	return ""

func _apply_low_energy_note() -> String:
	var added := stats.apply_low_energy_stress(energy)
	if added > 0:
		return " Low energy! +%d Stress." % added
	return ""
