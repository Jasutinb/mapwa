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
var idle_time := 0.0
var landing_settle := 0.0
var was_grounded := true
var authored_spring_length := 0.0
var current_spring_length := 0.0
var camera_initialized := false
var camera_pivot_base_position := Vector3.ZERO
var sit_camera_pivot_position := Vector3.ZERO
var sitting := false
var active_pose := ""
var pre_sit_model_transform := Transform3D.IDENTITY
var pre_sit_camera_position := Vector3.ZERO

@onready var camera_pivot: Node3D = $CameraPivot
@onready var spring: SpringArm3D = $CameraPivot/SpringArm
@onready var camera: Camera3D = $CameraPivot/SpringArm/Camera
@onready var model: Node3D = $Model
@onready var shirt: MeshInstance3D = $Model/Shirt
@onready var left_leg: Node3D = $Model/LeftLeg
@onready var right_leg: Node3D = $Model/RightLeg
@onready var left_arm: Node3D = $Model/LeftArm
@onready var right_arm: Node3D = $Model/RightArm
@onready var notebook_prop: Node3D = $Model/Notebook
@onready var meal_bowl: Node3D = $Model/MealBowl

func _ready() -> void:
	add_to_group("player")
	authored_spring_length = spring.spring_length
	current_spring_length = authored_spring_length
	camera_pivot_base_position = camera_pivot.position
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
		animate_body(delta, Vector2.ZERO)
		update_camera_comfort(delta)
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
	animate_body(delta, axes)
	update_camera_comfort(delta)
	if direction.length_squared() > 0.01:
		model.rotation.y = lerp_angle(model.rotation.y, atan2(-direction.x, -direction.z), 12 * delta)
	if position.y < -8:
		global_position = respawn_position
		velocity = Vector3.ZERO

func animate_body(delta: float, axes: Vector2) -> void:
	idle_time += delta
	shirt.position.y = 1.05 + sin(idle_time * 2.1) * 0.012
	if active_pose != "":
		model.scale.y = 1.0
		was_grounded = is_on_floor()
		return
	stride += delta * Vector2(velocity.x, velocity.z).length() * 2.4
	var swing := sin(stride) * 0.4 if is_on_floor() and axes.length() > 0.1 else 0.0
	left_leg.rotation.x = swing
	right_leg.rotation.x = -swing
	left_arm.rotation.x = -swing * 0.75
	right_arm.rotation.x = swing * 0.75
	if was_grounded == false and is_on_floor():
		landing_settle = 0.09
	landing_settle = move_toward(landing_settle, 0.0, delta * 0.7)
	model.scale.y = 1.0 - landing_settle
	was_grounded = is_on_floor()

func update_camera_comfort(delta: float) -> void:
	var preferred_distance := authored_spring_length
	var world := get_parent().get_node_or_null("World")
	if world != null and world.has_method("preferred_camera_distance_at"):
		var preferred := float(world.call("preferred_camera_distance_at", global_position))
		if preferred > 0.0:
			preferred_distance = minf(preferred, authored_spring_length)
	if not camera_initialized:
		camera_initialized = true
		current_spring_length = preferred_distance
		spring.spring_length = current_spring_length
		return
	var hit_length := spring.get_hit_length()
	if hit_length < current_spring_length - 0.02:
		current_spring_length = maxf(hit_length + 0.08, 0.35)
	else:
		current_spring_length = move_toward(current_spring_length, preferred_distance, delta * 2.4)
	current_spring_length = clampf(current_spring_length, 0.35, authored_spring_length)
	spring.spring_length = current_spring_length
	var compression := clampf(current_spring_length - hit_length, 0.0, 1.0)
	var pivot_base := sit_camera_pivot_position if sitting else camera_pivot_base_position
	camera_pivot.position = pivot_base + Vector3(compression * 0.12, compression * 0.14, 0)

func set_pose(pose: String) -> void:
	active_pose = pose
	notebook_prop.visible = pose in ["study", "practice", "lesson"]
	meal_bowl.visible = pose == "meal"
	model.scale.y = 1.0
	match pose:
		"sit":
			left_leg.rotation.x = 1.1
			right_leg.rotation.x = 1.1
			left_arm.rotation.x = 0.12
			right_arm.rotation.x = 0.12
		"study":
			left_arm.rotation.x = 0.75
			right_arm.rotation.x = 0.7
		"practice":
			left_arm.rotation.x = 0.52
			right_arm.rotation.x = 0.52
		"lesson":
			left_arm.rotation.x = 0.18
			right_arm.rotation.x = -0.12
		"meal":
			left_arm.rotation.x = 0.68
			right_arm.rotation.x = 0.2

func clear_pose() -> void:
	active_pose = ""
	notebook_prop.visible = false
	meal_bowl.visible = false
	left_leg.rotation = Vector3.ZERO
	right_leg.rotation = Vector3.ZERO
	left_arm.rotation = Vector3.ZERO
	right_arm.rotation = Vector3.ZERO
	model.scale.y = 1.0

func sit_at(world_position: Vector3, world_yaw: float) -> void:
	if sitting:
		return
	sitting = true
	pre_sit_model_transform = model.transform
	pre_sit_camera_position = camera_pivot.position
	velocity = Vector3.ZERO
	model.global_position = world_position
	model.global_rotation = Vector3(0, world_yaw, 0)
	camera_pivot.global_position = world_position + Vector3.UP * 1.2
	sit_camera_pivot_position = camera_pivot.position
	set_pose("sit")

func stand_up() -> void:
	if not sitting:
		return
	sitting = false
	model.transform = pre_sit_model_transform
	camera_pivot.position = pre_sit_camera_position
	clear_pose()

