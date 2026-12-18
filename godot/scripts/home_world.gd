extends "res://scripts/exploration_world.gd"
## Zone-aware home observations and bedroom framing comfort.

func observation_at(world_position: Vector3) -> String:
	if world_position.z >= 11.0:
		return "Home  /  Bus Stop · The route into the neighborhood is open."
	if world_position.z >= 8.0:
		return "Home  /  Front Yard · The porch and sidewalk are just ahead."
	if world_position.z < -4.0 and world_position.x < -1.5:
		return "Home  /  Bedroom · Your bed and a little quiet are close by."
	return "Home  /  Living Room · Mom, the sofa, and your notebook are nearby."

func preferred_camera_distance_at(world_position: Vector3) -> float:
	if world_position.z < -4.0 and world_position.x < -1.5:
		return 2.6
	if world_position.x > -9.0 and world_position.x < 9.0 and world_position.z > -12.0 and world_position.z < 8.0:
		return 3.2
	return 0.0