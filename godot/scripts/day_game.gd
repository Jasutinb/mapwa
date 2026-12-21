extends Node3D
## Compose one session with replaceable home, town, campus, and interior room levels.

const DaySession = preload("res://scripts/day_session.gd")
const ExplorationLevel = preload("res://scripts/campus.gd")
const HOME = preload("res://scenes/home.tscn")
const INTRAMUROS = preload("res://scenes/intramuros_level.tscn")
const CAMPUS = preload("res://scenes/campus_level.tscn")
const CLASSROOM = preload("res://scenes/classroom_level.tscn")
const CAFETERIA = preload("res://scenes/cafeteria_level.tscn")
const PROGRAMMING_LAB = preload("res://scenes/programming_lab_level.tscn")
const ELECTRONICS_LAB = preload("res://scenes/electronics_lab_level.tscn")
const CHEMISTRY_LAB = preload("res://scenes/chemistry_lab_level.tscn")
const PHYSICS_LAB = preload("res://scenes/physics_lab_level.tscn")
const LIBRARY = preload("res://scenes/library_level.tscn")
const CAMPUS_ACTIVITIES = preload("res://scenes/campus_activities.tscn")
const InventoryPanel = preload("res://scenes/inventory_panel.tscn")
const StudentPlanner = preload("res://scenes/student_planner.tscn")
const WhiteboardPanel = preload("res://scenes/whiteboard_panel.tscn")
const CampusAdmission = preload("res://scripts/campus_admission.gd")
const HomeEquipment = preload("res://scenes/home_equipment.tscn")
const PauseMenu = preload("res://scenes/pause_menu.tscn")
const WebVerifyBridge = preload("res://scripts/web_verify_bridge.gd")

const ROOM_RETURN_MARKERS := {
	"classroom": "ClassroomReturn",
	"cafeteria": "CafeteriaReturn",
	"programming_lab": "ProgrammingLabReturn",
	"electronics_lab": "ElectronicsLabReturn",
	"chemistry_lab": "ChemistryLabReturn",
	"physics_lab": "PhysicsLabReturn",
	"library": "LibraryReturn",
}

const ROOM_ENTRY_ACTIONS := {
	"enter_classroom": {"room": "classroom", "label": "The classroom"},
	"enter_cafeteria": {"room": "cafeteria", "label": "The Cafeteria"},
	"enter_programming_lab": {"room": "programming_lab", "label": "The Programming Lab"},
	"enter_electronics_lab": {"room": "electronics_lab", "label": "The Electronics Lab"},
	"enter_chemistry_lab": {"room": "chemistry_lab", "label": "The Chemistry Lab"},
	"enter_physics_lab": {"room": "physics_lab", "label": "The Physics Lab"},
	"enter_library": {"room": "library", "label": "The Library"},
}

var inventory_panel: Control
var planner_panel: Control
var whiteboard_panel: Control
var pause_menu: Control

var session := DaySession.new()
var level: ExplorationLevel
var transitioning := false
@export_enum("home", "intramuros", "campus", "classroom", "cafeteria", "programming_lab", "electronics_lab", "chemistry_lab", "physics_lab", "library") var starting_location := "home"
var arriving_from_campus := false
var returning_from_room := ""
var pending_confirmation := ""
var active_whiteboard_course := ""
var _hidden_whiteboard_nodes: Array[Node3D] = []
var _web_verify: Node

func _ready() -> void:
	_web_verify = WebVerifyBridge.new()
	add_child(_web_verify)
	_web_verify.configure_from_url(self)
	session.location = starting_location
	_web_verify.apply_initial_session(session)
	if session.is_campus_room(session.location) and not session.can_enter_campus():
		session.location = "campus"
	_enter_location()
	session.inventory.changed.connect(_refresh_hud)

func _enter_location() -> void:
	var touch_enabled := false
	if is_instance_valid(level):
		touch_enabled = level.controls.touch_visible
		level.controls.clear_controls()
		remove_child(level)
		level.queue_free()
	pending_confirmation = ""
	active_whiteboard_course = ""
	_hidden_whiteboard_nodes.clear()
	match session.location:
		"home": level = HOME.instantiate()
		"intramuros": level = INTRAMUROS.instantiate()
		"campus": level = CAMPUS.instantiate()
		"classroom": level = CLASSROOM.instantiate()
		"cafeteria": level = CAFETERIA.instantiate()
		"programming_lab": level = PROGRAMMING_LAB.instantiate()
		"electronics_lab": level = ELECTRONICS_LAB.instantiate()
		"chemistry_lab": level = CHEMISTRY_LAB.instantiate()
		"physics_lab": level = PHYSICS_LAB.instantiate()
		"library": level = LIBRARY.instantiate()
	if session.location == "intramuros" and arriving_from_campus:
		level.get_node("World/Spawn").position = level.get_node("World/CampusSpawn").position
	if session.location == "campus":
		level.get_node("World").add_child(CAMPUS_ACTIVITIES.instantiate())
		var return_marker: String = ROOM_RETURN_MARKERS.get(returning_from_room, "")
		if not return_marker.is_empty():
			level.get_node("World/Spawn").position = level.get_node("World/DayActivities/" + return_marker).position
		else:
			level.get_node("World/Spawn").position = Vector3(-18.2, 0.1, 31.8)
	elif session.location == "home":
		level.get_node("World").add_child(HomeEquipment.instantiate())
	add_child(level)
	level.controls.touch_visible = touch_enabled or DisplayServer.is_touchscreen_available()
	level.action_requested.connect(_on_action_requested)
	level.confirmation_accepted.connect(_on_confirmation_accepted)
	inventory_panel = InventoryPanel.instantiate()
	level.hud.add_child(inventory_panel)
	level.controls.inventory_enabled = true
	level.controls.inventory_toggled.connect(_toggle_inventory)
	level.controls.inventory_closed.connect(_close_inventory)
	level.controls.inventory_selected.connect(inventory_panel.select_slot)
	level.controls.inventory_stepped.connect(func(direction: int): inventory_panel.select_slot(inventory_panel.selected_slot + direction))
	level.controls.inventory_used.connect(inventory_panel.use_selected)
	level.controls.inventory_touched.connect(inventory_panel.touch_at)
	inventory_panel.close_requested.connect(_close_inventory)
	inventory_panel.use_requested.connect(_use_inventory_item)
	level.controls.input_mode_changed.connect(inventory_panel.show_input_mode)
	inventory_panel.show_input_mode(level.controls.touch_visible)
	planner_panel = StudentPlanner.instantiate()
	level.hud.add_child(planner_panel)
	level.controls.planner_enabled = true
	level.controls.planner_toggled.connect(_toggle_planner)
	level.controls.planner_closed.connect(_close_planner)
	level.controls.planner_selected.connect(planner_panel.select_tab)
	level.controls.planner_stepped.connect(planner_panel.step_tab)
	level.controls.planner_touched.connect(planner_panel.touch_at)
	planner_panel.close_requested.connect(_close_planner)
	level.controls.input_mode_changed.connect(planner_panel.show_input_mode)
	planner_panel.show_input_mode(level.controls.touch_visible)
	whiteboard_panel = WhiteboardPanel.instantiate()
	level.hud.add_child(whiteboard_panel)
	level.controls.whiteboard_selected.connect(whiteboard_panel.select_choice)
	level.controls.whiteboard_stepped.connect(whiteboard_panel.step_choice)
	level.controls.whiteboard_submitted.connect(whiteboard_panel.submit_selected)
	level.controls.whiteboard_next.connect(whiteboard_panel.request_next)
	level.controls.whiteboard_course_stepped.connect(whiteboard_panel.step_course)
	level.controls.whiteboard_closed.connect(_close_whiteboard)
	level.controls.whiteboard_touched.connect(whiteboard_panel.touch_at)
	level.controls.whiteboard_clicked.connect(whiteboard_panel.click_board_at)
	whiteboard_panel.answer_submitted.connect(_on_whiteboard_answer_submitted)
	whiteboard_panel.next_requested.connect(_on_whiteboard_next_requested)
	whiteboard_panel.course_selected.connect(_on_whiteboard_course_selected)
	whiteboard_panel.close_requested.connect(_close_whiteboard)
	level.controls.input_mode_changed.connect(whiteboard_panel.show_input_mode)
	whiteboard_panel.show_input_mode(level.controls.touch_visible)
	pause_menu = PauseMenu.instantiate()
	level.hud.add_child(pause_menu)
	level.controls.pause_enabled = true
	level.controls.pause_toggled.connect(_toggle_pause)
	pause_menu.close_requested.connect(_close_pause)
	level.controls.input_mode_changed.connect(pause_menu.show_input_mode)
	level.hud.show_input_mode(level.controls.touch_visible)
	if is_instance_valid(_web_verify):
		_web_verify.apply_initial_spawn(level)
	_refresh_hud()
	transitioning = false

func _refresh_hud() -> void:
	level.hud.show_observation(level.world.observation_at(level.player.global_position))
	level.hud.show_day(session)
	if is_instance_valid(planner_panel) and planner_panel.visible:
		planner_panel.update_data(session.planner_data())
	if session.location == "home":
		level.world.get_node("StudentID").visible = not session.inventory.has("student_id")
		level.world.get_node("HomeEquipment").refresh(session.inventory)
	elif session.location == "campus":
		var admission: CampusAdmission = level.world.get_node("DayActivities/Admission")
		admission.refresh_access(session.can_enter_campus())
	elif session.location == "library":
		var calculator := level.world.get_node_or_null("AlexCalculator")
		if calculator != null:
			calculator.visible = session.should_show_alex_calculator()
	var board := level.world.get_node_or_null("WhiteboardProp")
	if board != null and board.has_method("apply_summary"):
		board.call("apply_summary", session.whiteboard_wall_summary(active_whiteboard_course))

func _on_action_requested(action_id: String) -> void:
	if transitioning:
		return
	if ROOM_ENTRY_ACTIONS.has(action_id):
		var entry: Dictionary = ROOM_ENTRY_ACTIONS[action_id]
		if session.enter_room(String(entry["room"])):
			returning_from_room = ""
			_queue_location_change()
			return
		_refresh_hud()
		level.show_message("%s needs your Student ID or today's temporary campus pass." % entry["label"])
		return
	var message := ""
	var activity_pose := ""
	var energy_before := session.energy
	var money_before := session.money
	var class_day_before := session.last_class_day
	var study_day_before := session.last_study_day
	match action_id:
		"allowance": message = session.collect_allowance()
		"notebook": message = session.collect_notebook()
		"student_id": message = session.collect_student_id()
		"equipment_laptop", "equipment_calculator", "equipment_charger", "equipment_wallet":
			message = session.collect_equipment(action_id.trim_prefix("equipment_"))
		"equipment_store":
			_open_inventory(true)
			return
		"guard": message = session.talk_to_guard()
		"admin": message = session.visit_admin()
		"study":
			message = session.study()
			activity_pose = "study"
		"attend_class":
			message = session.attend_class()
			activity_pose = "lesson"
		"room_class":
			message = session.attend_room_class()
			activity_pose = "lesson"
		"buy_meal":
			message = session.buy_meal()
			activity_pose = "meal"
		"lab_programming":
			message = session.practice_programming_lab()
			activity_pose = "practice"
		"lab_electronics":
			message = session.practice_electronics_lab()
			activity_pose = "practice"
		"lab_chemistry":
			message = session.practice_chemistry_lab()
			activity_pose = "practice"
		"lab_physics":
			message = session.practice_physics_lab()
			activity_pose = "practice"
		"whiteboard":
			_open_whiteboard()
			return
		"library_study":
			message = session.study_library()
			activity_pose = "study"
		"submit_assignment": message = session.submit_assignment()
		"pickup_alex_calculator": message = session.pickup_alex_calculator()
		"classmate_alex": message = session.talk_to_alex()
		"room_exam":
			var prompt := session.exam_prompt()
			if bool(prompt.get("available", false)):
				pending_confirmation = "exam"
				level.show_message(String(prompt["message"]), true, "Take exam")
				return
			message = String(prompt.get("message", "No exam is open in this room today."))
		"leave_classroom", "leave_room":
			var exited := session.location
			if session.leave_room():
				returning_from_room = exited
				_queue_location_change()
			return
		"sleep":
			pending_confirmation = "sleep"
			level.show_message("Sleep until tomorrow? Your energy will recover and a new day will begin.", true, "Confirm sleep")
			return
		"bus":
			var destination := "intramuros" if session.location == "home" else "home"
			if session.travel(destination):
				arriving_from_campus = false
				returning_from_room = ""
				_queue_location_change()
				return
			message = "You need ₱20 for the bus. Talk to Mom for your daily allowance." if session.location == "home" else "You need ₱20 for the bus. Use the Walk home marker beside the stop to get home for free."
		"walk_home":
			session.walk_home()
			arriving_from_campus = false
			returning_from_room = ""
			_queue_location_change()
			return
		"walk_campus", "walk_intramuros":
			var destination := "campus" if action_id == "walk_campus" else "intramuros"
			if session.walk_to(destination):
				arriving_from_campus = destination == "intramuros"
				returning_from_room = ""
				_queue_location_change()
			return
		_:
			return
	var action_changed_state := (
		session.energy != energy_before
		or session.money != money_before
		or session.last_class_day != class_day_before
		or session.last_study_day != study_day_before
	)
	if action_changed_state and not activity_pose.is_empty():
		level.play_activity(activity_pose)
	if action_id == "attend_class" and session.last_class_day != class_day_before:
		var glider := level.world.get_node_or_null("LessonGlider")
		if glider != null and glider.has_method("launch"):
			glider.call("launch")
	_refresh_hud()
	level.show_message(message)

func _queue_location_change() -> void:
	transitioning = true
	level.controls.clear_controls()
	level.player.movement_locked = true
	call_deferred("_enter_location")

func _on_confirmation_accepted() -> void:
	var kind := pending_confirmation
	pending_confirmation = ""
	var message := ""
	if kind == "exam":
		message = session.attempt_room_exam()
	else:
		message = session.sleep()
	_refresh_hud()
	level.show_message(message)

func _toggle_inventory() -> void:
	if transitioning or level.dialogue_open or level.controls.pause_active or level.controls.planner_active or level.controls.whiteboard_active:
		return
	if inventory_panel.visible:
		_close_inventory()
		return
	_open_inventory()

func _open_inventory(storing := false) -> void:
	if transitioning or level.dialogue_open or level.controls.pause_active or level.controls.planner_active or level.controls.whiteboard_active:
		return
	level.controls.clear_controls()
	level.controls.inventory_active = true
	level.controls.queue_redraw()
	level.player.movement_locked = true
	level.player.velocity.x = 0
	level.player.velocity.z = 0
	level.hud.show_interaction("", "")
	inventory_panel.open(session.inventory, storing)

func _close_inventory() -> void:
	if not inventory_panel.visible:
		return
	inventory_panel.hide()
	level.controls.inventory_active = false
	level.controls.clear_controls()
	level.player.movement_locked = false
	level.interaction_lockout = 0.18

func _use_inventory_item(item_id: String) -> void:
	inventory_panel.feedback.text = session.store_item(item_id) if inventory_panel.storage_mode else session.use_item(item_id)
	_refresh_hud()

func _toggle_planner() -> void:
	if transitioning or level.dialogue_open or level.controls.pause_active or level.controls.inventory_active or level.controls.whiteboard_active:
		return
	if planner_panel.visible:
		_close_planner()
		return
	level.controls.clear_controls()
	level.controls.planner_active = true
	level.controls.queue_redraw()
	level.player.movement_locked = true
	level.player.velocity.x = 0
	level.player.velocity.z = 0
	level.hud.show_interaction("", "")
	planner_panel.open(session.planner_data())

func _close_planner() -> void:
	if not planner_panel.visible:
		return
	planner_panel.hide()
	level.controls.planner_active = false
	level.controls.clear_controls()
	level.player.movement_locked = false
	level.interaction_lockout = 0.18

func _set_whiteboard_world_chrome_visible(show_chrome: bool) -> void:
	var presentation := level.hud.get_node_or_null("Presentation")
	if presentation != null:
		presentation.visible = show_chrome
	if is_instance_valid(level.player) and is_instance_valid(level.player.model):
		level.player.model.visible = show_chrome
	if not show_chrome:
		_hidden_whiteboard_nodes.clear()
		for target in get_tree().get_nodes_in_group("interactable"):
			if not level.world.is_ancestor_of(target):
				continue
			for child_name in ["Marker", "Label"]:
				var child := target.get_node_or_null(child_name)
				if child is Node3D and child.visible:
					child.visible = false
					_hidden_whiteboard_nodes.append(child)
	else:
		for node in _hidden_whiteboard_nodes:
			if is_instance_valid(node):
				node.visible = true
		_hidden_whiteboard_nodes.clear()

func _open_whiteboard() -> void:
	if transitioning or level.dialogue_open or level.controls.pause_active or level.controls.inventory_active or level.controls.planner_active or level.controls.whiteboard_active:
		return
	var data := session.whiteboard_data(active_whiteboard_course)
	if data.is_empty():
		level.show_message("No whiteboard here.")
		return
	active_whiteboard_course = String(data.get("active_course", ""))
	level.controls.clear_controls()
	level.controls.whiteboard_active = true
	level.controls.queue_redraw()
	level.player.movement_locked = true
	level.player.velocity.x = 0
	level.player.velocity.z = 0
	level.hud.show_interaction("", "")
	var board := level.world.get_node_or_null("WhiteboardProp")
	whiteboard_panel.bind_board(board)
	if board != null:
		_set_whiteboard_world_chrome_visible(false)
		if board.has_method("set_focused"):
			board.call("set_focused", true)
		if board.has_method("focus_camera"):
			board.call("focus_camera", level.player.camera)
	whiteboard_panel.open(data)

func _close_whiteboard() -> void:
	if not whiteboard_panel.visible:
		return
	whiteboard_panel.hide()
	var board := level.world.get_node_or_null("WhiteboardProp")
	if board != null:
		if board.has_method("set_focused"):
			board.call("set_focused", false)
		if board.has_method("release_camera"):
			board.call("release_camera", level.player.camera)
		_set_whiteboard_world_chrome_visible(true)
	whiteboard_panel.bind_board(null)
	level.controls.whiteboard_active = false
	level.controls.clear_controls()
	level.player.movement_locked = false
	level.interaction_lockout = 0.18
	_refresh_hud()

func _on_whiteboard_answer_submitted(course: String, choice_index: int) -> void:
	active_whiteboard_course = course
	var result := session.submit_whiteboard_answer(course, choice_index)
	var updated := session.whiteboard_data(course)
	if not updated.is_empty():
		whiteboard_panel.update_data(updated)
	whiteboard_panel.show_feedback(result)
	_refresh_hud()

func _on_whiteboard_next_requested(course: String) -> void:
	active_whiteboard_course = course
	var updated := session.next_whiteboard_problem(course)
	if not updated.is_empty():
		whiteboard_panel.update_data(updated)
	_refresh_hud()

func _on_whiteboard_course_selected(course: String) -> void:
	active_whiteboard_course = course
	var updated := session.whiteboard_data(course)
	if not updated.is_empty():
		whiteboard_panel.update_data(updated)
	_refresh_hud()

func _toggle_pause() -> void:
	if transitioning or level.dialogue_open or level.controls.inventory_active or level.controls.planner_active or level.controls.whiteboard_active:
		return
	if pause_menu.visible:
		_close_pause()
		return
	level.controls.clear_controls()
	level.controls.pause_active = true
	level.player.velocity = Vector3.ZERO
	level.hud.show_interaction("", "")
	pause_menu.open(level.controls.touch_visible)
	get_tree().paused = true

func _close_pause() -> void:
	pause_menu.hide()
	get_tree().paused = false
	level.controls.pause_active = false
	level.controls.clear_controls()
	level.interaction_lockout = 0.18

func _exit_tree() -> void:
	# A removed game must not leave a fresh fixture or replacement game paused.
	get_tree().paused = false
