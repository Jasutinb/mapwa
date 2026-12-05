extends "res://tests/support/exploration_test_base.gd"
## World collision, traversal, recovery, and authored placement invariants.

func run() -> void:
	root.size = Vector2i(1280, 720)
	await test_back_wall()
	await test_lounge_movement()
	await test_lounge_entry()
	await test_rooftop_route()
	await test_camera_clearance()
	await test_fall_recovery()
	finish()

func test_back_wall() -> void:
	await reset_scenario(Vector3(0, 0.1, -15))
	key(KEY_W, true)
	await ticks(90)
	key(KEY_W, false)
	check(player.position.z > -17.7, "Lounge back wall blocks player")

func test_lounge_movement() -> void:
	await reset_scenario(Vector3(0, 0.1, -7))
	key(KEY_W, true)
	await ticks(25)
	key(KEY_W, false)
	check(player.position.z < -8, "Player can move inside lounge")

func test_lounge_entry() -> void:
	await reset_scenario(Vector3(0, 0.1, -5))
	key(KEY_W, true)
	await ticks(45)
	key(KEY_W, false)
	check(player.position.z < -7, "Player can enter lounge from courtyard")

func test_rooftop_route() -> void:
	await reset_scenario(Vector3(-13.05, 0.1, 3.6))
	key(KEY_W, true)
	await ticks(260)
	key(KEY_W, false)
	check(player.position.y > 3.5, "Player can walk up the rooftop access; position=%s" % player.position)
	key(KEY_D, true)
	await ticks(140)
	key(KEY_D, false)
	check(player.position.x > -5 and player.position.y > 3.5, "Landing connects to rooftop without a conversation; position=%s" % player.position)

func test_camera_clearance() -> void:
	await reset_scenario(Vector3(8.8, 0.1, -10))
	player.camera_pivot.rotation.y = PI / 2
	await ticks(10)
	check(player.spring.get_hit_length() < player.spring.spring_length, "Camera retracts before lounge wall")

func test_fall_recovery() -> void:
	await reset_scenario(Vector3(0, -10, 0))
	check(player.global_position.distance_to(campus.world.spawn.global_position) < 0.5, "Falling out of world returns player to courtyard")
