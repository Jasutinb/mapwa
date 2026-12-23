extends Node
## Opt-in localhost-only WebGL verification bridge (?verify=1). Inert in production builds.

const ALLOWED_ROOMS := [
	"home",
	"intramuros",
	"campus",
	"classroom",
	"chemistry_lab",
	"physics_lab",
	"programming_lab",
	"electronics_lab",
	"cafeteria",
	"library",
]

const NEAR_SPOTS := {
	"whiteboard": Vector3(3.4, 0.1, -7.0),
	"guard": Vector3(-20.0, 0.1, 32.8),
	"admin": Vector3(-7.0, 0.1, 38.0),
	"vendor": Vector3(0.0, 0.1, -3.5),
	"study": Vector3(-1.6, 0.1, -1.2),
	"bed": Vector3(-1.8, 0.1, -8.5),
}

var enabled := false
var start_room := ""
var start_admitted := false
var start_near := ""
var start_energy := -1
var start_money := -1
var _game: Node

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func configure_from_url(game: Node) -> void:
	_game = game
	if not OS.has_feature("web"):
		return
	var host := String(JavaScriptBridge.eval("window.location.hostname || ''", true))
	if host != "127.0.0.1" and host != "localhost":
		return
	var raw_json := String(JavaScriptBridge.eval("""
		(function() {
			var p = new URLSearchParams(window.location.search);
			return JSON.stringify({
				verify: p.get('verify') || '',
				room: p.get('room') || '',
				admitted: p.get('admitted') || '',
				near: p.get('near') || '',
				energy: p.get('energy') || '',
				money: p.get('money') || ''
			});
		})()
	""", true))
	var parsed: Variant = JSON.parse_string(raw_json)
	if not (parsed is Dictionary):
		return
	if String(parsed.get("verify", "")) != "1":
		return
	enabled = true
	var room := String(parsed.get("room", ""))
	if room in ALLOWED_ROOMS:
		start_room = room
	start_admitted = String(parsed.get("admitted", "")) == "1"
	var near := String(parsed.get("near", ""))
	if NEAR_SPOTS.has(near):
		start_near = near
	var energy_str := String(parsed.get("energy", ""))
	if energy_str.is_valid_int():
		start_energy = clampi(energy_str.to_int(), 0, 100)
	var money_str := String(parsed.get("money", ""))
	if money_str.is_valid_int():
		start_money = clampi(money_str.to_int(), 0, 10000)

func apply_initial_session(session: RefCounted) -> void:
	if not enabled:
		return
	if start_admitted:
		session.inventory.add("student_id")
	if not start_room.is_empty():
		session.location = start_room
	if start_energy >= 0:
		session.energy = start_energy
	if start_money >= 0:
		session.money = start_money

func apply_initial_spawn(level: Node3D) -> void:
	if not enabled or start_near.is_empty():
		return
	if NEAR_SPOTS.has(start_near) and is_instance_valid(level.player):
		level.player.position = NEAR_SPOTS[start_near]
		level.player.camera_pivot.rotation.y = 0.0
		level.player.spring.rotation.x = -0.12
	start_near = ""

func _process(_delta: float) -> void:
	if not enabled or not is_instance_valid(_game):
		return
	publish_state()

func _pt(v: Vector2) -> Dictionary:
	return {"x": snappedf(v.x, 0.1), "y": snappedf(v.y, 0.1)}

func publish_state() -> void:
	if not enabled or not is_instance_valid(_game):
		return
	var level: Node3D = _game.level
	if not is_instance_valid(level):
		return
	var vp := get_viewport().get_visible_rect().size
	var session: RefCounted = _game.session
	var wb: Control = _game.whiteboard_panel
	var board: Node3D = level.world.get_node_or_null("WhiteboardProp")
	var choices_pts: Array = []
	var tab_pts: Array = []
	if is_instance_valid(wb):
		if is_instance_valid(board) and board.has_method("choice_screen_center"):
			for i in range(4):
				choices_pts.append(_pt(board.call("choice_screen_center", i)))
		if wb.course_tabs.visible:
			for i in range(wb.course_tabs.get_child_count()):
				var tab_btn: Button = wb.course_tabs.get_child(i)
				tab_pts.append(_pt(tab_btn.get_global_rect().get_center()))
	var active_course: String = wb.active_course if is_instance_valid(wb) else ""
	var correct_idx := -1
	if not active_course.is_empty():
		var prob: Dictionary = session.whiteboard.current_problem(active_course, session.day)
		correct_idx = int(prob.get("correct_index", -1))
	var payload := {
		"ready": true,
		"viewport": {"w": vp.x, "h": vp.y},
		"location": session.location,
		"day": session.day,
		"energy": session.energy,
		"money": session.money,
		"can_enter_campus": session.can_enter_campus(),
		"nearby": level.nearby.action_id if is_instance_valid(level.nearby) else "",
		"touch_visible": level.controls.touch_visible,
		"dialogue_open": level.dialogue_open,
		"confirmation_open": level.confirmation_open,
		"dialogue_text": level.hud.dialogue_text if is_instance_valid(level.hud) else "",
		"planner_open": is_instance_valid(_game.planner_panel) and _game.planner_panel.visible,
		"inventory_open": is_instance_valid(_game.inventory_panel) and _game.inventory_panel.visible,
		"pause_open": is_instance_valid(_game.pause_menu) and _game.pause_menu.visible,
		"has_whiteboard": is_instance_valid(board),
		"whiteboard_open": is_instance_valid(wb) and wb.visible,
		"whiteboard_course": active_course,
		"whiteboard_selected": wb.selected_choice if is_instance_valid(wb) else -1,
		"whiteboard_answered": wb.answered_correct if is_instance_valid(wb) else false,
		"whiteboard_feedback": wb.feedback_label.text if (is_instance_valid(wb) and wb.feedback_label != null) else "",
		"whiteboard_check_text": wb.check_button.text if is_instance_valid(wb) else "",
		"whiteboard_check_disabled": wb.check_button.disabled if is_instance_valid(wb) else true,
		"whiteboard_next_visible": wb.next_button.visible if is_instance_valid(wb) else false,
		"board_camera_active": is_instance_valid(board) and board.board_camera.current,
		"player_camera_active": is_instance_valid(level.player) and level.player.camera.current,
		"ambient_prompt": board.ambient_prompt_text() if (is_instance_valid(board) and board.has_method("ambient_prompt_text")) else "",
		"correct_choice": correct_idx,
		"xp": {
			"academics": session.skills.get_xp("academics"),
			"math": session.skills.get_xp("math"),
			"science": session.skills.get_xp("science"),
			"programming": session.skills.get_xp("programming"),
			"electronics": session.skills.get_xp("electronics"),
			"discipline": session.skills.get_xp("discipline"),
			"finance": session.skills.get_xp("finance"),
			"health": session.skills.get_xp("health"),
		},
		"ui": {
			"act": _pt(level.controls.interact_center()),
			"cancel": _pt(level.controls.cancel_center()),
			"planner": _pt(level.controls.planner_center()),
			"inventory": _pt(level.controls.inventory_center()),
			"menu": _pt(level.controls.menu_center()),
			"planner_close": _pt(_game.planner_panel.close_button.get_global_rect().get_center()) if is_instance_valid(_game.planner_panel) else _pt(Vector2(-1, -1)),
			"inventory_close": _pt(_game.inventory_panel.close_button.get_global_rect().get_center()) if is_instance_valid(_game.inventory_panel) else _pt(Vector2(-1, -1)),
			"pause_resume": _pt(_game.pause_menu.resume_button.get_global_rect().get_center()) if is_instance_valid(_game.pause_menu) else _pt(Vector2(-1, -1)),
			"check": _pt(wb.check_button.get_global_rect().get_center()) if is_instance_valid(wb) else _pt(Vector2(-1, -1)),
			"next": _pt(wb.next_button.get_global_rect().get_center()) if is_instance_valid(wb) else _pt(Vector2(-1, -1)),
			"close": _pt(wb.close_button.get_global_rect().get_center()) if is_instance_valid(wb) else _pt(Vector2(-1, -1)),
			"choices": choices_pts,
			"tabs": tab_pts,
		},
	}
	JavaScriptBridge.eval("window.__mapwaVerify = " + JSON.stringify(payload), true)
