extends Node3D
## A small, reusable folded-paper glide that returns to its authored rest pose.

@export var flight_offset := Vector3(2.2, 0, 6.4)
@export_range(0.4, 4.0, 0.1) var flight_duration := 1.6
@export_range(0.2, 3.0, 0.1) var arc_height := 1.6
@export_range(0.1, 3.0, 0.1) var reset_delay := 0.8

var rest_transform := Transform3D.IDENTITY
var flight_start := Vector3.ZERO
var flight_target := Vector3.ZERO
var elapsed := 0.0
var landed_for := 0.0
var flying := false

func _ready() -> void:
	rest_transform = global_transform
	var interaction := get_parent()
	if interaction != null and interaction.has_signal("interacted"):
		interaction.connect("interacted", launch)

func launch() -> void:
	if flying:
		return
	flight_start = global_position
	flight_target = flight_start + flight_offset
	elapsed = 0.0
	landed_for = 0.0
	flying = true

func _physics_process(delta: float) -> void:
	if not flying:
		return
	if elapsed < flight_duration:
		elapsed = minf(flight_duration, elapsed + delta)
		var progress := elapsed / flight_duration
		var direction := flight_target - flight_start
		global_position = flight_start.lerp(flight_target, progress) + Vector3.UP * sin(progress * PI) * arc_height
		look_at(global_position + direction.normalized(), Vector3.UP)
		rotate_object_local(Vector3.FORWARD, sin(progress * PI) * 0.28)
		return
	landed_for += delta
	if landed_for >= reset_delay:
		global_transform = rest_transform
		flying = false