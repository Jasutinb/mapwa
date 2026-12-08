extends Node3D
## Shared level contract: each authored world supplies its spawn and observations.

@export var observation := "Home  /  A new day begins."
@onready var spawn: Marker3D = $Spawn

func observation_at(_world_position: Vector3) -> String:
	return observation
