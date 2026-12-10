extends RefCounted
## Session-owned quest log tracking active, unstarted, and completed quests.

const FIRST_DAY := "first_day_at_mapua"
const HELLO_WORLD := "hello_world"
const LOST_CALCULATOR := "lost_calculator"

const OBJ_PICK_UP_ID := "pick_up_id"
const OBJ_TALK_TO_MOM := "talk_to_mom"
const OBJ_RIDE_BUS := "ride_bus"
const OBJ_ENTER_CAMPUS := "enter_campus"
const OBJ_STUDY := "study"
const OBJ_ENTER_PROGRAMMING_LAB := "enter_programming_lab"
const OBJ_PRACTICE_PROGRAMMING := "practice_programming"
const OBJ_PICK_UP_CALCULATOR := "pick_up_calculator"
const OBJ_RETURN_CALCULATOR := "return_calculator"

const SIDE_HUSTLE_MONEY := 80
const SIDE_HUSTLE_PROGRAMMING_XP := 10
const SIDE_HUSTLE_FINANCE_XP := 5
const SIDE_HUSTLE_ENERGY := 10
const CLASSMATE_SOCIAL_XP := 10

const STATUS_NOT_STARTED := "not_started"
const STATUS_ACTIVE := "active"
const STATUS_COMPLETED := "completed"

const QUEST_ORDER := [FIRST_DAY, HELLO_WORLD, LOST_CALCULATOR]

const QUEST_DEFINITIONS := {
	FIRST_DAY: {
		"id": FIRST_DAY,
		"title": "First Day at Mapúa",
		"status": STATUS_ACTIVE,
		"reward_skill": "discipline",
		"reward_xp": 5,
		"objectives": [
			{"id": OBJ_PICK_UP_ID, "text": "Pick up your Student ID.", "done": false},
			{"id": OBJ_TALK_TO_MOM, "text": "Talk to Mom for your allowance.", "done": false},
			{"id": OBJ_RIDE_BUS, "text": "Ride the bus to Intramuros.", "done": false},
			{"id": OBJ_ENTER_CAMPUS, "text": "Enter campus through the Muralla gate.", "done": false},
			{"id": OBJ_STUDY, "text": "Study at the desk on campus.", "done": false},
		],
	},
	HELLO_WORLD: {
		"id": HELLO_WORLD,
		"title": "Hello, World!",
		"status": STATUS_ACTIVE,
		"reward_skill": "programming",
		"reward_xp": 5,
		"objectives": [
			{"id": OBJ_ENTER_PROGRAMMING_LAB, "text": "Find the Programming Lab.", "done": false},
			{"id": OBJ_PRACTICE_PROGRAMMING, "text": "Practice programming at the lab workstation.", "done": false},
		],
	},
	LOST_CALCULATOR: {
		"id": LOST_CALCULATOR,
		"title": "Lost Calculator",
		"status": STATUS_NOT_STARTED,
		"reward_skill": "social",
		"reward_xp": 5,
		"objectives": [
			{"id": OBJ_PICK_UP_CALCULATOR, "text": "Find Alex's calculator in the Library.", "done": false},
			{"id": OBJ_RETURN_CALCULATOR, "text": "Return the calculator to Alex.", "done": false},
		],
	},
}

var _quests: Dictionary = {}

func _init() -> void:
	for quest_id in QUEST_ORDER:
		_quests[quest_id] = QUEST_DEFINITIONS[quest_id].duplicate(true)

func start_quest(quest_id: String) -> bool:
	if not _quests.has(quest_id) or _quests[quest_id]["status"] != STATUS_NOT_STARTED:
		return false
	_quests[quest_id]["status"] = STATUS_ACTIVE
	return true

func is_active(quest_id: String) -> bool:
	return _quests.has(quest_id) and _quests[quest_id]["status"] == STATUS_ACTIVE

func is_completed(quest_id: String) -> bool:
	return _quests.has(quest_id) and _quests[quest_id]["status"] == STATUS_COMPLETED

func is_objective_done(quest_id: String, objective_id: String) -> bool:
	var obj := _find_objective(quest_id, objective_id)
	return not obj.is_empty() and bool(obj["done"])

func complete_objective(quest_id: String, objective_id: String) -> Dictionary:
	if not is_active(quest_id):
		return _empty_result()
	var obj := _find_objective(quest_id, objective_id)
	if obj.is_empty() or bool(obj["done"]):
		return _empty_result()
	obj["done"] = true
	var quest: Dictionary = _quests[quest_id]
	if _all_objectives_done(quest):
		quest["status"] = STATUS_COMPLETED
		var title: String = quest["title"]
		var reward_skill: String = quest["reward_skill"]
		var reward_xp: int = quest["reward_xp"]
		return {
			"updated": true,
			"completed_quest": true,
			"quest_id": quest_id,
			"title": title,
			"reward_skill": reward_skill,
			"reward_xp": reward_xp,
			"message": "Quest complete: %s! +%d %s XP." % [title, reward_xp, reward_skill],
		}
	return {
		"updated": true,
		"completed_quest": false,
		"quest_id": quest_id,
		"title": quest["title"],
		"reward_skill": "",
		"reward_xp": 0,
		"message": "",
	}

func active_quests() -> Array[Dictionary]:
	return _quests_by_status(STATUS_ACTIVE)

func completed_quests() -> Array[Dictionary]:
	return _quests_by_status(STATUS_COMPLETED)

func format_quests() -> String:
	var lines := PackedStringArray()
	var active := active_quests()
	lines.append("Active Quests:")
	if active.is_empty():
		lines.append("  None.")
	else:
		for quest in active:
			lines.append("- %s" % quest["title"])
			for obj in quest["objectives"]:
				var mark := "[x]" if obj["done"] else "[ ]"
				lines.append("  %s %s" % [mark, obj["text"]])
	lines.append("")
	lines.append("Completed Quests:")
	var completed := completed_quests()
	if completed.is_empty():
		lines.append("  None yet.")
	else:
		for quest in completed:
			lines.append("- %s (+%d %s XP)" % [quest["title"], quest["reward_xp"], quest["reward_skill"]])
	return "\n".join(lines)

func active_hint() -> String:
	for quest_id in QUEST_ORDER:
		var quest: Dictionary = _quests[quest_id]
		if quest["status"] != STATUS_ACTIVE:
			continue
		for obj in quest["objectives"]:
			if not bool(obj["done"]):
				return String(obj["text"])
	return ""

func _find_objective(quest_id: String, objective_id: String) -> Dictionary:
	if not _quests.has(quest_id):
		return {}
	for obj in _quests[quest_id]["objectives"]:
		if obj["id"] == objective_id:
			return obj
	return {}

func _all_objectives_done(quest: Dictionary) -> bool:
	for obj in quest["objectives"]:
		if not bool(obj["done"]):
			return false
	return true

func _quests_by_status(status: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for quest_id in QUEST_ORDER:
		var quest: Dictionary = _quests[quest_id]
		if quest["status"] == status:
			result.append(quest.duplicate(true))
	return result

func _empty_result() -> Dictionary:
	return {
		"updated": false,
		"completed_quest": false,
		"quest_id": "",
		"title": "",
		"reward_skill": "",
		"reward_xp": 0,
		"message": "",
	}
