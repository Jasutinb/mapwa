extends Control
## Minimal external HUD dock and course pills for the in-world 3D whiteboard.

const SURFACE_SCENE := preload("res://scenes/whiteboard_surface.tscn")

signal answer_submitted(course: String, choice_index: int)
signal next_requested(course: String)
signal course_selected(course: String)
signal close_requested

var active_course := ""
var _active_problem_id := ""
var _courses: Array[Dictionary] = []
var _data: Dictionary = {}
var _touch_enabled := false
var _bound_board: Node3D
var _fallback_surface: Control
var _tab_styles: Dictionary = {}
var _tab_colors: Dictionary = {}

@onready var course_tabs: HBoxContainer = $TopBar/CourseTabs
@onready var tab_template: Button = $TopBar/TabTemplate
@onready var help_label: Label = $BottomDock/DockCard/Actions/Help
@onready var check_button: Button = $BottomDock/DockCard/Actions/Check
@onready var next_button: Button = $BottomDock/DockCard/Actions/Next
@onready var close_button: Button = $BottomDock/DockCard/Actions/Close

var selected_choice: int:
	get:
		var s := active_surface()
		return int(s.selected_choice) if s != null else -1

var answered_correct: bool:
	get:
		var s := active_surface()
		return bool(s.answered_correct) if s != null else false

var choices_box: VBoxContainer:
	get:
		var s := active_surface()
		return s.choices_box if s != null else null

var feedback_label: Label:
	get:
		var s := active_surface()
		return s.feedback_label if s != null else null

var question_label: Label:
	get:
		var s := active_surface()
		return s.question_label if s != null else null

func _ready() -> void:
	for style_name in ["normal", "hover", "pressed", "hover_pressed"]:
		_tab_styles[style_name] = tab_template.get_theme_stylebox(style_name)
	for color_name in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
		_tab_colors[color_name] = tab_template.get_theme_color(color_name)
	check_button.pressed.connect(submit_selected)
	next_button.pressed.connect(request_next)
	close_button.pressed.connect(func(): close_requested.emit())

func bind_board(board: Node3D) -> void:
	_bound_board = board
	if is_instance_valid(_fallback_surface):
		_fallback_surface.visible = board == null

func active_surface() -> Control:
	if is_instance_valid(_bound_board) and _bound_board.get("surface") != null:
		return _bound_board.surface
	if not is_instance_valid(_fallback_surface):
		_fallback_surface = SURFACE_SCENE.instantiate()
		_fallback_surface.set_anchors_preset(Control.PRESET_CENTER)
		_fallback_surface.offset_left = -560.0
		_fallback_surface.offset_top = -228.0
		_fallback_surface.offset_right = 560.0
		_fallback_surface.offset_bottom = 228.0
		_fallback_surface.custom_minimum_size = Vector2(1120.0, 456.0)
		add_child(_fallback_surface)
		move_child(_fallback_surface, 0)
		_fallback_surface.set_focused(true)
	return _fallback_surface

func open(data: Dictionary) -> void:
	_active_problem_id = ""
	var s := active_surface()
	if s != null:
		s.set_focused(true)
		s.reset_attempt()
	visible = true
	update_data(data)

func update_data(data: Dictionary) -> void:
	var next_course := String(data.get("active_course", ""))
	var next_problem: Dictionary = data.get("problem", {})
	var next_problem_id := String(next_problem.get("id", ""))
	var s := active_surface()
	if (next_course != active_course or next_problem_id != _active_problem_id) and s != null:
		s.reset_attempt()
	_data = data.duplicate(true)
	active_course = next_course
	_active_problem_id = next_problem_id
	_courses.clear()
	for entry in _data.get("courses", []):
		if entry is Dictionary:
			_courses.append(entry)
	_rebuild_course_tabs()
	_refresh()

func select_choice(index: int) -> void:
	var s := active_surface()
	if s == null:
		return
	if s.select_choice(index):
		_sync_action_buttons()

func step_choice(direction: int) -> void:
	var s := active_surface()
	if s == null:
		return
	if s.step_choice(direction):
		_sync_action_buttons()

func submit_selected() -> void:
	if active_course.is_empty():
		return
	var s := active_surface()
	if s == null:
		return
	if s.answered_correct:
		request_next()
		return
	if s.selected_choice < 0 or s.selected_choice in s.eliminated_choices:
		s.show_select_prompt("Pick an answer first.")
		return
	answer_submitted.emit(active_course, s.selected_choice)

func request_next() -> void:
	if active_course.is_empty():
		return
	var s := active_surface()
	if s != null:
		s.reset_attempt()
	_sync_action_buttons()
	_update_help_text()
	next_requested.emit(active_course)

func _select_course(course_id: String) -> void:
	if course_id.is_empty():
		return
	var s := active_surface()
	if s != null:
		s.reset_attempt()
	_sync_action_buttons()
	_update_help_text()
	course_selected.emit(course_id)

func step_course() -> void:
	if _courses.size() < 2:
		return
	var current_idx := 0
	for index in range(_courses.size()):
		if String(_courses[index].get("id", "")) == active_course:
			current_idx = index
			break
	var next_idx := posmod(current_idx + 1, _courses.size())
	_select_course(String(_courses[next_idx].get("id", "")))

func show_feedback(result: Dictionary) -> void:
	var s := active_surface()
	if s != null:
		s.show_feedback(result)
	_sync_action_buttons()
	_update_help_text()

func show_input_mode(touch_enabled: bool) -> void:
	_touch_enabled = touch_enabled
	_update_help_text()

func _update_help_text() -> void:
	var multi := _courses.size() > 1
	if answered_correct:
		if _touch_enabled:
			help_label.text = "Tap Next or Close"
		else:
			help_label.text = "Enter / N next · Tab subject · Esc close" if multi else "Enter / N next · Esc close"
	elif _touch_enabled:
		help_label.text = "Tap an answer, then Check"
	else:
		help_label.text = "1–4 pick · Enter check · N next · Tab subject · Esc close" if multi else "1–4 pick · Enter check · N next · Esc close"

func _rebuild_course_tabs() -> void:
	for child in course_tabs.get_children():
		course_tabs.remove_child(child)
		child.queue_free()
	var multi := _courses.size() > 1
	course_tabs.visible = multi
	if multi:
		for entry in _courses:
			var course_id := String(entry.get("id", ""))
			var label := String(entry.get("label", course_id.capitalize()))
			var claimed := bool(entry.get("bonus_claimed", false))
			var btn := Button.new()
			btn.custom_minimum_size = Vector2(0, 38)
			btn.toggle_mode = true
			btn.focus_mode = Control.FOCUS_NONE
			for style_name in _tab_styles.keys():
				btn.add_theme_stylebox_override(style_name, _tab_styles[style_name])
			for color_name in _tab_colors.keys():
				btn.add_theme_color_override(color_name, _tab_colors[color_name])
			btn.add_theme_font_size_override("font_size", 16)
			btn.text = "%s ✓" % label if claimed else label
			btn.set_pressed_no_signal(course_id == active_course)
			btn.pressed.connect(_select_course.bind(course_id))
			course_tabs.add_child(btn)
	_update_help_text()

func _refresh() -> void:
	var problem: Dictionary = _data.get("problem", {})
	var s := active_surface()
	if s != null:
		s.set_problem(String(problem.get("prompt", "No question available.")), problem.get("choices", []))
	_sync_action_buttons()
	_update_help_text()

func _sync_action_buttons() -> void:
	var s := active_surface()
	var solved: bool = s != null and bool(s.answered_correct)
	if solved:
		check_button.text = "Next"
		check_button.disabled = false
		next_button.visible = false
	else:
		check_button.text = "Check"
		check_button.disabled = s == null or int(s.selected_choice) < 0 or int(s.selected_choice) in s.eliminated_choices
		next_button.visible = true

func click_board_at(screen_point: Vector2) -> void:
	var s := active_surface()
	if s == null or s.answered_correct:
		return
	var hit_index := -1
	if is_instance_valid(_bound_board) and _bound_board.has_method("screen_point_to_surface"):
		var board_pos: Vector2 = _bound_board.call("screen_point_to_surface", screen_point)
		if board_pos.x >= 0.0 and board_pos.y >= 0.0:
			hit_index = s.touch_choice_at(board_pos)
	else:
		hit_index = s.touch_choice_at(screen_point)
	if hit_index >= 0:
		_sync_action_buttons()

func touch_at(point: Vector2) -> void:
	if course_tabs.visible:
		for index in range(course_tabs.get_child_count()):
			var tab: Button = course_tabs.get_child(index)
			if tab.get_global_rect().has_point(point):
				if index < _courses.size():
					_select_course(String(_courses[index].get("id", "")))
				return
	if check_button.visible and not check_button.disabled and check_button.get_global_rect().has_point(point):
		submit_selected()
		return
	if next_button.visible and next_button.get_global_rect().has_point(point):
		request_next()
		return
	if close_button.get_global_rect().has_point(point):
		close_requested.emit()
		return
	click_board_at(point)
