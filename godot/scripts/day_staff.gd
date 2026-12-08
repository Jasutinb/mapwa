extends "res://scripts/day_action.gd"
## Reuse the campus character model with role-specific labels and actions.

func _ready() -> void:
	super._ready()
	$Name.text = display_name.to_upper()
