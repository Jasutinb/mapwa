extends "res://tests/support/exploration_test_base.gd"
## Classroom travel and attendance use a fresh session for every named case.

const Session = preload("res://scripts/day_session.gd")

func run() -> void:
	test_entry_requires_campus_and_current_admission()
	test_portals_are_free_and_preserve_progress()
	test_lesson_awards_once_per_day_without_notebook()
	test_rejected_lessons_have_no_partial_effects()
	test_next_day_restores_lesson_availability()
	test_notebook_study_inside_classroom()
	test_classroom_cannot_use_other_travel_actions()
	finish()

func test_entry_requires_campus_and_current_admission() -> void:
	var session := Session.new()
	session.inventory.add("student_id")
	check(not session.enter_classroom() and session.location == "home", "An ID cannot enter Classroom 101 directly from home")
	session.location = "campus"
	session.inventory.remove("student_id")
	check(not session.enter_classroom() and session.location == "campus", "Classroom entry rejects a student without campus admission")
	session.temporary_pass_day = session.day
	check(session.enter_classroom() and session.location == "classroom", "Today's temporary pass permits classroom entry")
	check(session.leave_classroom() and session.location == "campus", "Classroom exit returns to campus")
	session.day += 1
	check(not session.enter_classroom() and session.location == "campus", "Yesterday's pass cannot enter Classroom 101")

func test_portals_are_free_and_preserve_progress() -> void:
	var session := Session.new()
	session.location = "campus"
	session.inventory.add("student_id")
	session.energy = 70
	session.academic_xp = 30
	for _i in range(3):
		session.enter_classroom()
		session.leave_classroom()
	check(session.location == "campus" and session.money == 0 and session.commuting_xp == 0, "Repeated classroom travel has no fare or commuting reward")
	check(session.energy == 70 and session.academic_xp == 30 and session.inventory.has("student_id"), "Classroom travel retains energy, academic progress, and ID")
	check(not session.leave_classroom() and session.location == "campus", "Leaving while already outside cannot change location")

func test_lesson_awards_once_per_day_without_notebook() -> void:
	var session := Session.new()
	session.location = "campus"
	session.inventory.add("student_id")
	session.enter_classroom()
	var message: String = session.attend_class()
	check(session.academic_xp == 15 and session.energy == 95 and session.last_class_day == 1, "Hands-on attendance grants 15 academic XP and costs five energy")
	check(message.contains("15") and session.inventory.size() == 1, "Lesson feedback explains its reward without requiring a notebook pickup")
	session.attend_class()
	check(session.academic_xp == 15 and session.energy == 95, "Repeated attendance on the same day cannot duplicate the reward or energy cost")

func test_rejected_lessons_have_no_partial_effects() -> void:
	var session := Session.new()
	session.inventory.add("student_id")
	session.attend_class()
	check(session.last_class_day == 0 and session.academic_xp == 0 and session.energy == 100, "A lesson request at home has no academic or energy effect")
	session.location = "classroom"
	session.inventory.remove("student_id")
	session.attend_class()
	check(session.last_class_day == 0 and session.academic_xp == 0 and session.energy == 100, "A forced classroom location cannot bypass admission for attendance")
	session.inventory.add("student_id")
	session.energy = 4
	session.attend_class()
	check(session.last_class_day == 0 and session.academic_xp == 0 and session.energy == 4, "Insufficient energy rejects attendance without consuming its daily availability")
	session.energy = 5
	session.attend_class()
	check(session.last_class_day == 1 and session.academic_xp == 15 and session.energy == 0, "Exactly five energy is sufficient for the lesson")

func test_next_day_restores_lesson_availability() -> void:
	var session := Session.new()
	session.location = "campus"
	session.inventory.add("student_id")
	session.enter_classroom()
	session.attend_class()
	session.leave_classroom()
	session.walk_home()
	session.sleep()
	session.location = "campus"
	session.enter_classroom()
	session.attend_class()
	check(session.day == 2 and session.last_class_day == 2 and session.academic_xp == 30 and session.energy == 95, "Sleeping enables a fresh daily lesson while retaining previous progress")

func test_classroom_cannot_use_other_travel_actions() -> void:
	var session := Session.new()
	session.location = "classroom"
	session.money = 40
	check(not session.travel("home") and not session.walk_to("intramuros") and session.location == "classroom", "Classroom has only its authored lounge exit rather than a hidden town or bus transition")
	check(session.money == 40 and session.commuting_xp == 0, "Rejected classroom travel cannot charge a fare or grant commuting XP")

func test_notebook_study_inside_classroom() -> void:
	var session := Session.new()
	session.location = "classroom"
	session.inventory.add("notebook")
	session.use_item("notebook")
	check(session.academic_xp == 0 and session.energy == 100, "Notebook use inside a forced classroom still requires campus admission")
	session.inventory.add("student_id")
	session.use_item("notebook")
	check(session.academic_xp == 10 and session.energy == 90 and session.last_class_day == 0, "Admitted classroom notebook study is available independently of the professor's daily lesson")
