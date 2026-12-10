extends Control
## Menu presentation remains interactive while the game owner pauses its tree.

signal close_requested

@onready var main_page: VBoxContainer = $Card/Margin/Main
@onready var controls_page: VBoxContainer = $Card/Margin/Controls
@onready var resume_button: Button = $Card/Margin/Main/Resume
@onready var controls_button: Button = $Card/Margin/Main/Controls
@onready var back_button: Button = $Card/Margin/Controls/Back
@onready var instructions: Label = $Card/Margin/Controls/Instructions
var showing_controls := false
var selected := 0

func _ready() -> void:
	resume_button.pressed.connect(func(): close_requested.emit())
	controls_button.pressed.connect(show_controls)
	back_button.pressed.connect(show_main)

func open(touch_enabled: bool) -> void:
	show_input_mode(touch_enabled)
	visible = true
	show_main()

func show_input_mode(touch_enabled: bool) -> void:
	instructions.text = "Move: left stick\nRun / jump: RUN / JUMP\nLook around: drag the right side\nInteract: ACT\nBackpack: BAG   ·   Planner: PLAN\nPause: MENU\nClose dialogue: BACK" if touch_enabled else "Move: WASD or arrow keys\nRun: Shift   ·   Jump: Space\nLook around: hold right mouse and drag\nInteract: E   ·   Backpack: I   ·   Planner: P\nPause / resume: Esc\nClose dialogue, backpack, or planner: Esc"
	$Card/Margin/Main/Help.text = "Tap a button to continue" if touch_enabled else "↑ ↓ / Enter select · Esc resume · C controls"

func show_main() -> void:
	showing_controls = false
	main_page.show()
	controls_page.hide()
	selected = 0
	resume_button.grab_focus()

func show_controls() -> void:
	showing_controls = true
	main_page.hide()
	controls_page.show()
	back_button.grab_focus()

func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventScreenTouch:
		show_input_mode(true)
		if event.pressed:
			for button: Button in ([back_button] if showing_controls else [resume_button, controls_button]):
				if button.get_global_rect().has_point(event.position):
					button.pressed.emit()
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag:
		get_viewport().set_input_as_handled()
	elif event is InputEventKey:
		if event.pressed and not event.echo:
			match event.physical_keycode:
				KEY_ESCAPE:
					if showing_controls:
						show_main()
					else:
						close_requested.emit()
				KEY_C: show_controls()
				KEY_UP, KEY_DOWN, KEY_TAB:
					if not showing_controls:
						selected = 1 - selected
						(resume_button if selected == 0 else controls_button).grab_focus()
				KEY_ENTER, KEY_SPACE:
					if showing_controls:
						show_main()
					elif selected == 1:
						show_controls()
					else:
						close_requested.emit()
		get_viewport().set_input_as_handled()
