extends "res://tools/capture_campus.gd"

func capture() -> void:
	root.size = Vector2i(1280, 720)
	root.content_scale_size = root.size
	var game: Node3D = load("res://scenes/day_game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	game.level.player.position = Vector3(4.5, .1, -5.8)
	game.level.player.camera_pivot.rotation.y = 0
	await save_frame("equipment-bedroom.png")
	game.session.collect_equipment("laptop")
	game.session.collect_equipment("calculator")
	game.session.collect_equipment("charger")
	game.session.collect_equipment("wallet")
	game._toggle_inventory()
	game._use_inventory_item("laptop")
	await save_frame("equipment-practice.png")
	game._close_inventory()
	game.level.controls.touch_visible = true
	game._open_inventory(true)
	await save_frame("equipment-storage-touch.png")
	quit()
