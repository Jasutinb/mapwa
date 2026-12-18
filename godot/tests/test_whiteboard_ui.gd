extends "res://tests/support/exploration_test_base.gd"
## Standalone UI checks for the interactive WhiteboardPanel modal.

const WHITEBOARD_SCENE := preload("res://scenes/whiteboard_panel.tscn")

func run() -> void:
	var layer := CanvasLayer.new()
	var panel: Control = WHITEBOARD_SCENE.instantiate()
	layer.add_child(panel)
	root.add_child(layer)
	await frames(2)

	check(not panel.visible, "Whiteboard panel starts hidden")

	var single_course := {
		"room": "programming_lab",
		"room_nature": "Programming Lab (N302)  ·  North Building",
		"courses": [{"id": "programming", "label": "Programming", "bonus_claimed": false}],
		"active_course": "programming",
		"course_label": "Programming",
		"skill": "programming",
		"bonus_claimed": false,
		"daily_xp_reward": 5,
		"solved_count": 0,
		"total_count": 4,
		"problem": {
			"id": "prog-loop-sum",
			"index": 0,
			"total": 4,
			"solved": false,
			"title": "Loop Output Trace",
			"prompt": "What is 2 + 4 + 6?",
			"choices": ["6", "10", "12", "14"],
		},
	}

	panel.open(single_course)
	await frames(2)

	check(panel.visible, "open() makes whiteboard panel visible")
	check(not panel.course_tabs.visible, "Single-course lab hides course switcher tabs")
	check(panel.title_label.text.contains("Programming Lab"), "Title displays classroom nature")
	check(panel.problem_title.text.contains("Loop Output Trace") and panel.problem_body.text == "What is 2 + 4 + 6?",
		"Problem title and body render cleanly")
	check(panel.selected_choice == 0 and panel.choices_box.get_child(0).button_pressed,
		"open() defaults selection to first choice")

	panel.step_choice(-1)
	check(panel.selected_choice == 3 and panel.choices_box.get_child(3).button_pressed,
		"step_choice(-1) wraps from first choice to fourth choice")
	panel.step_choice(1)
	check(panel.selected_choice == 0 and panel.choices_box.get_child(0).button_pressed,
		"step_choice(+1) wraps from fourth choice back to first choice")

	var submitted: Array = []
	panel.answer_submitted.connect(func(c: String, idx: int): submitted.append([c, idx]))
	var next_calls: Array = []
	panel.next_requested.connect(func(c: String): next_calls.append(c))
	var course_calls: Array = []
	panel.course_selected.connect(func(c: String): course_calls.append(c))
	var close_calls: Array = []
	panel.close_requested.connect(func(): close_calls.append(true))

	var choice2_rect: Rect2 = panel.choices_box.get_child(2).get_global_rect()
	check(choice2_rect.size.x > 0.0 and choice2_rect.size.y > 0.0, "Choice button resolves a non-zero rect")
	panel.touch_at(choice2_rect.get_center())
	check(panel.selected_choice == 2, "touch_at() selects tapped choice")

	panel.touch_at(panel.check_button.get_global_rect().get_center())
	check(submitted.size() == 1 and submitted[0] == ["programming", 2],
		"touch_at() on Check Answer emits answer_submitted with active course and selected choice")

	panel.show_feedback({"correct": false, "message": "Not quite. Hint: Add them up."})
	check(panel.feedback_label.text.contains("Hint:"), "show_feedback() displays hint on wrong answer")
	panel.show_feedback({"correct": true, "message": "Correct! +5 Programming XP."})
	check(panel.feedback_label.text.contains("+5 Programming XP"), "show_feedback() displays reward on correct answer")

	panel.touch_at(panel.next_button.get_global_rect().get_center())
	check(next_calls.size() == 1 and next_calls[0] == "programming" and panel.feedback_label.text == "",
		"touch_at() on Next Problem emits next_requested and clears previous feedback")

	# Multi-course room (Classroom 101: Academics, Math, GED)
	var multi_course := single_course.duplicate(true)
	multi_course["room"] = "classroom"
	multi_course["room_nature"] = "Classroom 101  ·  Lecture (Main Building)"
	multi_course["courses"] = [
		{"id": "academics", "label": "Academics", "bonus_claimed": true},
		{"id": "math", "label": "Math", "bonus_claimed": false},
		{"id": "ged", "label": "GED", "bonus_claimed": false},
	]
	multi_course["active_course"] = "academics"
	multi_course["course_label"] = "Academics"
	multi_course["bonus_claimed"] = true
	panel.update_data(multi_course)
	await frames(2)

	check(panel.course_tabs.visible and panel.course_tabs.get_child_count() == 3,
		"Multi-course lecture room shows all 3 course switcher tabs")
	check(panel.progress_label.text.contains("Practice Mode"),
		"Claimed daily bonus displays Practice Mode badge")

	panel.step_course()
	check(course_calls.size() == 1 and course_calls[0] == "math",
		"step_course() advances to next course tab")

	var ged_tab: Button = panel.course_tabs.get_child(2)
	panel.touch_at(ged_tab.get_global_rect().get_center())
	check(course_calls.size() == 2 and course_calls[1] == "ged",
		"touch_at() on course tab emits course_selected")

	panel.show_input_mode(true)
	check(panel.help_label.text.contains("Tap a course tab"), "Touch mode shows touch help for multi-course board")
	panel.show_input_mode(false)
	check(panel.help_label.text.contains("Tab switch course"), "Desktop mode shows keyboard help including Tab")

	panel.touch_at(panel.close_button.get_global_rect().get_center())
	check(close_calls.size() == 1, "touch_at() on Close button emits close_requested")

	layer.free()
	finish()
