extends "res://tests/support/inventory_test_base.gd"
## Independent player-input scenarios for bedroom equipment and storage.

func collect_at(item: String, at: Vector3, use_touch: bool) -> void:
	await approach(at)
	await act(use_touch)
	check(game.session.inventory.has(item), "Player interaction picks up " + item)
	await cancel(use_touch)

func walk(direction: Key, count: int, use_touch: bool) -> void:
	var delta := Vector2.ZERO
	match direction:
		KEY_W: delta = Vector2(0, -65)
		KEY_S: delta = Vector2(0, 65)
		KEY_A: delta = Vector2(-65, 0)
		KEY_D: delta = Vector2(65, 0)
	if use_touch:
		touch(1, controls.stick_center() + delta, true)
	else:
		key(direction, true)
	await ticks(count)
	if use_touch:
		touch(1, controls.stick_center() + delta, false)
	else:
		key(direction, false)
	await ticks(12)

func bedroom_route_and_storage(use_touch: bool) -> void:
	await reset_day()
	controls.touch_visible = use_touch
	await walk(KEY_W, 146, use_touch)
	check(player.position.z < -4.5, "Student walks through the bedroom doorway")
	await walk(KEY_D, 42, use_touch)
	await act(use_touch)
	check(game.session.inventory.has("laptop") and not campus.world.get_node("HomeEquipment/Laptop").visible, "Bedroom walking route reaches the laptop shelf")
	await cancel(use_touch)
	await walk(KEY_D, 60, use_touch)
	await act(use_touch)
	check(game.inventory_panel.visible and game.inventory_panel.storage_mode and player.movement_locked, "Walking to Return items opens home storage with exploration paused")
	await select_slot(0, use_touch)
	await use_slot(use_touch)
	check(not game.session.inventory.has("laptop") and campus.world.get_node("HomeEquipment/Laptop").visible and game.inventory_panel.feedback.text.contains("returned"), "Returning an item frees its backpack slot and restores its world pickup")
	await close_bag(use_touch)
	await open_bag(use_touch)
	check(not game.inventory_panel.storage_mode, "A normal backpack open clears the storage action mode")
	await close_bag(use_touch)

func equipment_actions(use_touch: bool) -> void:
	await reset_day()
	controls.touch_visible = use_touch
	await collect_at("laptop", Vector3(3, .1, -6), use_touch)
	await collect_at("calculator", Vector3(6, .1, -6), use_touch)
	await collect_at("wallet", Vector3(3, .1, -9), use_touch)
	await collect_at("charger", Vector3(6, .1, -9), use_touch)
	await open_bag(use_touch)
	await select_slot(0, use_touch)
	await use_slot(use_touch)
	check(game.session.equipment.programming_xp == 10 and game.session.equipment.laptop_charge == 75 and game.inventory_panel.feedback.text.contains("Battery: 75%"), "Laptop action shows programming progress and real battery use")
	await use_slot(use_touch)
	check(game.session.equipment.programming_xp == 10 and game.session.equipment.laptop_charge == 75, "Repeating the daily laptop action cannot duplicate rewards")
	await select_slot(1, use_touch)
	await use_slot(use_touch)
	check(game.session.equipment.mathematics_xp == 10 and game.inventory_panel.feedback.text.contains("mathematics"), "Calculator action applies and presents mathematics practice")
	game.session.money = 39
	await select_slot(2, use_touch)
	await use_slot(use_touch)
	check(game.inventory_panel.feedback.text.contains("₱39") and game.inventory_panel.feedback.text.contains("1 bus ride") and game.session.money == 39, "Wallet shows the live commute budget without spending money")
	await select_slot(3, use_touch)
	await use_slot(use_touch)
	check(game.session.equipment.laptop_charge == 100 and game.session.inventory.has("charger"), "Charger restores the carried laptop at home without consuming equipment")
	await close_bag(use_touch)

func full_bag_recovery(use_touch: bool) -> void:
	await reset_day()
	controls.touch_visible = use_touch
	for item in ["student_id", "notebook", "wallet", "laptop", "calculator"]:
		game.session.inventory.add(item)
	await approach(Vector3(6, .1, -9))
	await act(use_touch)
	check(campus.hud.dialogue.text.contains("full") and campus.world.get_node("HomeEquipment/Charger").visible and not game.session.inventory.has("charger"), "Full backpack leaves the charger on its shelf")
	await cancel(use_touch)
	await approach(Vector3(7.5, .1, -5.5))
	await act(use_touch)
	await select_slot(2, use_touch)
	await use_slot(use_touch)
	check(not game.session.inventory.has("wallet") and campus.world.get_node("HomeEquipment/Wallet").visible, "Home storage makes a fifth slot available and restores the wallet pickup")
	await close_bag(use_touch)
	await collect_at("charger", Vector3(6, .1, -9), use_touch)
	check(game.session.inventory.size() == 5, "Waiting charger pickup succeeds after the player returns another item")

func admission_and_credential_storage(use_touch: bool) -> void:
	await reset_day()
	controls.touch_visible = use_touch
	game.session.inventory.add("laptop")
	game.session.money = 20
	await approach(Vector3(.8, .1, 10.5))
	await act(use_touch)
	await enter_campus(use_touch)
	await open_bag(use_touch)
	await select_slot(0, use_touch)
	await use_slot(use_touch)
	check(game.session.equipment.programming_xp == 0 and game.session.equipment.laptop_charge == 100 and game.inventory_panel.feedback.text.contains("pass"), "Campus equipment practice requires admission and rejects without partial effects")
	await close_bag(use_touch)
	await approach(Vector3(-23.5, .1, 37))
	await act(use_touch)
	game.session.collect_student_id()
	await approach(Vector3(7.5, .1, -5.5))
	await act(use_touch)
	await select_slot(1, use_touch)
	await use_slot(use_touch)
	check(not game.session.inventory.has("student_id") and campus.world.get_node("StudentID").visible and not game.session.can_enter_campus(), "Returning Student ID restores the bedroom card and updates admission")
	await close_bag(use_touch)
	await approach(Vector3(-7.1, .1, -7.5))
	await act(use_touch)
	check(game.session.inventory.has("student_id") and game.session.can_enter_campus(), "Stored credentials remain available to pick up again")
	await cancel(use_touch)

func travel_sleep_and_rejection(use_touch: bool) -> void:
	await reset_day()
	controls.touch_visible = use_touch
	game.session.inventory.add("laptop")
	game.session.inventory.add("student_id")
	game.session.inventory.add("charger")
	game.session.money = 40
	await approach(Vector3(.8, .1, 10.5))
	await act(use_touch)
	await open_bag(use_touch)
	await select_slot(0, use_touch)
	await use_slot(use_touch)
	check(game.inventory_panel.feedback.text.contains("quiet") and game.session.equipment.laptop_charge == 100 and game.session.equipment.programming_xp == 0, "Town backpack action rejects practice without partial battery or XP effects")
	await close_bag(use_touch)
	await enter_campus(use_touch)
	await open_bag(use_touch)
	await select_slot(0, use_touch)
	await use_slot(use_touch)
	check(game.session.equipment.programming_xp == 10 and game.session.equipment.laptop_charge == 75, "Carried laptop works after admitted campus travel")
	await select_slot(2, use_touch)
	await use_slot(use_touch)
	check(game.inventory_panel.feedback.text.contains("outlet") and game.session.equipment.laptop_charge == 75, "Campus charging explains the home outlet and preserves battery")
	await close_bag(use_touch)
	await return_bus_home(use_touch)
	check(game.session.inventory.has("laptop") and not campus.world.get_node("HomeEquipment/Laptop").visible and game.session.equipment.laptop_charge == 75, "Home return preserves equipment ownership and battery")
	await approach(Vector3(-1.8, .1, -8.5))
	await act(use_touch)
	await act(use_touch)
	await cancel(use_touch)
	await open_bag(use_touch)
	await select_slot(0, use_touch)
	await use_slot(use_touch)
	check(game.session.day == 2 and game.session.equipment.programming_xp == 20 and game.session.equipment.laptop_charge == 50, "Sleep retains battery and enables the next day's practice")
	await close_bag(use_touch)
	await reset_day()
	check(game.session.equipment.laptop_charge == 100 and game.session.equipment.programming_xp == 0 and campus.world.get_node("HomeEquipment/Laptop").visible, "Fresh games reset battery, skills, and equipment pickups")
