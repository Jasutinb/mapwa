extends "res://tests/support/exploration_test_base.gd"
## Focused model coverage for Mom's rotating daily send-offs.

const DaySession = preload("res://scripts/day_session.gd")

func run() -> void:
	var session = DaySession.new()
	session.energy = 18
	session.stats.stress = 75
	session.stats.grade_standing = 45
	session.last_study_day = 1
	session.inventory.add("student_id")
	session.inventory.add("notebook")
	var monday: String = session.collect_allowance()
	check(monday.contains("Monday") and monday.contains("studied"), "Monday's send-off reflects the weekday and completed study")
	check(monday.to_lower().contains("low on energy") and monday.to_lower().contains("stress") and monday.contains("Probation"), "The send-off responds to energy, stress, and low standing")
	check(monday.contains("Student ID") and monday.contains("notebook"), "The send-off recognizes carried ID and notebook")
	var repeat_message: String = session.collect_allowance()
	check(session.money == 250 and repeat_message.contains("already"), "Repeated allowance conversations never duplicate money")
	session.day = 2
	session.energy = 80
	session.stats.stress = 5
	session.stats.grade_standing = 95
	session.last_study_day = 0
	session.inventory.remove("student_id")
	session.inventory.remove("notebook")
	var tuesday: String = session.collect_allowance()
	check(tuesday.contains("Tuesday") and tuesday != monday, "The next day's send-off rotates and uses its weekday")
	check(tuesday.contains("Excellent Standing") and tuesday.contains("not studied"), "The send-off responds to standing and incomplete study")
	check(tuesday.contains("Student ID") and tuesday.contains("notebook"), "The send-off reminds the student about missing carried items")
	check(session.money == 500, "Allowance is added exactly once on each new day")
	finish()