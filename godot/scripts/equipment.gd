extends RefCounted
## Carried equipment effects and battery state live as long as the day session.

const Inventory = preload("res://scripts/inventory.gd")
const PICKUPS := ["laptop", "calculator", "charger", "wallet"]
const PRACTICE_XP := 10
const LAPTOP_COST := 25
const BUS_FARE := 20

var inventory: Inventory
var laptop_charge := 100
var programming_xp := 0
var mathematics_xp := 0
var last_programming_day := 0
var last_mathematics_day := 0

func _init(backpack: Inventory) -> void:
	inventory = backpack

func collect(item_id: String, location: String) -> String:
	if location != "home" or item_id not in PICKUPS:
		return "Your equipment is on the shelf at home."
	var name: String = inventory.definition(item_id).name
	if inventory.has(item_id):
		return "%s is already in your backpack." % name
	if not inventory.add(item_id):
		return "Your backpack is full. %s stays on the shelf. Use the Return items marker to free a slot." % name
	return "%s added to your backpack." % name

func store(item_id: String, location: String) -> String:
	if location != "home":
		return "Return items to their shelf at home."
	if not inventory.remove(item_id):
		return "That item is not in your backpack."
	return "%s returned to its place at home. You can pick it up again." % inventory.definition(item_id).name

func use(item_id: String, location: String, day: int, money: int) -> String:
	if not inventory.has(item_id):
		return "That item is not in your backpack."
	match item_id:
		"wallet":
			return "Wallet: ₱%d available · %d bus ride(s) at ₱20 each. Keep ₱40 for a return commute." % [money, maxi(0, floori(float(money) / BUS_FARE))]
		"charger":
			if not inventory.has("laptop"):
				return "Bring your laptop to charge it."
			if location != "home":
				return "The power outlet is on your equipment shelf at home."
			if laptop_charge == 100:
				return "Laptop battery is already at 100%."
			laptop_charge = 100
			return "Laptop charged to 100%. The charger stays in your backpack."
		"laptop", "calculator":
			if location not in ["home", "campus", "classroom", "cafeteria", "programming_lab", "electronics_lab", "library"]:
				return "Find a quiet spot at home or on campus to practice."
			if item_id == "laptop":
				if last_programming_day == day:
					return "Today's coding practice is complete. Programming XP: %d · Battery: %d%%. Practice again tomorrow." % [programming_xp, laptop_charge]
				if laptop_charge < LAPTOP_COST:
					return "Laptop battery: %d%%. Bring your laptop and charger to the home outlet before more practice." % laptop_charge
				laptop_charge -= LAPTOP_COST
				programming_xp += PRACTICE_XP
				last_programming_day = day
				return "You practice making a small maze game. +10 programming XP · Total: %d · Battery: %d%%." % [programming_xp, laptop_charge]
			if last_mathematics_day == day:
				return "Today's calculator practice is complete. Mathematics XP: %d. Practice again tomorrow." % mathematics_xp
			mathematics_xp += PRACTICE_XP
			last_mathematics_day = day
			return "You practice a few launch-angle calculations. +10 mathematics XP · Total: %d." % mathematics_xp
	return "This item has no equipment action."
