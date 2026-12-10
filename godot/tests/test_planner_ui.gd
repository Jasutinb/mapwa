extends "res://tests/support/exploration_test_base.gd"
## Standalone UI checks for the Student Planner modal.

const PLANNER_SCENE := preload("res://scenes/student_planner.tscn")

func run() -> void:
	var layer := CanvasLayer.new()
	var planner: Control = PLANNER_SCENE.instantiate()
	layer.add_child(planner)
	root.add_child(layer)
	await frames(2)

	check(not planner.visible, "Student planner starts hidden")

	var sample_data := {
		"header": "Day 1 · Monday · Good Standing",
		"schedule": "08:00 Calculus I (South Hall)\n10:30 Workshop Lab (North Hall)",
		"tasks": "[ ] Problem Set 1 — due Day 2\n[x] Orientation check-in",
		"quests": "Campus Tour: Talk to Prof. Reyes",
		"skills": "Math Lv.1 (10/50)\nFocus Lv.1 (5/50)",
	}

	planner.open(sample_data)
	await frames(2)

	check(planner.visible, "open() makes student planner visible")
	check(planner.header.text == sample_data["header"], "open() displays header summary")
	check(planner.selected_tab == 0, "open() defaults to Schedule tab")
	check(planner.body.text == sample_data["schedule"], "open() displays Schedule tab body")
	_check_tab_states(planner, 0, "open()")

	for index in range(planner.TAB_COUNT):
		planner.select_tab(index)
		var key: String = planner.TAB_KEYS[index]
		check(planner.selected_tab == index, "select_tab(%d) updates selected_tab" % index)
		check(planner.body.text == sample_data[key], "select_tab(%d) displays %s content" % [index, key])
		_check_tab_states(planner, index, "select_tab(%d)" % index)

	planner.select_tab(0)
	planner.step_tab(-1)
	check(planner.selected_tab == 3, "step_tab(-1) wraps from first tab to last tab")
	check(planner.body.text == sample_data["skills"], "step_tab(-1) displays Skills content")
	_check_tab_states(planner, 3, "step_tab(-1)")

	planner.step_tab(1)
	check(planner.selected_tab == 0, "step_tab(+1) wraps from last tab to first tab")
	check(planner.body.text == sample_data["schedule"], "step_tab(+1) displays Schedule content")
	_check_tab_states(planner, 0, "step_tab(+1)")

	for index in range(planner.TAB_COUNT):
		var tab_button: Button = planner.tabs.get_child(index)
		var rect := tab_button.get_global_rect()
		check(rect.size.x > 0.0 and rect.size.y > 0.0, "Tab %d resolves a non-zero layout rect" % index)
		planner.touch_at(rect.get_center())
		var key: String = planner.TAB_KEYS[index]
		check(planner.selected_tab == index, "touch_at() selects tab %d" % index)
		check(planner.body.text == sample_data[key], "touch_at() displays %s content" % key)
		_check_tab_states(planner, index, "touch_at(%d)" % index)

	var close_calls: Array[bool] = []
	planner.close_requested.connect(func(): close_calls.append(true))
	var close_rect: Rect2 = planner.close_button.get_global_rect()
	check(close_rect.size.x > 0.0 and close_rect.size.y > 0.0, "Close button resolves a non-zero layout rect")
	planner.touch_at(close_rect.get_center())
	check(close_calls.size() == 1, "touch_at() on Close button emits close_requested")

	planner.show_input_mode(true)
	check(planner.help.text == "Tap a tab · Close to return", "show_input_mode(true) displays touch hint")
	planner.show_input_mode(false)
	check(planner.help.text == "1–4 / ← → switch tab · P / Esc close", "show_input_mode(false) displays desktop hint")

	planner.select_tab(1)
	var updated_data := sample_data.duplicate()
	updated_data["header"] = "Day 2 · Tuesday · Dean's List"
	updated_data["tasks"] = "[x] Problem Set 1 — submitted\n[ ] Lab Report — due Day 4"
	planner.update_data(updated_data)
	check(planner.selected_tab == 1, "update_data() preserves active tab")
	check(planner.header.text == updated_data["header"], "update_data() refreshes header")
	check(planner.body.text == updated_data["tasks"], "update_data() refreshes active tab body")

	planner.update_data({"header": "Day 3 · Wednesday"})
	check(planner.body.text == "No details available.", "Missing tab key falls back to default message")

	layer.free()
	finish()

func _check_tab_states(planner: Control, expected: int, context: String) -> void:
	for index in range(planner.tabs.get_child_count()):
		var button: Button = planner.tabs.get_child(index)
		check(button.button_pressed == (index == expected), "%s sets tab %d pressed=%s" % [context, index, str(index == expected)])
