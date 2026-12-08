class_name InteractionTarget
extends Node3D
## Small, repeatable interaction owned by the scene that places it.

@export var display_name := "Something interesting"
@export_multiline var interaction_text := "You take a closer look."
@export_range(0.5, 5.0, 0.1) var activation_radius := 2.4

@onready var label: Label3D = get_node_or_null("Label") as Label3D

func _ready() -> void:
	add_to_group("interactable")
	if is_instance_valid(label):
		label.text = display_name

func prompt_text() -> String:
	return "E  " + display_name

func interact() -> String:
	return interaction_text
