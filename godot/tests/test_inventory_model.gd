extends "res://tests/support/exploration_test_base.gd"

const Inventory = preload("res://scripts/inventory.gd")

func run() -> void:
	test_capacity_and_duplicates()
	test_removal_preserves_slot_positions()
	test_sessions_and_returned_data_are_independent()
	finish()

func test_capacity_and_duplicates() -> void:
	var bag := Inventory.new()
	check(not bag.add("unknown") and bag.is_empty(), "Unknown items cannot enter the backpack")
	for item in ["student_id", "notebook", "wallet", "laptop", "calculator"]:
		bag.add(item)
	check(bag.size() == 5 and not bag.add("charger"), "Five occupied slots reject another item without loss")
	check(not bag.add("student_id") and bag.size() == 5, "Unique items cannot be duplicated")

func test_removal_preserves_slot_positions() -> void:
	var bag := Inventory.new()
	bag.add("student_id")
	bag.add("notebook")
	check(bag.remove("student_id") and bag.item_at(1) == "notebook" and bag.item_at(0) == "", "Removing an item leaves other slot positions intact")
	check(bag.add("wallet") and bag.item_at(0) == "wallet", "New item fills the vacant slot")
	check(not bag.remove("missing") and bag.item_at(-1) == "" and bag.item_at(5) == "", "Missing items and invalid slots are handled safely")

func test_sessions_and_returned_data_are_independent() -> void:
	var first := Inventory.new()
	var second := Inventory.new()
	first.add("student_id")
	first.items().clear()
	first.definition("student_id")["name"] = "Changed"
	check(first.has("student_id") and second.is_empty(), "Inventory copies and separate sessions cannot change ownership")
	check(first.definition("student_id").name == "Student ID", "Callers cannot mutate shared item definitions")
