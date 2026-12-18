extends Node3D
## Reusable 3D classroom whiteboard prop with live marker-ink text updates.

const INK_DEFAULT := Color(0.11, 0.25, 0.45, 1.0)
const INK_SOLVED := Color(0.10, 0.45, 0.22, 1.0)

@export var default_heading := "CLASS WHITEBOARD"
@export var default_prompt := "Walk to the whiteboard to solve a quick problem."
@export var default_status := "Daily bonus: +5 XP"

@onready var heading_label: Label3D = $BoardHeading
@onready var prompt_label: Label3D = $BoardPrompt
@onready var status_label: Label3D = $BoardStatus

func _ready() -> void:
	apply_summary({
		"heading": default_heading,
		"prompt": default_prompt,
		"status": default_status,
		"solved": false,
	})

func apply_summary(summary: Dictionary) -> void:
	if summary.is_empty():
		return
	if is_instance_valid(heading_label):
		heading_label.text = String(summary.get("heading", default_heading))
	if is_instance_valid(prompt_label):
		prompt_label.text = String(summary.get("prompt", default_prompt))
	if is_instance_valid(status_label):
		status_label.text = String(summary.get("status", default_status))
		status_label.modulate = INK_SOLVED if bool(summary.get("solved", false)) else INK_DEFAULT
