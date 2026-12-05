extends Node3D
## Authored shelf pickups are restored whenever an item is returned home.

const Inventory = preload("res://scripts/inventory.gd")
const PICKUP_NODES := {
	"laptop": "Laptop", "calculator": "Calculator", "charger": "Charger", "wallet": "Wallet",
}

func refresh(inventory: Inventory) -> void:
	for item_id in PICKUP_NODES:
		get_node(PICKUP_NODES[item_id]).visible = not inventory.has(item_id)
