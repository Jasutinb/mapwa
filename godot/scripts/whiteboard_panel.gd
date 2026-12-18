extends Control
## Presentation-only interactive whiteboard modal; callers own session rules and XP.

signal answer_submitted(course: String, choice_index: int)
signal next_requested(course: String)
signal course_selected(course: String)
signal close_requested

const CHOICE_COUNT := 4
const FEEDBACK_CORRECT := Color(0.08, 0.45, 0.22, 1.0)
const FEEDBACK_WRONG := Color(0.70, 0.18, 0.16, 1.0)
const PROGRESS_OPEN := Color(0.11, 0.34, 0.62, 1.0)
const PROGRESS_CLAIMED := Color(0.08, 0.45, 0.22, 1.0)

var selected_choice := 0
var active_course := ""
var _courses: Array[Dictionary] = []
var _data: Dictionary = {}
var _touch_enabled := false

@onready var title_label: Label = $Card/Margin/Content/HeaderRow/Title
@onready var progress_label: Label = $Card/Margin/Content/HeaderRow/Progress
@onready var help_label: Label = $Card/Margin/Content/Help
@onready var course_tabs: HBoxContainer = $Card/Margin/Content/CourseTabs
@onready var problem_title: Label = $Card/Margin/Content/ProblemCard/ProblemBox/ProblemTitle
@onready var problem_body: Label = $Card/Margin/Content/ProblemCard/ProblemBox/ProblemBody
@onready var choices_box: VBoxContainer = $Card/Margin/Content/Choices
@onready var feedback_label: Label = $Card/Margin/Content/Feedback
@onready var check_button: Button = $Card/Margin/Content/Actions/Check
@onready var next_button: Button = $Card/Margin/Content/Actions/Next
@onready var close_button: Button = $Card/Margin/Content/Actions/Close

func _ready() -> void:
	for index in range(choices_box.get_child_count()):
		choices_box.get_child(index).pressed.connect(select_choice.bind(index))
	check_button.pressed.connect(submit_selected)
	next_button.pressed.connect(request_next)
	close_button.pressed.connect(func(): close_requested.emit())

func open(data: Dictionary) -> void:
	feedback_label.text = ""
	selected_choice = 0
	visible = true
	update_data(data)

func update_data(data: Dictionary) -> void:
	_data = data.duplicate(true)
	active_course = String(_data.get("active_course", ""))
	_courses.clear()
	for entry in _data.get("courses", []):
		if entry is Dictionary:
			_courses.append(entry)
	_rebuild_course_tabs()
	_refresh()

func select_choice(index: int) -> void:
	selected_choice = posmod(index, CHOICE_COUNT)
	_sync_choice_buttons()

func step_choice(direction: int) -> void:
	select_choice(selected_choice + direction)

func submit_selected() -> void:
	if active_course.is_empty():
		return
	answer_submitted.emit(active_course, selected_choice)

func request_next() -> void:
	if active_course.is_empty():
		return
	feedback_label.text = ""
	selected_choice = 0
	next_requested.emit(active_course)

func step_course() -> void:
	if _courses.size() < 2:
		return
	var current_idx := 0
	for index in range(_courses.size()):
		if String(_courses[index].get("id", "")) == active_course:
			current_idx = index
			break
	var next_idx := posmod(current_idx + 1, _courses.size())
	var next_id := String(_courses[next_idx].get("id", ""))
	if not next_id.is_empty():
		feedback_label.text = ""
		selected_choice = 0
		course_selected.emit(next_id)

func show_feedback(result: Dictionary) -> void:
	feedback_label.text = String(result.get("message", ""))
	var is_correct := bool(result.get("correct", false))
	feedback_label.add_theme_color_override("font_color", FEEDBACK_CORRECT if is_correct else FEEDBACK_WRONG)

func show_input_mode(touch_enabled: bool) -> void:
	_touch_enabled = touch_enabled
	_update_help_text()

func _update_help_text() -> void:
	var multi := _courses.size() > 1
	if _touch_enabled:
		help_label.text = "Tap a course tab · Tap an answer · Check Answer · Close" if multi else "Tap an answer · Tap Check Answer · Close to return"
	else:
		help_label.text = "1–4 / ↑ ↓ select · E / Enter check · N next · Tab switch course · Esc close" if multi else "1–4 / ↑ ↓ select · E / Enter check · N next · Esc close"

func _rebuild_course_tabs() -> void:
	for child in course_tabs.get_children():
		course_tabs.remove_child(child)
		child.queue_free()
	var multi := _courses.size() > 1
	course_tabs.visible = multi
	if multi:
		var template: Button = choices_box.get_child(0)
		for entry in _courses:
			var course_id := String(entry.get("id", ""))
			var label := String(entry.get("label", course_id.capitalize()))
			var claimed := bool(entry.get("bonus_claimed", false))
			var btn := Button.new()
			btn.custom_minimum_size = Vector2(0, 42)
			btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			btn.toggle_mode = true
			btn.focus_mode = Control.FOCUS_NONE
			for style_name in ["normal", "hover", "pressed", "hover_pressed"]:
				btn.add_theme_stylebox_override(style_name, template.get_theme_stylebox(style_name))
			for color_name in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
				btn.add_theme_color_override(color_name, template.get_theme_color(color_name))
			btn.add_theme_font_size_override("font_size", 16)
			btn.text = "%s ✓" % label if claimed else label
			btn.set_pressed_no_signal(course_id == active_course)
			btn.pressed.connect(func():
				feedback_label.text = ""
				selected_choice = 0
				course_selected.emit(course_id)
			)
			course_tabs.add_child(btn)
	_update_help_text()

func _refresh() -> void:
	title_label.text = String(_data.get("room_nature", "CLASS WHITEBOARD"))
	var claimed := bool(_data.get("bonus_claimed", false))
	var solved := int(_data.get("solved_count", 0))
	var total := int(_data.get("total_count", 0))
	var xp := int(_data.get("daily_xp_reward", 5))
	var skill := String(_data.get("skill", "")).capitalize()
	if claimed:
		progress_label.text = "Practice Mode (Bonus Claimed ✓)  ·  Solved %d/%d" % [solved, total]
		progress_label.add_theme_color_override("font_color", PROGRESS_CLAIMED)
	else:
		progress_label.text = "Daily Bonus: +%d %s XP  ·  Solved %d/%d" % [xp, skill, solved, total]
		progress_label.add_theme_color_override("font_color", PROGRESS_OPEN)

	var problem: Dictionary = _data.get("problem", {})
	var idx := int(problem.get("index", 0)) + 1
	var prob_total := int(problem.get("total", total))
	var course_name := String(_data.get("course_label", active_course.capitalize()))
	var mastered_tag := "  [Solved ✓]" if bool(problem.get("solved", false)) else ""
	problem_title.text = "%s  ·  Problem %d / %d: %s%s" % [
		course_name,
		idx,
		maxi(1, prob_total),
		String(problem.get("title", "Quick Problem")),
		mastered_tag,
	]
	problem_body.text = String(problem.get("prompt", "No problem available."))
	var choices: Array = problem.get("choices", [])
	for index in range(CHOICE_COUNT):
		var button: Button = choices_box.get_child(index)
		if index < choices.size():
			button.visible = true
			button.text = "%d.  %s" % [index + 1, String(choices[index])]
		else:
			button.visible = false
	_sync_choice_buttons()

func _sync_choice_buttons() -> void:
	for index in range(CHOICE_COUNT):
		var button: Button = choices_box.get_child(index)
		button.set_pressed_no_signal(index == selected_choice)

func touch_at(point: Vector2) -> void:
	if course_tabs.visible:
		for index in range(course_tabs.get_child_count()):
			var tab: Button = course_tabs.get_child(index)
			if tab.get_global_rect().has_point(point):
				if index < _courses.size():
					feedback_label.text = ""
					selected_choice = 0
					course_selected.emit(String(_courses[index].get("id", "")))
				return
	for index in range(CHOICE_COUNT):
		var button: Button = choices_box.get_child(index)
		if button.visible and button.get_global_rect().has_point(point):
			select_choice(index)
			return
	if check_button.get_global_rect().has_point(point):
		submit_selected()
	elif next_button.get_global_rect().has_point(point):
		request_next()
	elif close_button.get_global_rect().has_point(point):
		close_requested.emit()
