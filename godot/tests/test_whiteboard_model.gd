extends "res://tests/support/exploration_test_base.gd"
## Pure unit checks for WhiteboardState and DaySession whiteboard progression.

const WhiteboardState = preload("res://scripts/whiteboard_state.gd")
const DaySession = preload("res://scripts/day_session.gd")

func run() -> void:
	test_classroom_nature_mappings()
	test_problem_bank_integrity()
	test_wrong_answer_hint_and_daily_bonus()
	test_practice_mode_and_next_day_reset()
	test_session_admission_and_skill_awards()
	test_instance_isolation()
	finish()

func test_classroom_nature_mappings() -> void:
	var state := WhiteboardState.new()
	check(state.has_whiteboard("classroom") and state.courses_for_room("classroom") == ["academics", "math", "ged"],
		"Classroom 101 hosts Lecture whiteboard courses: Academics, Math, and GED")
	check(state.has_whiteboard("chemistry_lab") and state.courses_for_room("chemistry_lab") == ["chemistry"],
		"Chemistry Lab (N401) hosts Chemistry whiteboard problems")
	check(state.has_whiteboard("physics_lab") and state.courses_for_room("physics_lab") == ["physics"],
		"Physics Lab (W312) hosts Physics whiteboard problems")
	check(state.has_whiteboard("programming_lab") and state.courses_for_room("programming_lab") == ["programming"],
		"Programming Lab (N302) hosts Programming whiteboard problems")
	check(state.has_whiteboard("electronics_lab") and state.courses_for_room("electronics_lab") == ["electronics"],
		"Electronics Lab (N305) hosts Electronics whiteboard problems")
	check(not state.has_whiteboard("library") and state.courses_for_room("library").is_empty(),
		"Library has no classroom whiteboard")
	check(not state.has_whiteboard("cafeteria") and not state.has_whiteboard("home"),
		"Non-classroom rooms have no whiteboard")
	check(state.default_course_for_room("classroom", "Monday") == "academics",
		"Classroom 101 defaults to Academics on Monday")
	check(state.default_course_for_room("classroom", "Tuesday") == "math",
		"Classroom 101 defaults to Math on Tuesday")
	check(state.default_course_for_room("classroom", "Thursday") == "ged",
		"Classroom 101 defaults to GED on Thursday")

func test_problem_bank_integrity() -> void:
	var state := WhiteboardState.new()
	var all_courses := ["academics", "math", "ged", "chemistry", "physics", "programming", "electronics"]
	for course in all_courses:
		check(state.total_count(course) == 4, "%s has 4 curated quick board problems" % course)
		for entry in WhiteboardState.PROBLEM_BANK[course]:
			var choices: Array = entry["choices"]
			var idx := int(entry["correct_index"])
			check(choices.size() == 4 and idx >= 0 and idx < 4, "%s/%s has 4 choices and valid correct_index" % [course, entry["id"]])
			check(not String(entry["title"]).is_empty() and not String(entry["prompt"]).is_empty(), "%s/%s has non-empty title and prompt" % [course, entry["id"]])
			check(not String(entry["hint"]).is_empty() and not String(entry["explanation"]).is_empty(), "%s/%s has non-empty hint and explanation" % [course, entry["id"]])

func test_wrong_answer_hint_and_daily_bonus() -> void:
	var state := WhiteboardState.new()
	var prob := state.current_problem("programming", 1)
	var correct_idx := int(prob["correct_index"])
	var wrong_idx := posmod(correct_idx + 1, 4)

	var wrong := state.submit_answer("programming", 1, wrong_idx)
	check(wrong.ok and not wrong.correct and int(wrong.choice_index) == wrong_idx and wrong.xp_reward == 0 and not wrong.daily_bonus_awarded,
		"Wrong answer reports choice_index, grants 0 XP, and does not consume daily bonus")
	check(String(wrong.message).contains("Hint:") and state.solved_count("programming") == 0,
		"Wrong answer provides problem hint without marking problem solved")
	check(not state.is_daily_bonus_claimed("programming", 1),
		"Wrong answer leaves daily bonus available")

	var right := state.submit_answer("programming", 1, correct_idx)
	check(right.ok and right.correct and int(right.choice_index) == correct_idx and right.daily_bonus_awarded and right.xp_reward == WhiteboardState.DAILY_XP_REWARD,
		"First correct answer of the day reports choice_index and awards +5 skill XP")
	check(right.skill == "programming" and state.solved_count("programming") == 1 and state.is_daily_bonus_claimed("programming", 1),
		"Correct answer records mastery count and marks daily bonus claimed")

func test_practice_mode_and_next_day_reset() -> void:
	var state := WhiteboardState.new()
	var p1 := state.current_problem("chemistry", 1)
	state.submit_answer("chemistry", 1, int(p1["correct_index"]))
	var p2 := state.advance_problem("chemistry", 1)
	check(p2["id"] != p1["id"], "advance_problem moves to a different unsolved problem")

	var practice := state.submit_answer("chemistry", 1, int(p2["correct_index"]))
	check(practice.ok and practice.correct and not practice.daily_bonus_awarded and practice.xp_reward == 0,
		"Solving another problem on the same day runs in practice mode with 0 extra XP")
	check(state.solved_count("chemistry") == 2 and String(practice.message).contains("Practice"),
		"Practice mode increments mastery count and notes practice solve")

	var p3 := state.advance_problem("chemistry", 2)
	var day2 := state.submit_answer("chemistry", 2, int(p3["correct_index"]))
	check(day2.ok and day2.correct and day2.daily_bonus_awarded and day2.xp_reward == WhiteboardState.DAILY_XP_REWARD,
		"A new day restores the daily whiteboard bonus while preserving solved mastery count")
	check(state.solved_count("chemistry") == 3 and day2.skill == "science",
		"Chemistry whiteboard awards science XP and retains cumulative mastery")

func test_session_admission_and_skill_awards() -> void:
	var session := DaySession.new()
	session.location = "chemistry_lab"
	check(session.whiteboard_data().is_empty(), "Unadmitted student cannot open whiteboard data")
	var blocked := session.submit_whiteboard_answer("chemistry", 0)
	check(not blocked.ok and session.skills.get_xp("science") == 0, "Unadmitted student cannot earn whiteboard XP")

	session.inventory.add("student_id")
	var chem_data := session.whiteboard_data()
	check(not chem_data.is_empty() and chem_data["active_course"] == "chemistry", "Admitted student receives Chemistry Lab whiteboard data")
	var chem_wrong_course := session.submit_whiteboard_answer("programming", 0)
	check(not chem_wrong_course.ok, "Cannot submit a course that does not belong to the current room")

	var chem_idx := int(chem_data["problem"]["correct_index"])
	var energy_before := session.energy
	var chem_res := session.submit_whiteboard_answer("chemistry", chem_idx)
	check(chem_res.correct and session.skills.get_xp("science") == 5 and session.energy == energy_before,
		"Solving Chemistry whiteboard awards +5 science XP at 0 energy cost")

	session.location = "classroom"
	var ged_data := session.whiteboard_data("ged")
	var ged_res := session.submit_whiteboard_answer("ged", int(ged_data["problem"]["correct_index"]))
	check(ged_res.correct and session.skills.get_xp("academics") == 5,
		"Solving GED whiteboard in Classroom 101 awards +5 academics XP")

	var math_data := session.whiteboard_data("math")
	var math_res := session.submit_whiteboard_answer("math", int(math_data["problem"]["correct_index"]))
	check(math_res.correct and session.skills.get_xp("math") == 5,
		"Solving Math whiteboard in Classroom 101 awards +5 math XP")

	var summary := session.whiteboard_wall_summary("math")
	check(bool(summary.get("solved", false)) and String(summary.get("problem_prompt", "")) == String(math_data["problem"]["prompt"]),
		"3D wall summary includes live problem prompt and solved state")

func test_instance_isolation() -> void:
	var a := WhiteboardState.new()
	var b := WhiteboardState.new()
	var prob := a.current_problem("physics", 1)
	a.submit_answer("physics", 1, int(prob["correct_index"]))
	check(b.solved_count("physics") == 0 and not b.is_daily_bonus_claimed("physics", 1),
		"Separate WhiteboardState instances keep isolated progress")
