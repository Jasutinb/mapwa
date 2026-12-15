extends Node3D
## Lightweight procedural animation shared by students and campus staff.

var idle_phase := 0.0
var stride := 0.0
var walking := false
var gesture_kind := ""
var gesture_time := 0.0
var face_target := Vector3.ZERO
var turning_to_target := false

@onready var shirt: MeshInstance3D = get_node_or_null("Shirt") as MeshInstance3D
@onready var left_leg: Node3D = get_node_or_null("LeftLeg") as Node3D
@onready var right_leg: Node3D = get_node_or_null("RightLeg") as Node3D
@onready var left_arm: Node3D = get_node_or_null("LeftArm") as Node3D
@onready var right_arm: Node3D = get_node_or_null("RightArm") as Node3D

func _process(delta: float) -> void:
	idle_phase += delta
	if is_instance_valid(shirt):
		shirt.position.y = 0.95 + sin(idle_phase * 1.8) * 0.01
	if walking:
		stride += delta * 8.0
	if turning_to_target:
		var direction := face_target - global_position
		direction.y = 0.0
		if direction.length_squared() > 0.01:
			var target_yaw := atan2(direction.x, direction.z)
			rotation.y = lerp_angle(rotation.y, target_yaw, minf(1.0, 8.0 * delta))
			if absf(wrapf(target_yaw - rotation.y, -PI, PI)) < 0.01:
				rotation.y = target_yaw
				turning_to_target = false
	var swing := sin(stride) * 0.35 if walking else 0.0
	if is_instance_valid(left_leg):
		left_leg.rotation.x = swing
	if is_instance_valid(right_leg):
		right_leg.rotation.x = -swing
	if is_instance_valid(left_arm):
		left_arm.rotation.x = -swing * 0.7
	if is_instance_valid(right_arm):
		right_arm.rotation.x = swing * 0.7
	if gesture_time > 0.0:
		gesture_time = maxf(0.0, gesture_time - delta)
		if gesture_kind == "wave" and is_instance_valid(right_arm):
			right_arm.rotation.z = lerpf(right_arm.rotation.z, -0.65, 8.0 * delta)
		elif gesture_kind == "teach" and is_instance_valid(left_arm):
			left_arm.rotation.z = lerpf(left_arm.rotation.z, 0.45, 8.0 * delta)
	else:
		gesture_kind = ""
		if is_instance_valid(left_arm):
			left_arm.rotation.z = move_toward(left_arm.rotation.z, 0.0, delta * 3.0)
		if is_instance_valid(right_arm):
			right_arm.rotation.z = move_toward(right_arm.rotation.z, 0.0, delta * 3.0)

func set_walking(value: bool) -> void:
	walking = value

func face_towards(world_position: Vector3) -> void:
	face_target = world_position
	turning_to_target = true

func play_gesture(kind: String = "wave") -> void:
	gesture_kind = kind
	gesture_time = 1.1 if kind == "wave" else 1.6