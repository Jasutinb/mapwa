extends "res://tests/support/admission_test_base.gd"
## Admission must apply when playing the game or launching the campus directly.

func run() -> void:
	root.size = Vector2i(1280, 720)
	await test_main_game_blocks_entry_without_credentials()
	await test_direct_campus_blocks_entry_pc()
	await test_direct_campus_blocks_entry_touch()
	await test_direct_campus_admin_entry_pc()
	await test_direct_campus_admin_entry_touch()
	await test_direct_campus_free_return_pc()
	await test_direct_campus_free_return_touch()
	finish()

func test_main_game_blocks_entry_without_credentials() -> void:
	await reset_day()
	game.session.money = 20
	await approach(Vector3(.8, .1, 10.5))
	await act(false)
	await enter_campus(false)
	key(KEY_W, true)
	await ticks(100)
	key(KEY_W, false)
	check(player.position.z > 28.4, "Main game blocks walking through the gate without credentials: %s" % player.position)

func reset_campus_visit() -> void:
	Input.flush_buffered_events()
	if is_instance_valid(game):
		game.level.controls.clear_controls()
		game.free()
	game = load("res://scenes/campus.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	sync_level()
	await ticks(20)

func direct_campus_blocks_entry(use_touch: bool) -> void:
	await reset_campus_visit()
	check(game.session.location == "campus" and game.session.inventory.is_empty(), "Direct campus launch starts a fresh campus session without credentials")
	check(player.position.z > 28.4, "Direct campus launch spawns outside the gate")
	await act(use_touch)
	check(campus.hud.dialogue.text.contains("Admin Office"), "Direct campus guard gives admission guidance")
	await cancel(use_touch)
	await walk(Vector2(0, -1), 100, use_touch)
	check(player.position.z > 28.4, "Direct campus launch blocks walking through the gate without credentials: %s" % player.position)

func direct_campus_admin_entry(use_touch: bool) -> void:
	await reset_campus_visit()
	await approach(Vector3(-7, .1, 38))
	await act(use_touch)
	check(game.session.can_enter_campus() and game.session.money == 0, "Direct campus admin issues a free pass")
	await cancel(use_touch)
	await approach(Vector3(-18.2, .1, 31.8))
	await walk(Vector2(0, -1), 120, use_touch)
	check(player.position.z < 25, "Direct campus pass allows walking through the physical gate")
	await open_bag(use_touch)
	check(game.inventory_panel.visible and player.movement_locked, "Direct campus backpack uses the game inventory controls")

func direct_campus_free_return(use_touch: bool) -> void:
	await reset_campus_visit()
	await approach(Vector3(-22, .1, 37))
	await act(use_touch)
	check(game.session.location == "home" and game.session.money == 0, "Direct campus visitor without fare can walk home")

func test_direct_campus_blocks_entry_pc() -> void:
	await direct_campus_blocks_entry(false)

func test_direct_campus_blocks_entry_touch() -> void:
	await direct_campus_blocks_entry(true)

func test_direct_campus_admin_entry_pc() -> void:
	await direct_campus_admin_entry(false)

func test_direct_campus_admin_entry_touch() -> void:
	await direct_campus_admin_entry(true)

func test_direct_campus_free_return_pc() -> void:
	await direct_campus_free_return(false)

func test_direct_campus_free_return_touch() -> void:
	await direct_campus_free_return(true)
