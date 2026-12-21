extends "res://tests/support/exploration_test_base.gd"
## Standalone UI checks for the streamlined WhiteboardPanel dock and WhiteboardSurface.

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

	var submitted: Array = []
	panel.answer_submitted.connect(func(c: String, idx: int): submitted.append([c, idx]))
	var next_calls: Array = []
	panel.next_requested.connect(func(c: String): next_calls.append(c))
	var course_calls: Array = []
	panel.course_selected.connect(func(c: String): course_calls.append(c))
	var close_calls: Array = []
	panel.close_requested.connect(func(): close_calls.append(true))

	panel.open(single_course)
	await frames(2)

	check(panel.visible, "open() makes whiteboard panel visible")
	check(not panel.course_tabs.visible, "Single-course lab hides top subject pills")
	check(panel.question_label.text == "What is 2 + 4 + 6?",
		"Board surface renders only the clean question prompt")
	var any_pressed := false
	for i in range(4):
		if panel.choices_box.get_child(i).button_pressed:
			any_pressed = true
	check(panel.selected_choice == -1 and not any_pressed,
		"open() starts with no pre-selected choice")
	check(panel.check_button.disabled and panel.check_button.text == "Check" and panel.next_button.visible and panel.next_button.text == "Skip",
		"Check starts disabled until a choice is picked and Skip is visible")

	panel.touch_at(panel.check_button.get_global_rect().get_center())
	panel.submit_selected()
	check(submitted.is_empty() and panel.feedback_label.text == "Pick an answer first.",
		"Submitting with no choice selected does not submit and shows short prompt")

	panel.step_choice(1)
	check(panel.selected_choice == 0 and panel.choices_box.get_child(0).button_pressed and not panel.check_button.disabled and panel.feedback_label.text == "",
		"step_choice(+1) from unselected picks first choice, enables Check, and clears prompt")
	panel.step_choice(-1)
	check(panel.selected_choice == 3 and panel.choices_box.get_child(3).button_pressed,
		"step_choice(-1) wraps from first choice to fourth choice")
	panel.step_choice(1)
	check(panel.selected_choice == 0 and panel.choices_box.get_child(0).button_pressed,
		"step_choice(+1) wraps from fourth choice back to first choice")

	# Wrong answer flow: eliminate wrong choice, clear selection, skip eliminated choice on keyboard step.
	var choice1_rect: Rect2 = panel.choices_box.get_child(1).get_global_rect()
	panel.touch_at(choice1_rect.get_center())
	check(panel.selected_choice == 1, "touch_at() selects tapped choice")
	panel.touch_at(panel.check_button.get_global_rect().get_center())
	check(submitted.size() == 1 and submitted[0] == ["programming", 1],
		"touch_at() on enabled Check emits answer_submitted")

	panel.show_feedback({"correct": false, "choice_index": 1, "message": "Try again. Hint: Add them up."})
	var choice1_btn: Button = panel.choices_box.get_child(1)
	check(panel.feedback_label.text.contains("Hint:") and panel.selected_choice == -1 and panel.check_button.disabled,
		"Wrong answer shows hint, clears selection, and disables Check until retry choice is picked")
	check(choice1_btn.disabled and choice1_btn.text.contains("✗"),
		"Wrong choice is disabled and marked with ✗")
	panel.touch_at(choice1_rect.get_center())
	panel.select_choice(1)
	check(panel.selected_choice == -1, "Eliminated wrong choice cannot be re-selected")
	panel.step_choice(1)
	check(panel.selected_choice == 0, "step_choice(+1) after wrong answer selects first enabled option")
	panel.step_choice(1)
	check(panel.selected_choice == 2, "step_choice(+1) skips disabled wrong choice")

	# Correct answer flow: lock all choices, highlight right choice, promote primary action to Next.
	var choice2_rect: Rect2 = panel.choices_box.get_child(2).get_global_rect()
	check(choice2_rect.size.x > 0.0 and choice2_rect.size.y > 0.0, "Choice button resolves a non-zero rect")
	panel.touch_at(choice2_rect.get_center())
	check(panel.selected_choice == 2 and not panel.check_button.disabled, "Selecting valid retry choice enables Check")
	panel.touch_at(panel.check_button.get_global_rect().get_center())
	check(submitted.size() == 2 and submitted[1] == ["programming", 2],
		"Retry submission emits answer_submitted with new choice")

	panel.show_feedback({"correct": true, "choice_index": 2, "message": "Correct! +5 Programming XP. 2 + 4 + 6 = 12."})
	var all_disabled := true
	for i in range(4):
		if not panel.choices_box.get_child(i).disabled:
			all_disabled = false
	check(panel.answered_correct and all_disabled,
		"Correct answer locks all choices")
	check(panel.choices_box.get_child(2).text.contains("✓") and panel.choices_box.get_child(1).text.contains("✗"),
		"Correct choice is marked ✓ while prior wrong attempt stays marked ✗")
	check(panel.feedback_label.text.contains("+5 Programming XP"), "show_feedback() displays reward on correct answer")
	check(panel.check_button.text == "Next" and not panel.check_button.disabled and not panel.next_button.visible,
		"Correct answer promotes primary button to Next and hides Skip")

	panel.show_input_mode(true)
	check(panel.help_label.text == "Tap Next or Close", "Touch mode help stays simple after solving")
	panel.show_input_mode(false)
	check(panel.help_label.text.contains("Enter / N next"), "Desktop mode help reflects Enter / N next")

	panel.touch_at(panel.choices_box.get_child(0).get_global_rect().get_center())
	check(panel.selected_choice == 2, "Locked choices ignore taps after correct answer")

	# Tapping promoted primary button advances cleanly and resets modal attempt state.
	panel.touch_at(panel.check_button.get_global_rect().get_center())
	check(next_calls.size() == 1 and next_calls[0] == "programming" and panel.feedback_label.text == "",
		"Promoted Next button emits next_requested and clears feedback")
	check(not panel.answered_correct and panel.selected_choice == -1 and panel.check_button.text == "Check" and panel.check_button.disabled and panel.next_button.visible,
		"Advancing restores Check (disabled), Skip, and fresh selection state")

	# Secondary Skip button works while unanswered.
	panel.touch_at(panel.next_button.get_global_rect().get_center())
	check(next_calls.size() == 2 and next_calls[1] == "programming",
		"Skip button advances cleanly while unanswered")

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
		"Multi-course lecture room shows all 3 top subject pills")
	check(panel.course_tabs.get_child(0).text.contains("✓"),
		"Claimed daily subject pill displays ✓")

	panel.step_course()
	check(course_calls.size() == 1 and course_calls[0] == "math",
		"step_course() advances to next subject pill")

	var ged_tab: Button = panel.course_tabs.get_child(2)
	panel.touch_at(ged_tab.get_global_rect().get_center())
	check(course_calls.size() == 2 and course_calls[1] == "ged",
		"touch_at() on subject pill emits course_selected")

	panel.show_input_mode(true)
	check(panel.help_label.text == "Tap an answer, then Check", "Touch mode help stays concise")
	panel.show_input_mode(false)
	check(panel.help_label.text.contains("Tab subject"), "Desktop mode help includes Tab subject")

	panel.touch_at(panel.close_button.get_global_rect().get_center())
	check(close_calls.size() == 1, "touch_at() on Close button emits close_requested")

	layer.free()
	finish()
