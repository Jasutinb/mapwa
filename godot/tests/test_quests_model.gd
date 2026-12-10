extends "res://tests/support/exploration_test_base.gd"
## Verify QuestLog state transitions, rewards, formatting, isolation, and Classmate Alex scene.

const QuestLog = preload("res://scripts/quest_log.gd")
const DayAction = preload("res://scripts/day_action.gd")
const ClassmateAlexScene = preload("res://scenes/classmate_alex.tscn")

func run() -> void:
	test_initial_state_and_constants()
	test_out_of_order_and_idempotent_completion()
	test_lost_calculator_lifecycle()
	test_formatting_and_active_hint()
	test_defensive_copies_and_instance_isolation()
	test_classmate_alex_scene()
	finish()

func test_initial_state_and_constants() -> void:
	var log := QuestLog.new()
	check(log.is_active(QuestLog.FIRST_DAY) and not log.is_completed(QuestLog.FIRST_DAY), "First Day at Mapúa starts active")
	check(log.is_active(QuestLog.HELLO_WORLD) and not log.is_completed(QuestLog.HELLO_WORLD), "Hello, World! starts active")
	check(not log.is_active(QuestLog.LOST_CALCULATOR) and not log.is_completed(QuestLog.LOST_CALCULATOR), "Lost Calculator starts not_started")
	check(log.active_quests().size() == 2 and log.completed_quests().is_empty(), "Initial quest log has two active quests and none completed")
	check(not log.start_quest(QuestLog.FIRST_DAY) and not log.start_quest("unknown_quest"), "Already-active and unknown quests cannot be started")
	check(
		QuestLog.SIDE_HUSTLE_MONEY == 80
		and QuestLog.SIDE_HUSTLE_PROGRAMMING_XP == 10
		and QuestLog.SIDE_HUSTLE_FINANCE_XP == 5
		and QuestLog.SIDE_HUSTLE_ENERGY == 10
		and QuestLog.CLASSMATE_SOCIAL_XP == 10,
		"Side hustle and classmate XP constants match specification"
	)

func test_out_of_order_and_idempotent_completion() -> void:
	var log := QuestLog.new()
	var unknown_res := log.complete_objective("unknown", "missing")
	check(not unknown_res.updated and not unknown_res.completed_quest and unknown_res.reward_xp == 0, "Unknown quest objective returns no-op result")

	var bad_obj := log.complete_objective(QuestLog.FIRST_DAY, "not_an_objective")
	check(not bad_obj.updated and not bad_obj.completed_quest, "Unknown objective on active quest returns no-op result")

	var first := log.complete_objective(QuestLog.FIRST_DAY, QuestLog.OBJ_STUDY)
	check(
		first.updated and not first.completed_quest and first.quest_id == QuestLog.FIRST_DAY and first.reward_xp == 0 and first.message == "",
		"Objectives can be completed out of order without completing the quest prematurely"
	)
	check(log.is_objective_done(QuestLog.FIRST_DAY, QuestLog.OBJ_STUDY), "Completed objective reports done")

	var repeat := log.complete_objective(QuestLog.FIRST_DAY, QuestLog.OBJ_STUDY)
	check(not repeat.updated and not repeat.completed_quest and repeat.reward_xp == 0, "Completing the same objective twice is idempotent")

	for obj_id in [QuestLog.OBJ_ENTER_CAMPUS, QuestLog.OBJ_TALK_TO_MOM, QuestLog.OBJ_RIDE_BUS]:
		var step := log.complete_objective(QuestLog.FIRST_DAY, obj_id)
		check(step.updated and not step.completed_quest, "Intermediate objective '%s' updates without finishing quest" % obj_id)

	var final_step := log.complete_objective(QuestLog.FIRST_DAY, QuestLog.OBJ_PICK_UP_ID)
	check(
		final_step.updated
		and final_step.completed_quest
		and final_step.quest_id == QuestLog.FIRST_DAY
		and final_step.reward_skill == "discipline"
		and final_step.reward_xp == 5
		and final_step.message == "Quest complete: %s! +5 discipline XP." % final_step.title,
		"Final remaining objective completes First Day quest and returns reward payload once"
	)
	check(log.is_completed(QuestLog.FIRST_DAY) and not log.is_active(QuestLog.FIRST_DAY), "Completed quest transitions out of active state")

	var duplicate := log.complete_objective(QuestLog.FIRST_DAY, QuestLog.OBJ_PICK_UP_ID)
	check(not duplicate.updated and not duplicate.completed_quest and duplicate.reward_xp == 0, "Reward never duplicates after quest completion")

func test_lost_calculator_lifecycle() -> void:
	var log := QuestLog.new()
	var premature := log.complete_objective(QuestLog.LOST_CALCULATOR, QuestLog.OBJ_PICK_UP_CALCULATOR)
	check(
		not premature.updated and not premature.completed_quest and not log.is_objective_done(QuestLog.LOST_CALCULATOR, QuestLog.OBJ_PICK_UP_CALCULATOR),
		"Lost Calculator rejects objective completion before start_quest"
	)
	check(log.start_quest(QuestLog.LOST_CALCULATOR) and log.is_active(QuestLog.LOST_CALCULATOR), "start_quest activates Lost Calculator")
	check(not log.start_quest(QuestLog.LOST_CALCULATOR), "start_quest cannot restart an already active quest")

	var pickup := log.complete_objective(QuestLog.LOST_CALCULATOR, QuestLog.OBJ_PICK_UP_CALCULATOR)
	check(pickup.updated and not pickup.completed_quest and log.is_objective_done(QuestLog.LOST_CALCULATOR, QuestLog.OBJ_PICK_UP_CALCULATOR), "Picking up calculator marks first objective done")

	var ret := log.complete_objective(QuestLog.LOST_CALCULATOR, QuestLog.OBJ_RETURN_CALCULATOR)
	check(
		ret.updated
		and ret.completed_quest
		and ret.quest_id == QuestLog.LOST_CALCULATOR
		and ret.reward_skill == "social"
		and ret.reward_xp == 5
		and ret.message == "Quest complete: %s! +5 social XP." % ret.title,
		"Returning calculator completes Lost Calculator with +5 social XP"
	)
	check(log.is_completed(QuestLog.LOST_CALCULATOR) and not log.start_quest(QuestLog.LOST_CALCULATOR), "Completed Lost Calculator stays completed and cannot be restarted")

func test_formatting_and_active_hint() -> void:
	var log := QuestLog.new()
	check(log.active_hint() == "Pick up your Student ID.", "Initial active hint points to first incomplete objective of first active quest")

	log.complete_objective(QuestLog.FIRST_DAY, QuestLog.OBJ_PICK_UP_ID)
	check(log.active_hint() == "Talk to Mom for your allowance.", "Active hint advances to next incomplete objective")

	var partial_text := log.format_quests()
	check(
		partial_text.contains("[x] Pick up your Student ID.")
		and partial_text.contains("[ ] Talk to Mom for your allowance.")
		and partial_text.contains("Active Quests:")
		and partial_text.contains("Completed Quests:"),
		"format_quests renders checked and unchecked objectives under Active Quests"
	)

	var lab_enter := log.complete_objective(QuestLog.HELLO_WORLD, QuestLog.OBJ_ENTER_PROGRAMMING_LAB)
	var lab_practice := log.complete_objective(QuestLog.HELLO_WORLD, QuestLog.OBJ_PRACTICE_PROGRAMMING)
	check(
		lab_enter.updated and lab_practice.completed_quest and lab_practice.reward_skill == "programming" and lab_practice.reward_xp == 5,
		"Hello, World! completes with +5 programming XP"
	)

	var after_hello := log.format_quests()
	check(after_hello.contains("Hello, World! (+5 programming XP)"), "format_quests lists completed quests with reward")

	for obj_id in [QuestLog.OBJ_TALK_TO_MOM, QuestLog.OBJ_RIDE_BUS, QuestLog.OBJ_ENTER_CAMPUS, QuestLog.OBJ_STUDY]:
		log.complete_objective(QuestLog.FIRST_DAY, obj_id)
	check(log.active_hint() == "", "Active hint is empty when no active quests remain")

	log.start_quest(QuestLog.LOST_CALCULATOR)
	check(log.active_hint() == "Find Alex's calculator in the Library.", "Starting Lost Calculator updates active hint")

func test_defensive_copies_and_instance_isolation() -> void:
	var first := QuestLog.new()
	var second := QuestLog.new()

	var active_copy := first.active_quests()
	active_copy[0]["title"] = "Mutated"
	active_copy[0]["objectives"][0]["done"] = true
	active_copy.clear()
	check(
		first.active_quests().size() == 2
		and first.active_quests()[0]["title"] != "Mutated"
		and not first.is_objective_done(QuestLog.FIRST_DAY, QuestLog.OBJ_PICK_UP_ID),
		"Mutating active_quests() return values cannot corrupt internal quest state"
	)

	first.complete_objective(QuestLog.HELLO_WORLD, QuestLog.OBJ_ENTER_PROGRAMMING_LAB)
	first.complete_objective(QuestLog.HELLO_WORLD, QuestLog.OBJ_PRACTICE_PROGRAMMING)
	var completed_copy := first.completed_quests()
	completed_copy[0]["reward_xp"] = 999
	completed_copy.clear()
	check(
		first.completed_quests().size() == 1 and first.completed_quests()[0]["reward_xp"] == 5,
		"Mutating completed_quests() return values cannot corrupt internal quest state"
	)

	first.start_quest(QuestLog.LOST_CALCULATOR)
	check(
		second.is_active(QuestLog.HELLO_WORLD)
		and not second.is_completed(QuestLog.HELLO_WORLD)
		and not second.is_active(QuestLog.LOST_CALCULATOR),
		"Separate QuestLog instances maintain completely isolated state"
	)

func test_classmate_alex_scene() -> void:
	var alex := ClassmateAlexScene.instantiate()
	root.add_child(alex)
	check(alex is DayAction, "classmate_alex.tscn instantiates as a DayAction")
	check(alex.action_id == "classmate_alex", "Classmate Alex has action_id 'classmate_alex'")
	check(alex.display_name == "Alex (Classmate)", "Classmate Alex has display_name 'Alex (Classmate)'")
	check(alex.is_in_group("interactable"), "Classmate Alex registers in interactable group")
	check(alex.has_node("Model/Shirt") and alex.has_node("Model/Backpack") and alex.has_node("Name"), "Classmate Alex has shirt, gold backpack, and name label")
	check(alex.get_node("Name").text == "ALEX (CLASSMATE)", "day_staff.gd updates Alex's Label3D to uppercase display_name")
	alex.free()
