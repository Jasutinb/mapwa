extends "res://tests/support/exploration_test_base.gd"
## Transport topology and rejected transitions with isolated session state.

const Session = preload("res://scripts/day_session.gd")

func run() -> void:
	test_bus_route_requires_fare()
	test_bus_cannot_skip_intramuros()
	test_walking_links_only_town_and_campus()
	test_walking_preserves_credentials_and_progress()
	test_town_rejects_campus_activities_and_sleep()
	finish()

func test_bus_route_requires_fare() -> void:
	var session := Session.new()
	session.money = 19
	check(not session.travel("intramuros") and session.location == "home" and session.money == 19 and session.commuting_xp == 0, "Insufficient outbound fare leaves all travel state unchanged")
	session.money = 20
	check(session.travel("intramuros") and session.money == 0 and session.commuting_xp == 5, "Exact outbound fare reaches town")
	check(not session.travel("home") and session.location == "intramuros" and session.commuting_xp == 5, "Broke town return cannot partially award commuting XP")

func test_bus_cannot_skip_intramuros() -> void:
	var session := Session.new()
	session.money = 40
	check(not session.travel("campus") and session.location == "home" and session.money == 40, "Outbound bus cannot skip the explorable district")
	session.location = "campus"
	check(not session.travel("home") and session.location == "campus" and session.money == 40 and session.commuting_xp == 0, "Campus bus action cannot bypass the return route to town")

func test_walking_links_only_town_and_campus() -> void:
	var session := Session.new()
	check(not session.walk_to("campus") and session.location == "home", "Home cannot walk directly into campus through a town action")
	session.location = "intramuros"
	check(session.walk_to("campus") and session.walk_to("intramuros"), "Town and campus are connected in both walking directions")
	check(not session.walk_to("intramuros") and not session.walk_to("unknown"), "Same-place and unknown walking destinations are rejected")

func test_walking_preserves_credentials_and_progress() -> void:
	var session := Session.new()
	session.location = "campus"
	session.temporary_pass_day = session.day
	session.inventory.add("student_id")
	session.energy = 70
	session.academic_xp = 30
	for _i in range(3):
		session.walk_to("intramuros")
		session.walk_to("campus")
	check(session.money == 0 and session.commuting_xp == 0 and session.energy == 70 and session.academic_xp == 30, "Repeated free walks grant no XP and cost no energy or fare")
	check(session.can_enter_campus() and session.temporary_pass_day == session.day and session.inventory.has("student_id"), "Walking preserves ID and current-day pass permissions")

func test_town_rejects_campus_activities_and_sleep() -> void:
	var session := Session.new()
	session.location = "intramuros"
	session.inventory.add("notebook")
	session.inventory.add("student_id")
	check(session.study().contains("campus") and session.academic_xp == 0 and session.energy == 100, "Town cannot study even while carrying a notebook and ID")
	check(session.visit_admin().contains("entrance") and not session.admin_checked_in and session.temporary_pass_day == 0, "Town cannot grant an admin pass or enrollment reward")
	check(session.sleep().contains("home") and session.day == 1 and session.health_xp == 0, "Town cannot advance the day through sleep")
