extends Control
## Presentation-only student planner modal; callers supply formatted section data.

signal close_requested

const TAB_KEYS := ["schedule", "tasks", "quests", "skills"]
const TAB_COUNT := 4

var selected_tab := 0
var _data: Dictionary = {}

@onready var header: Label = $Card/Margin/Content/Header
@onready var help: Label = $Card/Margin/Content/Help
@onready var tabs: HBoxContainer = $Card/Margin/Content/Tabs
@onready var body: Label = $Card/Margin/Content/Scroll/Body
@onready var close_button: Button = $Card/Margin/Content/Actions/Close

func _ready() -> void:
	for index in range(tabs.get_child_count()):
		tabs.get_child(index).pressed.connect(select_tab.bind(index))
	close_button.pressed.connect(func(): close_requested.emit())

func open(data: Dictionary) -> void:
	_data = data.duplicate()
	visible = true
	select_tab(selected_tab)

func update_data(data: Dictionary) -> void:
	_data = data.duplicate()
	refresh()

func select_tab(index: int) -> void:
	selected_tab = posmod(index, TAB_COUNT)
	refresh()

func step_tab(direction: int) -> void:
	select_tab(selected_tab + direction)

func show_input_mode(touch_enabled: bool) -> void:
	help.text = "Tap a tab · Close to return" if touch_enabled else "1–4 / ← → switch tab · P / Esc close"

func refresh() -> void:
	header.text = str(_data.get("header", ""))
	for index in range(tabs.get_child_count()):
		var button: Button = tabs.get_child(index)
		button.set_pressed_no_signal(index == selected_tab)
	body.text = str(_data.get(TAB_KEYS[selected_tab], "No details available."))

func touch_at(point: Vector2) -> void:
	for index in range(tabs.get_child_count()):
		if tabs.get_child(index).get_global_rect().has_point(point):
			select_tab(index)
			return
	if close_button.get_global_rect().has_point(point):
		close_requested.emit()
