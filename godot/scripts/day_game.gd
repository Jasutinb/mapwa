extends Node3D
## Compose one session with replaceable home, town, campus, and classroom levels.

const DaySession = preload("res://scripts/day_session.gd")
const ExplorationLevel = preload("res://scripts/campus.gd")
const HOME = preload("res://scenes/home.tscn")
const INTRAMUROS = preload("res://scenes/intramuros_level.tscn")
const CAMPUS = preload("res://scenes/campus_level.tscn")
const CLASSROOM = preload("res://scenes/classroom_level.tscn")
const CAMPUS_ACTIVITIES = preload("res://scenes/campus_activities.tscn")
const InventoryPanel = preload("res://scenes/inventory_panel.tscn")
const CampusAdmission = preload("res://scripts/campus_admission.gd")
const HomeEquipment = preload("res://scenes/home_equipment.tscn")
const PauseMenu = preload("res://scenes/pause_menu.tscn")
var inventory_panel: Control
var pause_menu: Control

var session := DaySession.new()
var level: ExplorationLevel
var transitioning := false
@export_enum("home", "intramuros", "campus", "classroom") var starting_location := "home"
var arriving_from_campus := false
var arriving_from_classroom := false

func _ready() -> void:
	session.location = starting_location
	if session.location == "classroom" and not session.can_enter_campus():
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
	match session.location:
		"home": level = HOME.instantiate()
		"intramuros": level = INTRAMUROS.instantiate()
		"campus": level = CAMPUS.instantiate()
		"classroom": level = CLASSROOM.instantiate()
	if session.location == "intramuros" and arriving_from_campus:
		level.get_node("World/Spawn").position = level.get_node("World/CampusSpawn").position
	if session.location == "campus":
		level.get_node("World").add_child(CAMPUS_ACTIVITIES.instantiate())
		level.get_node("World/Spawn").position = level.get_node("World/DayActivities/ClassroomReturn").position if arriving_from_classroom else Vector3(-18.2, 0.1, 31.8)
	elif session.location == "home":
		level.get_node("World").add_child(HomeEquipment.instantiate())
	add_child(level)
	level.controls.touch_visible = touch_enabled or DisplayServer.is_touchscreen_available()
	level.action_requested.connect(_on_action_requested)
	level.confirmation_accepted.connect(_on_sleep_confirmed)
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
	pause_menu = PauseMenu.instantiate()
	level.hud.add_child(pause_menu)
	level.controls.pause_enabled = true
	level.controls.pause_toggled.connect(_toggle_pause)
	pause_menu.close_requested.connect(_close_pause)
	level.controls.input_mode_changed.connect(pause_menu.show_input_mode)
	level.hud.show_input_mode(level.controls.touch_visible)
	_refresh_hud()
	transitioning = false

func _refresh_hud() -> void:
	level.hud.show_observation(level.world.observation_at(level.player.global_position))
	level.hud.show_day(session)
	if session.location == "home":
		level.world.get_node("StudentID").visible = not session.inventory.has("student_id")
		level.world.get_node("HomeEquipment").refresh(session.inventory)
	elif session.location == "campus":
		var admission: CampusAdmission = level.world.get_node("DayActivities/Admission")
		admission.refresh_access(session.can_enter_campus())

func _on_action_requested(action_id: String) -> void:
	if transitioning:
		return
	var message := ""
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
		"study": message = session.study()
		"attend_class": message = session.attend_class()
		"enter_classroom":
			if session.enter_classroom():
				_queue_location_change()
				return
			message = "The classroom needs your Student ID or today's temporary campus pass."
		"leave_classroom":
			if session.leave_classroom():
				arriving_from_classroom = true
				_queue_location_change()
			return
		"sleep":
			level.show_message("Sleep until tomorrow? Your energy will recover and a new day will begin.", true)
			return
		"bus":
			var destination := "intramuros" if session.location == "home" else "home"
			if session.travel(destination):
				arriving_from_campus = false
				arriving_from_classroom = false
				_queue_location_change()
				return
			message = "You need ₱20 for the bus. Talk to Mom for your daily allowance." if session.location == "home" else "You need ₱20 for the bus. Use the Walk home marker beside the stop to get home for free."
		"walk_home":
			session.walk_home()
			arriving_from_campus = false
			arriving_from_classroom = false
			_queue_location_change()
			return
		"walk_campus", "walk_intramuros":
			var destination := "campus" if action_id == "walk_campus" else "intramuros"
			if session.walk_to(destination):
				arriving_from_campus = destination == "intramuros"
				arriving_from_classroom = false
				_queue_location_change()
			return
		_:
			return
	_refresh_hud()
	level.show_message(message)

func _queue_location_change() -> void:
	transitioning = true
	level.controls.clear_controls()
	level.player.movement_locked = true
	call_deferred("_enter_location")

func _on_sleep_confirmed() -> void:
	var message := session.sleep()
	_refresh_hud()
	level.show_message(message)

func _toggle_inventory() -> void:
	if transitioning or level.dialogue_open or level.controls.pause_active:
		return
	if inventory_panel.visible:
		_close_inventory()
		return
	_open_inventory()

func _open_inventory(storing := false) -> void:
	if transitioning or level.dialogue_open or level.controls.pause_active:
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

func _toggle_pause() -> void:
	if transitioning or level.dialogue_open or level.controls.inventory_active:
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
