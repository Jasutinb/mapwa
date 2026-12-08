extends "res://scripts/exploration_world.gd"
## Observations for a compressed district inspired by the old Intramuros room.

func observation_at(at: Vector3) -> String:
	if at.y > 2.5 and at.x < -30:
		return "Intramuros  /  Wall overlook — the plaza below and campus beyond."
	if at.x < -19 and at.z > 17:
		return "Intramuros  /  Bus stop — home, or a walk through the old streets."
	if at.x > 19 and at.z > 17:
		return "Intramuros  /  Campus approach — follow the street to the Muralla gate."
	if at.z < -1 and absf(at.x) < 15:
		return "Intramuros  /  Cathedral forecourt — a quiet place to look around."
	if absf(at.x) > 19 and at.z < 15:
		return "Intramuros  /  Heritage lane — shaded facades and old stone."
	return "Intramuros  /  Plaza — explore at your own pace."
