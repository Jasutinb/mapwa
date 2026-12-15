extends Node3D
## Shared level contract: each authored world supplies its spawn and observations.

@export var observation := "Home  /  A new day begins."
@export_range(0.0, 8.0, 0.1) var preferred_camera_distance := 0.0
@onready var spawn: Marker3D = $Spawn

func observation_at(_world_position: Vector3) -> String:
	return observation

func preferred_camera_distance_at(_world_position: Vector3) -> float:
	return preferred_camera_distance
