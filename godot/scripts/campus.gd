extends Node3D
## Connect the independent world, student, HUD, and interaction scenes.

const Student = preload("res://scripts/student.gd")
const ExplorationWorld = preload("res://scripts/exploration_world.gd")
const ExplorationHud = preload("res://scripts/exploration_hud.gd")
const InputController = preload("res://scripts/exploration_input.gd")
const InteractionTarget = preload("res://scripts/interaction_target.gd")
const DayAction = preload("res://scripts/day_action.gd")

signal action_requested(action_id: String)
signal confirmation_accepted

@onready var world: ExplorationWorld = $World
@onready var player: Student = $Student
@onready var hud: ExplorationHud = $Hud
@onready var controls: InputController = $Hud/ExplorationInput

var nearby: InteractionTarget
var dialogue_open := false
var interaction_lockout := 0.0
var confirmation_open := false

func _ready() -> void:
	player.global_position = world.spawn.global_position
	player.configure(controls, world.spawn.global_position)

func _process(delta: float) -> void:
	if controls.inventory_active or controls.pause_active or controls.planner_active or controls.whiteboard_active:
		return
	interaction_lockout = maxf(0.0, interaction_lockout - delta)
	hud.show_observation(world.observation_at(player.global_position))
	nearby = _nearest_interaction()
	if dialogue_open:
		hud.show_interaction("", hud.dialogue_text)
		if controls.take_cancel():
			_close_dialogue()
			return
		if interaction_lockout <= 0.0 and controls.take_interact():
			var accepted := confirmation_open
			_close_dialogue()
			if accepted:
				confirmation_accepted.emit()
		return
	controls.take_cancel()
	if is_instance_valid(nearby):
		hud.show_interaction(nearby.prompt_text(), "")
		if interaction_lockout <= 0.0 and controls.take_interact():
			var target := nearby
			if nearby is DayAction:
				greet(target)
				action_requested.emit(nearby.action_id)
			else:
				var message := target.interact()
				if target.has_seat:
					player.sit_at(target.seat_world_position(), target.seat_world_yaw())
				greet(target)
				show_message(message)
	else:
		hud.show_interaction("", "")
		controls.take_interact()

func show_message(text: String, confirm := false, confirm_label := "Confirm sleep") -> void:
	dialogue_open = true
	confirmation_open = confirm
	player.movement_locked = true
	interaction_lockout = 0.18
	controls.take_jump()
	controls.take_interact()
	controls.take_cancel()
	hud.show_interaction("", text)
	hud.show_dialogue_help(confirm, confirm_label)

func _close_dialogue() -> void:
	dialogue_open = false
	confirmation_open = false
	player.stand_up()
	player.clear_pose()
	player.movement_locked = false
	interaction_lockout = 0.18
	controls.take_jump()
	controls.take_interact()
	hud.show_interaction("", "")

func play_activity(pose: String) -> void:
	player.set_pose(pose)

func greet(target: InteractionTarget) -> void:
	var actor := target.get_node_or_null("Model")
	if actor == null or not actor.has_method("face_towards"):
		return
	actor.call("face_towards", player.global_position)
	actor.call("play_gesture", "teach" if target.teaches else "wave")

func _nearest_interaction() -> InteractionTarget:
	var closest: InteractionTarget
	var closest_distance := INF
	for candidate in get_tree().get_nodes_in_group("interactable"):
		if not candidate is InteractionTarget or not world.is_ancestor_of(candidate):
			continue
		var target := candidate as InteractionTarget
		if not target.is_visible_in_tree():
			continue
		var distance := player.global_position.distance_to(target.global_position)
		if distance <= target.activation_radius and distance < closest_distance:
			var sightline := PhysicsRayQueryParameters3D.create(
				player.global_position + Vector3.UP * 1.3,
				target.global_position + Vector3.UP * 1.3, 1, [player.get_rid()])
			if not get_world_3d().direct_space_state.intersect_ray(sightline).is_empty():
				continue
			closest = target
			closest_distance = distance
	return closest
