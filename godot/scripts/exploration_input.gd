extends Control
## One input boundary for desktop and simultaneous multitouch controls.

signal camera_dragged(delta: Vector2)
signal input_mode_changed(touch_enabled: bool)
signal inventory_toggled
signal inventory_selected(index: int)
signal inventory_stepped(direction: int)
signal inventory_used
signal inventory_closed
signal inventory_touched(point: Vector2)
signal planner_toggled
signal planner_selected(index: int)
signal planner_stepped(direction: int)
signal planner_closed
signal planner_touched(point: Vector2)
signal whiteboard_selected(index: int)
signal whiteboard_stepped(direction: int)
signal whiteboard_submitted
signal whiteboard_next
signal whiteboard_course_stepped
signal whiteboard_closed
signal whiteboard_touched(point: Vector2)
signal whiteboard_clicked(point: Vector2)
signal pause_toggled

var inventory_enabled := false
var inventory_active := false
var planner_enabled := false
var planner_active := false
var whiteboard_active := false
var pause_enabled := false
var pause_active := false:
	set(value):
		pause_active = value
		queue_redraw()

const STICK_RADIUS := 65.0
const BUTTON_RADIUS := 40.0
const KEYS := {
	"move_left": [KEY_A, KEY_LEFT], "move_right": [KEY_D, KEY_RIGHT],
	"move_forward": [KEY_W, KEY_UP], "move_back": [KEY_S, KEY_DOWN],
	"run": [KEY_SHIFT], "jump": [KEY_SPACE], "interact": [KEY_E],
	"cancel": [KEY_ESCAPE],
	"inventory": [KEY_I],
	"planner": [KEY_P],
}

var fingers: Dictionary = {}
var stick := Vector2.ZERO
var jump_queued := false
var touch_visible := false:
	set(value):
		if touch_visible == value:
			return
		touch_visible = value
		input_mode_changed.emit(value)
		queue_redraw()
var mouse_orbit := false
var cancel_queued := false
var dialogue_active := false:
	set(value):
		dialogue_active = value
		queue_redraw()

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	touch_visible = DisplayServer.is_touchscreen_available()
	for action: String in KEYS:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
			for key: int in KEYS[action]:
				var event := InputEventKey.new()
				event.physical_keycode = key
				InputMap.action_add_event(action, event)

func stick_center() -> Vector2:
	return Vector2(105, size.y - 110)

func jump_center() -> Vector2:
	return Vector2(size.x - 85, size.y - 110)

func interact_center() -> Vector2:
	return Vector2(size.x - 285, size.y - 110)

func run_center() -> Vector2:
	return Vector2(size.x - 185, size.y - 90)

func cancel_center() -> Vector2:
	return Vector2(size.x - 85, size.y - 230)

func inventory_center() -> Vector2:
	return Vector2(size.x - 85, 215)

func menu_center() -> Vector2:
	return Vector2(size.x - 195, 215)

func planner_center() -> Vector2:
	return Vector2(size.x - 305, 215)

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.echo:
		return
	if pause_active:
		return
	if pause_enabled and not dialogue_active and not inventory_active and not planner_active and not whiteboard_active:
		if event.is_action_pressed("cancel") or (event is InputEventScreenTouch and event.pressed and event.position.distance_to(menu_center()) < BUTTON_RADIUS):
			if event is InputEventScreenTouch:
				touch_visible = true
			pause_toggled.emit()
			get_viewport().set_input_as_handled()
			return
	if inventory_enabled and not planner_active and not whiteboard_active and event.is_action_pressed("inventory"):
		inventory_toggled.emit()
		get_viewport().set_input_as_handled()
		return
	if planner_enabled and not inventory_active and not dialogue_active and not whiteboard_active and event.is_action_pressed("planner"):
		planner_toggled.emit()
		get_viewport().set_input_as_handled()
		return
	if whiteboard_active:
		if event is InputEventScreenTouch:
			touch_visible = true
			if event.pressed:
				whiteboard_touched.emit(event.position)
			get_viewport().set_input_as_handled()
		elif event is InputEventScreenDrag:
			get_viewport().set_input_as_handled()
		elif event is InputEventKey and event.pressed:
			if event.is_action_pressed("cancel"):
				whiteboard_closed.emit()
			elif event.physical_keycode >= KEY_1 and event.physical_keycode <= KEY_4:
				whiteboard_selected.emit(event.physical_keycode - KEY_1)
			elif event.physical_keycode in [KEY_UP, KEY_LEFT]:
				whiteboard_stepped.emit(-1)
			elif event.physical_keycode in [KEY_DOWN, KEY_RIGHT]:
				whiteboard_stepped.emit(1)
			elif event.physical_keycode in [KEY_E, KEY_ENTER, KEY_KP_ENTER]:
				whiteboard_submitted.emit()
			elif event.physical_keycode == KEY_N:
				whiteboard_next.emit()
			elif event.physical_keycode == KEY_TAB:
				whiteboard_course_stepped.emit()
			get_viewport().set_input_as_handled()
		return
	if inventory_active:
		if event is InputEventScreenTouch:
			touch_visible = true
			if event.pressed:
				inventory_touched.emit(event.position)
			get_viewport().set_input_as_handled()
		elif event is InputEventKey and event.pressed:
			if event.is_action_pressed("cancel"):
				inventory_closed.emit()
			elif event.physical_keycode >= KEY_1 and event.physical_keycode <= KEY_5:
				inventory_selected.emit(event.physical_keycode - KEY_1)
			elif event.physical_keycode in [KEY_LEFT, KEY_RIGHT]:
				inventory_stepped.emit(-1 if event.physical_keycode == KEY_LEFT else 1)
			elif event.physical_keycode in [KEY_E, KEY_ENTER]:
				inventory_used.emit()
			get_viewport().set_input_as_handled()
		return
	if planner_active:
		if event is InputEventScreenTouch:
			touch_visible = true
			if event.pressed:
				planner_touched.emit(event.position)
			get_viewport().set_input_as_handled()
		elif event is InputEventScreenDrag:
			get_viewport().set_input_as_handled()
		elif event is InputEventKey and event.pressed:
			if event.is_action_pressed("cancel"):
				planner_closed.emit()
			elif event.physical_keycode >= KEY_1 and event.physical_keycode <= KEY_4:
				planner_selected.emit(event.physical_keycode - KEY_1)
			elif event.physical_keycode in [KEY_LEFT, KEY_RIGHT]:
				planner_stepped.emit(-1 if event.physical_keycode == KEY_LEFT else 1)
			get_viewport().set_input_as_handled()
		return
	if inventory_enabled and event is InputEventScreenTouch and event.pressed and event.position.distance_to(inventory_center()) < BUTTON_RADIUS:
		touch_visible = true
		inventory_toggled.emit()
		get_viewport().set_input_as_handled()
		return
	if planner_enabled and not dialogue_active and event is InputEventScreenTouch and event.pressed and event.position.distance_to(planner_center()) < BUTTON_RADIUS:
		touch_visible = true
		planner_toggled.emit()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("jump"):
		jump_queued = true
	if event.is_action_pressed("interact"):
		interact_queued = true
	if event.is_action_pressed("cancel"):
		cancel_queued = true
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		mouse_orbit = event.pressed
	if event is InputEventMouseMotion and mouse_orbit:
		camera_dragged.emit(event.relative)
	if event is InputEventScreenTouch:
		touch_visible = true
		if event.pressed:
			var role := "look"
			if dialogue_active and event.position.distance_to(cancel_center()) < BUTTON_RADIUS:
				role = "cancel"
				cancel_queued = true
			elif event.position.distance_to(jump_center()) < BUTTON_RADIUS:
				role = "jump"
				jump_queued = true
			elif event.position.distance_to(interact_center()) < BUTTON_RADIUS:
				role = "interact"
				interact_queued = true
			elif event.position.distance_to(run_center()) < BUTTON_RADIUS:
				role = "run"
			elif event.position.x < size.x * 0.45:
				role = "stick" if not fingers.values().has("stick") else "unused"
				if role == "stick":
					update_stick(event.position)
			fingers[event.index] = role
		else:
			if fingers.get(event.index) == "stick":
				stick = Vector2.ZERO
			fingers.erase(event.index)
	if event is InputEventScreenDrag:
		match fingers.get(event.index):
			"stick": update_stick(event.position)
			"look": camera_dragged.emit(event.relative)
	queue_redraw()

func update_stick(point: Vector2) -> void:
	stick = ((point - stick_center()) / STICK_RADIUS).limit_length()
	if stick.length() < 0.15:
		stick = Vector2.ZERO

func movement() -> Vector2:
	return (Input.get_vector("move_left", "move_right", "move_forward", "move_back") + stick).limit_length()

func running() -> bool:
	return Input.is_action_pressed("run") or fingers.values().has("run")

func take_jump() -> bool:
	var result := jump_queued
	jump_queued = false
	return result

var interact_queued := false

func take_interact() -> bool:
	var result := interact_queued
	interact_queued = false
	return result

func take_cancel() -> bool:
	var result := cancel_queued
	cancel_queued = false
	return result

func clear_controls() -> void:
	fingers.clear()
	stick = Vector2.ZERO
	jump_queued = false
	interact_queued = false
	cancel_queued = false
	mouse_orbit = false
	for action: String in KEYS:
		Input.action_release(action)
	queue_redraw()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		clear_controls()

func _unhandled_input(event: InputEvent) -> void:
	if pause_active:
		return
	if whiteboard_active and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		whiteboard_clicked.emit(event.position)
		get_viewport().set_input_as_handled()

func _draw() -> void:
	if not touch_visible or inventory_active or pause_active or planner_active or whiteboard_active:
		return
	var ink := Color(0.08, 0.15, 0.19, 0.5)
	draw_circle(stick_center(), STICK_RADIUS, ink)
	draw_arc(stick_center(), STICK_RADIUS, 0, TAU, 48, Color(1, 1, 1, 0.5), 2, true)
	draw_circle(stick_center() + stick * 42, 23, Color(1, 1, 1, 0.75))
	var buttons := [[interact_center(), "ACT"], [jump_center(), "JUMP"], [run_center(), "RUN"]]
	if inventory_enabled:
		buttons.append([inventory_center(), "BAG"])
	if pause_enabled and not dialogue_active:
		buttons.append([menu_center(), "MENU"])
	if planner_enabled and not dialogue_active:
		buttons.append([planner_center(), "PLAN"])
	if dialogue_active:
		buttons.append([cancel_center(), "BACK"])
	for item: Array in buttons:
		draw_circle(item[0], BUTTON_RADIUS, ink)
		draw_string(ThemeDB.fallback_font, item[0] + Vector2(-25, 6), item[1], HORIZONTAL_ALIGNMENT_CENTER, 50, 16, Color.WHITE)
