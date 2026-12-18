extends "res://scripts/exploration_world.gd"
## Location observations belong to this blockout's layout, not the player or HUD.

func observation_at(world_position: Vector3) -> String:
	var point := to_local(world_position)
	if point.x > -12.2 and point.x < -1.8 and point.z > 34.3 and point.z < 40.8:
		return "Admin Office  /  A temporary pass can get you through today."
	if point.z > 20 and point.z > 34 + 0.31 * point.x:
		return "Muralla entrance  /  Have your Student ID ready for the guard."
	if point.y > 3.3 and absf(point.x) < 10.5 and point.z < -6 and point.z > -18.5:
		return "The rooftop  /  Someone has claimed the best spot on campus."
	if absf(point.x) < 9.6 and point.z < -6 and point.z > -18:
		return "Student lounge  /  A doodle on the back wall catches your eye."
	if point.z > 23 and point.x > 16:
		return "Chapel walk  /  A quiet corner beside Muralla."
	if point.z > 13:
		return "Research Building  /  Follow the path back to the courtyard."
	if point.z < -18:
		return "Gymnasium walk  /  The shaded corridor goes all the way around."
	return "The courtyard  /  The Main Building lounge is just across the forecourt."

func preferred_camera_distance_at(world_position: Vector3) -> float:
	var point := to_local(world_position)
	if absf(point.x) < 10.5 and point.y < 3.3 and point.z < -6 and point.z > -18.5:
		return 2.35
	return 0.0
