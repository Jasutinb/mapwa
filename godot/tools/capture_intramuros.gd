extends "res://tools/capture_day.gd"
## Capture the actual town play entry with a rendering backend, not --headless.

func capture() -> void:
	root.size = Vector2i(1280, 720)
	root.content_scale_size = root.size
	var game: Node3D = load("res://scenes/intramuros.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	game.level.player.position = Vector3(0, .1, 25)
	game.level.player.spring.rotation.x = -0.1
	await settled_frame("intramuros-third-person.png")
	game.level.controls.touch_visible = true
	game.level.player.position = Vector3(0, .1, -2.5)
	game.level.show_message(game.level.world.get_node("CathedralView").interact())
	await settled_frame("intramuros-touch.png")
	game.level._close_dialogue()
	game.level.hud.visible = false
	game.level.player.set_physics_process(false)
	var overview := Camera3D.new()
	game.level.add_child(overview)
	overview.projection = Camera3D.PROJECTION_ORTHOGONAL
	overview.size = 105
	overview.position = Vector3(67, 82, 87)
	overview.look_at(Vector3(0, 0, 0))
	overview.current = true
	root.size = Vector2i(1280, 1000)
	root.content_scale_size = root.size
	await save_frame("intramuros-overview.png")
	overview.current = false
	game.level.player.camera.current = true
	game.level.hud.visible = true
	game.level.controls.touch_visible = false
	game.level.player.position = Vector3(-36, 3.25, 3.6)
	game.level.player.camera_pivot.rotation.y = -1.9
	game.level.player.spring.rotation.x = -.3
	root.size = Vector2i(1280, 720)
	root.content_scale_size = root.size
	game.level.show_message(game.level.world.get_node("WallView").interact())
	await settled_frame("intramuros-wall-walk.png")
	quit()
