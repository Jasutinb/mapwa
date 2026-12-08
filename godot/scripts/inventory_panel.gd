extends Control
## Presentation and selection only; the game handles item effects.

signal close_requested
signal use_requested(item_id: String)

const Inventory = preload("res://scripts/inventory.gd")
var inventory: Inventory
var selected_slot := 0
var storage_mode := false
@onready var slots: HBoxContainer = $Card/Margin/Content/Slots
@onready var details: Label = $Card/Margin/Content/Details
@onready var feedback: Label = $Card/Margin/Content/Feedback
@onready var use_button: Button = $Card/Margin/Content/Actions/Use
@onready var close_button: Button = $Card/Margin/Content/Actions/Close

func _ready() -> void:
	for index in range(slots.get_child_count()):
		slots.get_child(index).pressed.connect(select_slot.bind(index))
	use_button.pressed.connect(use_selected)
	close_button.pressed.connect(func(): close_requested.emit())

func open(backpack: Inventory, storing := false) -> void:
	if inventory != backpack:
		if inventory != null:
			inventory.changed.disconnect(refresh)
		inventory = backpack
		inventory.changed.connect(refresh)
	feedback.text = ""
	storage_mode = storing
	$Card/Margin/Content/Title.text = "RETURN ITEMS HOME" if storage_mode else "YOUR BACKPACK"
	visible = true
	select_slot(selected_slot)

func select_slot(index: int) -> void:
	selected_slot = posmod(index, Inventory.SLOT_COUNT)
	feedback.text = ""
	refresh()

func show_input_mode(touch_enabled: bool) -> void:
	$Card/Margin/Content/Help.text = "Tap a slot · Tap its action · Close to return" if touch_enabled else "1–5 / ← → select · E / Enter use · I / Esc close"

func refresh() -> void:
	if inventory == null:
		return
	for index in range(Inventory.SLOT_COUNT):
		var item := inventory.definition(inventory.item_at(index))
		var button: Button = slots.get_child(index)
		button.text = "%d\n%s" % [index + 1, item.get("name", "Empty")]
		button.set_pressed_no_signal(index == selected_slot)
	var selected := inventory.definition(inventory.item_at(selected_slot))
	details.text = selected.get("description", "This slot is empty. Pick up items while exploring.")
	use_button.text = "Return to shelf" if storage_mode else selected.get("action", "Use")
	use_button.disabled = selected.is_empty()

func use_selected() -> void:
	if inventory != null and not inventory.item_at(selected_slot).is_empty():
		use_requested.emit(inventory.item_at(selected_slot))

func touch_at(point: Vector2) -> void:
	for index in range(slots.get_child_count()):
		if slots.get_child(index).get_global_rect().has_point(point):
			select_slot(index)
	if use_button.get_global_rect().has_point(point):
		use_selected()
	elif close_button.get_global_rect().has_point(point):
		close_requested.emit()
