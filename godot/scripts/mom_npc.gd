extends "res://scripts/day_action.gd"
## Gentle living-room patrol that pauses for nearby conversations.

const WAYPOINTS: Array[Vector3] = [
	Vector3(-3.9, 0, -0.9),
	Vector3(-2.6, 0, -0.6),
	Vector3(-2.6, 0, 1.4),
	Vector3(-3.2, 0, 2.1),
]

@export_range(0.1, 2.0, 0.1) var patrol_speed := 0.65
@export_range(0.2, 2.0, 0.1) var waypoint_pause := 0.75
@export_range(1.0, 5.0, 0.1) var player_attention_radius := 3.0

var waypoint_index := 0
var pause_remaining := 0.0

@onready var model: Node3D = $Model

func _ready() -> void:
	super._ready()
	add_to_group("mom_npc")
	pause_remaining = waypoint_pause

func _process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if is_instance_valid(player):
		var toward_player := player.global_position - global_position
		toward_player.y = 0.0
		if toward_player.length() <= player_attention_radius:
			model.call("set_walking", false)
			model.call("face_towards", player.global_position)
			return
	if pause_remaining > 0.0:
		pause_remaining = maxf(0.0, pause_remaining - delta)
		model.call("set_walking", false)
		return
	var destination := WAYPOINTS[waypoint_index]
	var direction := destination - global_position
	direction.y = 0.0
	if direction.length() < 0.06:
		waypoint_index = (waypoint_index + 1) % WAYPOINTS.size()
		pause_remaining = waypoint_pause
		model.call("set_walking", false)
		return
	model.call("set_walking", true)
	model.call("face_towards", destination)
	global_position += direction.normalized() * minf(patrol_speed * delta, direction.length())