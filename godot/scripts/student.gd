extends CharacterBody3D
## Movement for student.tscn; the containing level supplies input and respawn.

const InputController = preload("res://scripts/exploration_input.gd")

@export_group("Movement")
@export_range(0.1, 20.0, 0.1) var walk_speed := 4.2
@export_range(0.1, 30.0, 0.1) var run_speed := 7.5
@export_range(0.1, 20.0, 0.1) var jump_speed := 7.2
@export_range(1.0, 100.0, 0.5) var acceleration := 25.0
@export_range(1.0, 50.0, 0.5) var gravity := 22.0
@export_group("Camera")
@export_range(0.001, 0.02, 0.001) var yaw_sensitivity := 0.005
@export_range(0.001, 0.02, 0.001) var pitch_sensitivity := 0.004

var controls: InputController
var respawn_position := Vector3.ZERO
var stride := 0.0
var movement_locked := false

@onready var camera_pivot: Node3D = $CameraPivot
@onready var spring: SpringArm3D = $CameraPivot/SpringArm
@onready var camera: Camera3D = $CameraPivot/SpringArm/Camera
@onready var model: Node3D = $Model
@onready var left_leg: MeshInstance3D = $Model/LeftLeg
@onready var right_leg: MeshInstance3D = $Model/RightLeg

func _ready() -> void:
	spring.add_excluded_object(get_rid())
	# Saved child scenes become ready before their parent's wiring runs.
	set_physics_process(is_instance_valid(controls))

func configure(input: InputController, spawn_position: Vector3) -> void:
	if is_instance_valid(controls) and controls.camera_dragged.is_connected(orbit):
		controls.camera_dragged.disconnect(orbit)
	controls = input
	respawn_position = spawn_position
	if is_instance_valid(controls):
		controls.camera_dragged.connect(orbit)
	set_physics_process(is_node_ready() and is_instance_valid(controls))

func orbit(delta: Vector2) -> void:
	if not is_node_ready():
		return
	camera_pivot.rotation.y -= delta.x * yaw_sensitivity
	spring.rotation.x = clampf(spring.rotation.x - delta.y * pitch_sensitivity, -1.05, 0.3)

func _physics_process(delta: float) -> void:
	if movement_locked:
		if not is_on_floor():
			velocity.y -= gravity * delta
		velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
		velocity.z = move_toward(velocity.z, 0.0, acceleration * delta)
		move_and_slide()
		return
	var axes := controls.movement()
	var direction := camera_pivot.basis * Vector3(axes.x, 0, axes.y)
	var speed := run_speed if controls.running() else walk_speed
	velocity.x = move_toward(velocity.x, direction.x * speed, acceleration * delta)
	velocity.z = move_toward(velocity.z, direction.z * speed, acceleration * delta)
	var jump := controls.take_jump()
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif jump:
		velocity.y = jump_speed
	move_and_slide()
	if direction.length_squared() > 0.01:
		model.rotation.y = lerp_angle(model.rotation.y, atan2(-direction.x, -direction.z), 12 * delta)
	stride += delta * Vector2(velocity.x, velocity.z).length() * 2.4
	var swing := sin(stride) * 0.4 if is_on_floor() and axes.length() > 0.1 else 0.0
	left_leg.rotation.x = swing
	right_leg.rotation.x = -swing
	if position.y < -8:
		global_position = respawn_position
		velocity = Vector3.ZERO

