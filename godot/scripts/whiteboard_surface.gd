extends Control
## Uncluttered 2D surface rendered directly onto the 3D classroom whiteboard.

signal surface_changed

const CHOICE_COUNT := 4
const NO_SELECTION := -1
const FEEDBACK_CORRECT := Color(0.08, 0.45, 0.22, 1.0)
const FEEDBACK_WRONG := Color(0.70, 0.18, 0.16, 1.0)
const FEEDBACK_INFO := Color(0.32, 0.38, 0.45, 1.0)
const CHOICE_WRONG_BG := Color(0.98, 0.90, 0.90, 1.0)
const CHOICE_WRONG_BORDER := Color(0.78, 0.28, 0.26, 1.0)
const CHOICE_WRONG_FONT := Color(0.62, 0.18, 0.16, 1.0)
const CHOICE_CORRECT_BG := Color(0.13, 0.48, 0.27, 1.0)
const CHOICE_CORRECT_BORDER := Color(0.08, 0.34, 0.18, 1.0)
const CHOICE_CORRECT_FONT := Color(1.0, 1.0, 1.0, 1.0)
const CHOICE_LOCKED_BG := Color(0.94, 0.95, 0.96, 1.0)
const CHOICE_LOCKED_BORDER := Color(0.82, 0.85, 0.89, 1.0)
const CHOICE_LOCKED_FONT := Color(0.48, 0.53, 0.59, 1.0)

var focused := false
var ambient_solved := false
var selected_choice := NO_SELECTION
var eliminated_choices: Array[int] = []
var answered_correct := false
var correct_choice := NO_SELECTION
var _showing_select_prompt := false
var _choices: Array = []
var _style_choice_wrong: StyleBoxFlat
var _style_choice_correct: StyleBoxFlat
var _style_choice_locked: StyleBoxFlat

@onready var ambient_view: CenterContainer = $Margin/AmbientView
@onready var ambient_question: Label = $Margin/AmbientView/AmbientQuestion
@onready var focused_view: VBoxContainer = $Margin/FocusedView
@onready var question_label: Label = $Margin/FocusedView/Question
@onready var choices_box: VBoxContainer = $Margin/FocusedView/Choices
@onready var feedback_label: Label = $Margin/FocusedView/Feedback

func _ready() -> void:
	var template: Button = choices_box.get_child(0)
	var base_style: StyleBox = template.get_theme_stylebox("normal")
	_style_choice_wrong = _make_choice_style(base_style, CHOICE_WRONG_BG, CHOICE_WRONG_BORDER)
	_style_choice_correct = _make_choice_style(base_style, CHOICE_CORRECT_BG, CHOICE_CORRECT_BORDER)
	_style_choice_locked = _make_choice_style(base_style, CHOICE_LOCKED_BG, CHOICE_LOCKED_BORDER)
	_sync_mode_visibility()

func _make_choice_style(template_style: StyleBox, bg: Color, border: Color) -> StyleBoxFlat:
	var box: StyleBoxFlat = template_style.duplicate() if template_style is StyleBoxFlat else StyleBoxFlat.new()
	box.bg_color = bg
	box.border_color = border
	return box

func set_focused(is_focused: bool) -> void:
	focused = is_focused
	_sync_mode_visibility()
	surface_changed.emit()

func _sync_mode_visibility() -> void:
	if not is_node_ready():
		return
	ambient_view.visible = not focused
	focused_view.visible = focused

func set_ambient(prompt_text: String, solved := false) -> void:
	ambient_solved = solved
	if is_node_ready():
		ambient_question.text = prompt_text
	surface_changed.emit()

func set_problem(prompt_text: String, choices: Array) -> void:
	_choices = choices.duplicate()
	if is_node_ready():
		question_label.text = prompt_text
		ambient_question.text = prompt_text
		_sync_choice_buttons()
	surface_changed.emit()

func reset_attempt() -> void:
	selected_choice = NO_SELECTION
	eliminated_choices.clear()
	answered_correct = false
	correct_choice = NO_SELECTION
	_showing_select_prompt = false
	if is_node_ready():
		feedback_label.text = ""
		feedback_label.visible = false
		_sync_choice_buttons()
	surface_changed.emit()

func choice_count() -> int:
	return mini(_choices.size(), CHOICE_COUNT)

func select_choice(index: int) -> bool:
	if answered_correct:
		return false
	var count := choice_count()
	if count <= 0 or index < 0 or index >= count:
		return false
	if index in eliminated_choices:
		return false
	selected_choice = index
	if _showing_select_prompt:
		_showing_select_prompt = false
		feedback_label.text = ""
		feedback_label.visible = false
	_sync_choice_buttons()
	surface_changed.emit()
	return true

func step_choice(direction: int) -> bool:
	if answered_correct or direction == 0:
		return false
	var count := choice_count()
	if count <= 0:
		return false
	var step_dir := 1 if direction > 0 else -1
	if selected_choice == NO_SELECTION:
		var start := 0 if step_dir > 0 else count - 1
		for offset in range(count):
			var candidate := posmod(start + step_dir * offset, count)
			if not (candidate in eliminated_choices):
				return select_choice(candidate)
		return false
	for offset in range(1, count + 1):
		var candidate := posmod(selected_choice + step_dir * offset, count)
		if not (candidate in eliminated_choices):
			return select_choice(candidate)
	return false

func show_select_prompt(message := "Pick an answer first.") -> void:
	if not feedback_label.text.is_empty():
		return
	_showing_select_prompt = true
	feedback_label.text = message
	feedback_label.visible = true
	feedback_label.add_theme_color_override("font_color", FEEDBACK_INFO)
	surface_changed.emit()

func show_feedback(result: Dictionary) -> void:
	_showing_select_prompt = false
	var msg := String(result.get("message", ""))
	feedback_label.text = msg
	feedback_label.visible = not msg.is_empty()
	var is_correct := bool(result.get("correct", false))
	var submitted_idx := int(result.get("choice_index", selected_choice))
	feedback_label.add_theme_color_override("font_color", FEEDBACK_CORRECT if is_correct else FEEDBACK_WRONG)
	if is_correct:
		answered_correct = true
		correct_choice = submitted_idx
		selected_choice = submitted_idx
	else:
		if submitted_idx >= 0 and submitted_idx < CHOICE_COUNT and not (submitted_idx in eliminated_choices):
			eliminated_choices.append(submitted_idx)
		selected_choice = NO_SELECTION
	_sync_choice_buttons()
	surface_changed.emit()

func touch_choice_at(board_point: Vector2) -> int:
	if not focused or answered_correct:
		return NO_SELECTION
	for index in range(CHOICE_COUNT):
		var button: Button = choices_box.get_child(index)
		if button.visible and not button.disabled and button.get_global_rect().has_point(board_point):
			select_choice(index)
			return index
	return NO_SELECTION

func choice_center(index: int) -> Vector2:
	if index < 0 or index >= choices_box.get_child_count():
		return Vector2(-1.0, -1.0)
	var button: Button = choices_box.get_child(index)
	return button.get_global_rect().get_center()

func _sync_choice_buttons() -> void:
	if not is_node_ready():
		return
	for index in range(CHOICE_COUNT):
		var button: Button = choices_box.get_child(index)
		if index >= _choices.size():
			button.visible = false
			continue
		button.visible = true
		var base_text := "%d.  %s" % [index + 1, String(_choices[index])]
		var is_eliminated := index in eliminated_choices
		if answered_correct:
			button.disabled = true
			button.set_pressed_no_signal(false)
			if index == correct_choice:
				button.text = "%s  ✓" % base_text
				button.add_theme_stylebox_override("disabled", _style_choice_correct)
				button.add_theme_color_override("font_disabled_color", CHOICE_CORRECT_FONT)
			elif is_eliminated:
				button.text = "%s  ✗" % base_text
				button.add_theme_stylebox_override("disabled", _style_choice_wrong)
				button.add_theme_color_override("font_disabled_color", CHOICE_WRONG_FONT)
			else:
				button.text = base_text
				button.add_theme_stylebox_override("disabled", _style_choice_locked)
				button.add_theme_color_override("font_disabled_color", CHOICE_LOCKED_FONT)
		elif is_eliminated:
			button.disabled = true
			button.set_pressed_no_signal(false)
			button.text = "%s  ✗" % base_text
			button.add_theme_stylebox_override("disabled", _style_choice_wrong)
			button.add_theme_color_override("font_disabled_color", CHOICE_WRONG_FONT)
		else:
			button.disabled = false
			button.text = base_text
			button.set_pressed_no_signal(index == selected_choice)
			button.remove_theme_stylebox_override("disabled")
			button.remove_theme_color_override("font_disabled_color")
