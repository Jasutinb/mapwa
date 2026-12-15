extends CanvasLayer

const InputController = preload("res://scripts/exploration_input.gd")
const DESKTOP_HINT := "WASD / arrows · Shift run · Space jump · E interact · I backpack · Right-drag to look"
const TOUCH_HINT := "Left stick to move · RUN / JUMP / ACT · BAG backpack · Drag right side to look"
const DaySession = preload("res://scripts/day_session.gd")

@onready var controls: InputController = $ExplorationInput
@onready var hint: Label = $Presentation/Hint
@onready var observation: Label = $Presentation/Observation
@onready var interaction: Label = $Presentation/Interaction
@onready var dialogue: Label = $Presentation/Dialogue
var dialogue_text := ""
var confirming := false
var _confirm_label := "Confirm sleep"

func _ready() -> void:
	controls.input_mode_changed.connect(show_input_mode)
	show_input_mode(controls.touch_visible)

func show_input_mode(touch_enabled: bool) -> void:
	hint.text = TOUCH_HINT if touch_enabled else DESKTOP_HINT
	if controls.planner_enabled:
		hint.text += " · PLAN planner" if touch_enabled else " · P planner"
	if controls.pause_enabled:
		hint.text += " · MENU pause" if touch_enabled else " · Esc pause"
	if controls.dialogue_active:
		show_dialogue_help(confirming, _confirm_label)
	if touch_enabled and interaction.text.begins_with("E  "):
		interaction.text = interaction.text.replace("E  ", "ACT  ")

func show_observation(text: String) -> void:
	if observation.text != text:
		observation.text = text

func show_interaction(prompt: String, text: String) -> void:
	dialogue_text = text
	interaction.text = prompt.replace("E  ", "ACT  ") if controls.touch_visible else prompt
	interaction.visible = not prompt.is_empty()
	dialogue.text = text
	dialogue.visible = not text.is_empty()
	controls.dialogue_active = dialogue.visible
	$Presentation/DialogueBackdrop.visible = dialogue.visible
	$Presentation/DialogueHelp.visible = dialogue.visible
	if dialogue.visible:
		_fit_dialogue_backdrop()
	else:
		confirming = false

func _fit_dialogue_backdrop() -> void:
	var backdrop: Panel = $Presentation/DialogueBackdrop
	var lines := maxi(1, dialogue.get_line_count())
	var line_height := maxi(24, dialogue.get_line_height() + dialogue.get_theme_constant("line_spacing"))
	var top_offset := minf(-286.0, -189.0 - float(lines * line_height) - 24.0)
	backdrop.offset_top = top_offset
	dialogue.offset_top = top_offset + 14.0

func show_dialogue_help(confirm: bool, confirm_label := "Confirm sleep") -> void:
	confirming = confirm
	_confirm_label = confirm_label
	var action := confirm_label if confirm else "Continue"
	var dismissal := "Cancel" if confirm else "Close"
	$Presentation/DialogueHelp.text = ("ACT · %s     BACK · %s" if controls.touch_visible else "E · %s     Esc · %s") % [action, dismissal]

func show_day(session: DaySession) -> void:
	$Presentation/Title.text = "MAPWA  /  STUDENT LIFE"
	$Presentation/HeadingBackdrop.offset_bottom = 165.0
	$Presentation/DayStatus.visible = true
	$Presentation/Objective.visible = true
	var backpack := session.inventory.summary()
	var weekday := session.academics.weekday_for_day(session.day)
	$Presentation/DayStatus.text = "Day %d (%s)  ·  ₱%d  ·  Energy %d/100  ·  Stress %d/100  ·  %s (%d)  ·  Study XP %d  ·  Backpack: %s" % [
		session.day,
		weekday,
		session.money,
		session.energy,
		session.stats.stress,
		session.stats.standing_label(),
		session.stats.grade_standing,
		session.academic_xp,
		backpack,
	]
	if session.temporary_pass_day == session.day:
		$Presentation/DayStatus.text += "  ·  Pass: today"
	$Presentation/Objective.text = session.objective()
