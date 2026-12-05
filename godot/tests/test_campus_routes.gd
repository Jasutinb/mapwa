extends "res://tests/support/exploration_test_base.gd"
## Real movement through the campus; each named scenario starts with a fresh scene.

func run() -> void:
	root.size = Vector2i(1280, 720)
	await test_muralla_entry_reaches_forecourt()
	await test_touch_route_reaches_chapel()
	await test_west_gym_passage()
	await test_east_gym_passage()
	await test_research_shell_blocks_walking()
	await test_mila_and_spawn_have_physical_clearance()
	finish()

func walk(direction: Vector2, count: int, use_touch := false) -> void:
	if use_touch:
		touch(1, controls.stick_center() + direction * 65, true)
	else:
		key(KEY_D if direction.x > 0 else KEY_A, direction.x != 0)
		key(KEY_S if direction.y > 0 else KEY_W, direction.y != 0)
	await ticks(count)
	if use_touch:
		touch(1, controls.stick_center(), false)
	else:
		key(KEY_D, false)
		key(KEY_A, false)
		key(KEY_S, false)
		key(KEY_W, false)
	await ticks(12)

func test_muralla_entry_reaches_forecourt() -> void:
	await reset_scenario(Vector3(-18.2, .1, 31))
	await walk(Vector2(0, -1), 280)
	check(player.position.z < 12, "Muralla gate connects past Research to the forecourt")
	await walk(Vector2(1, 0), 220)
	check(player.position.x > -3 and player.position.y < .2, "Forecourt connects to Main Building approach")

func test_touch_route_reaches_chapel() -> void:
	await reset_scenario(Vector3(0, .1, 11))
	await walk(Vector2(1, 0), 208, true)
	check(player.position.x > 14, "Touch movement passes the Research front")
	await walk(Vector2(0, 1), 245, true)
	check(player.position.z > 27 and player.position.x > 14, "Touch movement reaches Chapel walk beside Research")

func test_west_gym_passage() -> void:
	await reset_scenario(Vector3(-15.8, .1, 2))
	await walk(Vector2(0, -1), 440)
	check(player.position.z < -27, "West passage connects forecourt to the gym side")

func test_east_gym_passage() -> void:
	await reset_scenario(Vector3(15.8, .1, 2))
	await walk(Vector2(0, -1), 440)
	check(player.position.z < -27, "East passage connects forecourt to the gym side")

func test_research_shell_blocks_walking() -> void:
	await reset_scenario(Vector3(0, .1, 11))
	await walk(Vector2(0, 1), 90)
	check(player.position.z < 13.8, "Research facade blocks walking through the building shell")

func test_mila_and_spawn_have_physical_clearance() -> void:
	await reset_scenario()
	var capsule := CapsuleShape3D.new()
	capsule.radius = .65
	capsule.height = 1.8
	for actor_position in [campus.world.get_node("Mila").global_position, campus.world.spawn.global_position]:
		var query := PhysicsShapeQueryParameters3D.new()
		query.shape = capsule
		query.collision_mask = 1
		query.transform.origin = actor_position + Vector3.UP
		check(campus.world.get_world_3d().direct_space_state.intersect_shape(query).is_empty(), "Standing space is clear of trunks, benches, walls and planters")
