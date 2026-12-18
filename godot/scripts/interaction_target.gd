class_name InteractionTarget
extends Node3D
## Small, repeatable interaction owned by the scene that places it.

signal interacted

@export var display_name := "Something interesting"
@export_multiline var interaction_text := "You take a closer look."
@export_range(0.5, 5.0, 0.1) var activation_radius := 2.4
@export var has_seat := false
@export var seat_offset := Vector3.ZERO
@export_range(-180.0, 180.0, 1.0) var seat_yaw_degrees := 0.0
@export var teaches := false

@onready var label: Label3D = get_node_or_null("Label") as Label3D

func _ready() -> void:
	add_to_group("interactable")
	if is_instance_valid(label):
		label.text = display_name

func prompt_text() -> String:
	return "E  " + display_name

func interact() -> String:
	interacted.emit()
	return interaction_text

func seat_world_position() -> Vector3:
	return global_transform * seat_offset

func seat_world_yaw() -> float:
	return global_rotation.y + deg_to_rad(seat_yaw_degrees)
