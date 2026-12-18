extends "res://tests/support/exploration_test_base.gd"

const AcademicState = preload("res://scripts/academic_state.gd")

func run() -> void:
	test_weekday_rotation()
	test_schedule_attendance_across_week()
	test_class_duplicate_and_low_energy_rejection()
	test_assignment_availability_and_submission()
	test_overdue_assignment_resolution_and_non_duplication()
	test_exam_availability_and_readiness_prompt()
	test_exam_pass_and_non_repeatability()
	test_exam_fail_and_retryable_pass()
	test_instance_and_copy_isolation()
	test_formatter_outputs()
	finish()

func test_weekday_rotation() -> void:
	var state := AcademicState.new()
	var expected := ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday", "Monday"]
	for i in range(expected.size()):
		var day := i + 1
		check(state.weekday_for_day(day) == expected[i], "Day %d maps to %s" % [day, expected[i]])

func test_schedule_attendance_across_week() -> void:
	var state := AcademicState.new()
	check(state.classes_for_day(1).size() == 2, "Monday has two scheduled classes")
	check(state.next_unattended_class(1, "classroom").id == "mon-academics", "Monday classroom class is Academics")
	var mon_acad := state.attend_scheduled_class(1, "classroom", 50)
	check(mon_acad.ok and mon_acad.class_id == "mon-academics" and mon_acad.course == "Academics" and mon_acad.skill == "academics", "Monday Academics attendance returns expected course metadata")
	check(mon_acad.xp_reward == AcademicState.CLASS_XP_REWARD and mon_acad.energy_cost == AcademicState.CLASS_ENERGY_COST and mon_acad.standing_delta == AcademicState.CLASS_STANDING_GAIN, "Class attendance returns configured rewards and costs")
	check(state.is_class_attended(1, "mon-academics") and not state.is_class_attended(1, "mon-programming"), "Attending one Monday class leaves the second unattended")

	var mon_prog := state.attend_scheduled_class(1, "programming_lab", 50)
	check(mon_prog.ok and mon_prog.class_id == "mon-programming" and mon_prog.skill == "programming", "Monday Programming Lab class can be attended")

	var tue_math := state.attend_scheduled_class(2, "classroom", 50)
	check(tue_math.ok and tue_math.class_id == "tue-math" and tue_math.skill == "math", "Tuesday Math class in Classroom 101 can be attended")

	var tue_phys := state.attend_scheduled_class(2, "physics_lab", 50)
	check(tue_phys.ok and tue_phys.class_id == "tue-physics" and tue_phys.skill == "science", "Tuesday Physics class in Physics Lab (W312) can be attended")

	var wed := state.attend_scheduled_class(3, "electronics_lab", 50)
	check(wed.ok and wed.class_id == "wed-electronics" and wed.skill == "electronics", "Wednesday Electronics class can be attended")

	var thu_chem := state.attend_scheduled_class(4, "chemistry_lab", 50)
	check(thu_chem.ok and thu_chem.class_id == "thu-chemistry" and thu_chem.skill == "science", "Thursday Chemistry class in Chemistry Lab (N401) can be attended")

	var thu_ged := state.attend_scheduled_class(4, "classroom", 50)
	check(thu_ged.ok and thu_ged.class_id == "thu-ged" and thu_ged.skill == "academics", "Thursday GED class in Classroom 101 can be attended")

	var lib_class := state.attend_scheduled_class(4, "library", 50)
	check(not lib_class.ok and lib_class.reason == "no_class", "Library has no scheduled classes after regrouping classrooms by nature")

	var fri := state.attend_scheduled_class(5, "classroom", 50)
	check(fri.ok and fri.class_id == "fri-academics" and fri.skill == "academics", "Friday Academics class can be attended")

	check(state.classes_for_day(6).is_empty() and state.classes_for_day(7).is_empty(), "Weekend days have no scheduled classes")
	var sat := state.attend_scheduled_class(6, "classroom", 50)
	var sun := state.attend_scheduled_class(7, "library", 50)
	check(not sat.ok and sat.reason == "no_class" and not sun.ok and sun.reason == "no_class", "Weekend attendance returns no_class")

	var wrong_room := state.attend_scheduled_class(2, "programming_lab", 50)
	check(not wrong_room.ok and wrong_room.reason == "no_class", "Wrong room on a weekday returns no_class")

	var next_mon := state.attend_scheduled_class(8, "classroom", 50)
	check(next_mon.ok and next_mon.class_id == "mon-academics", "Week 2 Monday allows attending Academics again")

func test_class_duplicate_and_low_energy_rejection() -> void:
	var state := AcademicState.new()
	var low := state.attend_scheduled_class(1, "classroom", AcademicState.CLASS_ENERGY_COST - 1)
	check(not low.ok and low.reason == "low_energy", "Low energy rejects class attendance")
	check(low.message == "You're too tired for class. Eat at the cafeteria or rest at home first.", "Low energy message matches spec")
	check(not state.is_class_attended(1, "mon-academics"), "Failed low-energy attempt does not mark class attended")

	var ok_res := state.attend_scheduled_class(1, "classroom", AcademicState.CLASS_ENERGY_COST)
	check(ok_res.ok, "Exact energy threshold succeeds for class attendance")

	var dup := state.attend_scheduled_class(1, "classroom", 100)
	check(not dup.ok and dup.reason == "already_attended", "Duplicate class attendance on the same day is rejected")
	check(state.next_unattended_class(1, "classroom").is_empty(), "No unattended class remains in classroom after attending")

func test_assignment_availability_and_submission() -> void:
	var state := AcademicState.new()
	var day1 := state.available_assignments(1)
	check(day1.size() == 1 and day1[0].id == "academics-reflection", "Day 1 makes Academics Reflection available")

	var day2 := state.available_assignments(2)
	check(day2.size() == 2 and day2[0].id == "academics-reflection" and day2[1].id == "programming-practice-sheet", "Day 2 sorts available assignments by earliest due_day")

	var low := state.submit_next_assignment(1, AcademicState.ASSIGNMENT_ENERGY_COST - 1)
	check(not low.ok and low.reason == "low_energy", "Low energy rejects assignment submission")
	check(low.message == "You're too tired to finish the assignment right now.", "Low energy assignment message matches spec")
	check(state.available_assignments(1).size() == 1, "Low energy leaves assignment active")

	var early := state.submit_next_assignment(1, 50)
	check(early.ok and early.id == "academics-reflection" and early.early_bonus == AcademicState.ASSIGNMENT_EARLY_BONUS, "Submitting before due_day grants early bonus")
	check(early.standing_delta == AcademicState.ASSIGNMENT_STANDING_GAIN + AcademicState.ASSIGNMENT_EARLY_BONUS and early.xp_reward == AcademicState.ASSIGNMENT_XP_REWARD and early.energy_cost == AcademicState.ASSIGNMENT_ENERGY_COST, "Early assignment submission returns full rewards and costs")

	var none_left := state.submit_next_assignment(1, 50)
	check(not none_left.ok and none_left.reason == "none", "Submitting when no assignments are ready returns none")

	var on_time := state.submit_next_assignment(4, 50)
	check(on_time.ok and on_time.id == "programming-practice-sheet" and on_time.early_bonus == 0 and on_time.standing_delta == AcademicState.ASSIGNMENT_STANDING_GAIN, "Submitting on due_day awards standard standing with no early bonus")

	var third := state.submit_next_assignment(5, 50)
	check(third.ok and third.id == "math-problem-set" and third.early_bonus == 0, "Final assignment submits cleanly on its due day")
	check(state.available_assignments(5).is_empty(), "No assignments remain available once all are completed")

func test_overdue_assignment_resolution_and_non_duplication() -> void:
	var state := AcademicState.new()
	var day2 := state.resolve_overdue_on_new_day(2)
	check(day2.missed_count == 0 and day2.titles.is_empty() and day2.stress_delta == 0 and day2.standing_delta == 0, "No assignments are overdue on Day 2")

	var day3 := state.resolve_overdue_on_new_day(3)
	check(day3.missed_count == 1 and day3.titles == ["Academics Reflection"], "Day 3 marks Academics Reflection as missed")
	check(day3.stress_delta == AcademicState.ASSIGNMENT_MISSED_STRESS and day3.standing_delta == -AcademicState.ASSIGNMENT_MISSED_STANDING, "Single missed assignment applies expected stress and standing penalties")

	var day4 := state.resolve_overdue_on_new_day(4)
	check(day4.missed_count == 0 and day4.stress_delta == 0 and day4.standing_delta == 0, "Subsequent sleep does not re-penalize already missed assignments")

	var day6 := state.resolve_overdue_on_new_day(6)
	check(day6.missed_count == 2 and day6.titles.size() == 2 and day6.stress_delta == 2 * AcademicState.ASSIGNMENT_MISSED_STRESS and day6.standing_delta == -2 * AcademicState.ASSIGNMENT_MISSED_STANDING, "Multiple newly overdue assignments scale penalties accurately")

	var day7 := state.resolve_overdue_on_new_day(7)
	check(day7.missed_count == 0, "Already missed assignments never trigger penalties again")

func test_exam_availability_and_readiness_prompt() -> void:
	var state := AcademicState.new()
	check(state.available_exam(4, "classroom").is_empty(), "Academics Midterm is not available before Day 5")
	var midterm := state.available_exam(5, "classroom")
	check(not midterm.is_empty() and midterm.id == "academics-midterm", "Academics Midterm is available in Classroom 101 on Day 5")
	check(state.available_exam(5, "programming_lab").is_empty(), "Programming Practical is not available before Day 6")
	check(state.available_exam(6, "programming_lab").id == "programming-practical", "Programming Practical is available in Programming Lab on Day 6")
	check(state.available_exam(6, "library").is_empty(), "Rooms without exams return empty dictionary")

	var under_prompt := state.readiness_prompt(midterm, 15)
	check("Academics Midterm" in under_prompt and "20" in under_prompt and "30" in under_prompt and "15" in under_prompt, "Underprepared readiness prompt includes title, energy cost, recommended XP, and current XP")
	check("You may fail and gain Stress — proceed anyway?" in under_prompt, "Underprepared readiness prompt includes failure warning")

	var ready_prompt := state.readiness_prompt(midterm, 30)
	check("Academics Midterm" in ready_prompt and "20" in ready_prompt and "30" in ready_prompt, "Ready prompt includes title, energy cost, and XP figures")
	check("You may fail and gain Stress — proceed anyway?" not in ready_prompt, "Ready prompt omits underprepared warning")
	check(state.readiness_prompt({}, 0) == "", "Empty exam dict produces empty readiness prompt")

func test_exam_pass_and_non_repeatability() -> void:
	var state := AcademicState.new()
	var low := state.attempt_exam(5, "classroom", 40, AcademicState.EXAM_ENERGY_COST - 1)
	check(not low.ok and low.reason == "low_energy", "Low energy rejects exam attempt")
	check(state.all_exams()[0].attempts == 0 and state.all_exams()[0].status == "pending", "Low energy does not increment exam attempts")

	var passed := state.attempt_exam(5, "classroom", 30, 50)
	check(passed.ok and passed.passed and passed.id == "academics-midterm" and passed.skill == "academics", "Meeting recommended XP passes the exam")
	check(passed.xp_reward == AcademicState.EXAM_XP_REWARD and passed.energy_cost == AcademicState.EXAM_ENERGY_COST and passed.standing_delta == AcademicState.EXAM_STANDING_PASS and passed.stress_delta == 0, "Passing exam grants expected XP, standing, energy cost, and zero stress")
	check(state.all_exams()[0].status == "passed" and state.all_exams()[0].attempts == 1, "Passed exam records status and attempt count")
	check(state.available_exam(5, "classroom").is_empty(), "Passed exam is no longer returned by available_exam")

	var repeat := state.attempt_exam(5, "classroom", 60, 100)
	check(not repeat.ok and repeat.reason == "no_exam", "Passed exam cannot be repeated")

func test_exam_fail_and_retryable_pass() -> void:
	var state := AcademicState.new()
	var failed := state.attempt_exam(6, "programming_lab", 20, 50)
	check(failed.ok and not failed.passed and failed.id == "programming-practical", "Insufficient XP fails the exam")
	check(failed.xp_reward == 0 and failed.energy_cost == AcademicState.EXAM_ENERGY_COST and failed.standing_delta == -AcademicState.EXAM_STANDING_FAIL and failed.stress_delta == AcademicState.EXAM_STRESS_FAIL, "Failed exam applies standing and stress penalties with zero XP")
	check(state.all_exams()[1].status == "pending" and state.all_exams()[1].attempts == 1, "Failed exam stays pending and increments attempts")
	check(state.available_exam(6, "programming_lab").id == "programming-practical", "Failed exam remains available for retry")

	var retry := state.attempt_exam(6, "programming_lab", 35, 20)
	check(retry.ok and retry.passed and retry.xp_reward == AcademicState.EXAM_XP_REWARD and retry.standing_delta == AcademicState.EXAM_STANDING_PASS and retry.stress_delta == 0, "Retrying exam after raising XP passes cleanly")
	check(state.all_exams()[1].status == "passed" and state.all_exams()[1].attempts == 2, "Retried pass updates status and records two total attempts")

func test_instance_and_copy_isolation() -> void:
	var first := AcademicState.new()
	var second := AcademicState.new()
	first.attend_scheduled_class(1, "classroom", 50)
	first.submit_next_assignment(1, 50)
	first.attempt_exam(5, "classroom", 40, 50)

	check(not second.is_class_attended(1, "mon-academics"), "Attendance state is isolated per AcademicState instance")
	check(second.all_assignments()[0].status == "active", "Assignment state is isolated per AcademicState instance")
	check(second.all_exams()[0].status == "pending" and second.all_exams()[0].attempts == 0, "Exam state is isolated per AcademicState instance")

	var classes := second.classes_for_day(1)
	classes[0]["course"] = "Mutated"
	var assignments := second.all_assignments()
	assignments[0]["status"] = "completed"
	var exams := second.all_exams()
	exams[0]["status"] = "passed"
	check(second.classes_for_day(1)[0].course == "Academics", "Mutating returned class copy does not mutate schedule")
	check(second.all_assignments()[0].status == "active", "Mutating returned assignment copy does not mutate state")
	check(second.all_exams()[0].status == "pending", "Mutating returned exam copy does not mutate state")

func test_formatter_outputs() -> void:
	var state := AcademicState.new()
	var before_summary := state.schedule_summary(1)
	check("Monday" in before_summary and "Academics" in before_summary and "Programming" in before_summary, "Schedule summary lists Monday classes")
	state.attend_scheduled_class(1, "classroom", 50)
	var after_summary := state.schedule_summary(1)
	check("Attended" in after_summary, "Schedule summary marks attended classes")
	check("No classes scheduled" in state.schedule_summary(6), "Weekend schedule summary reports no scheduled classes")

	var mon_sched := state.format_schedule(1)
	check("Day 1 (Monday)" in mon_sched and "[Attended]" in mon_sched and "[Upcoming]" in mon_sched and "Weekly Schedule" in mon_sched, "format_schedule shows today's attendance state and weekly overview")
	var sat_sched := state.format_schedule(6)
	check("Day 6 (Saturday)" in sat_sched and "No classes scheduled today." in sat_sched, "format_schedule handles weekend days cleanly")

	state.submit_next_assignment(1, 50)
	state.resolve_overdue_on_new_day(5)
	state.attempt_exam(6, "programming_lab", 10, 50)
	var tasks := state.format_tasks(5, {"academics": 30, "programming": 10})
	check("[Completed] Academics Reflection" in tasks, "format_tasks marks completed assignments")
	check("[Missed] Programming Practice Sheet" in tasks, "format_tasks marks missed assignments")
	check("[Due Today] Math Problem Set" in tasks, "format_tasks marks assignments due today")
	check("[Ready] Academics Midterm" in tasks and "30/30" in tasks, "format_tasks marks ready exams with XP progress")
	check("Programming Practical" in tasks and "10/35" in tasks and "Attempts: 1" in tasks, "format_tasks shows exam XP progress and attempt count")
