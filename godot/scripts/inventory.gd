extends RefCounted
## Session-owned slots. Definitions are shared; item ownership is per game.

signal changed

const SLOT_COUNT := 5
const DEFINITIONS := {
	"student_id": {"name": "Student ID", "description": "Your Mapúa student identification card.", "action": "Inspect", "message": "You check your Student ID. Keep it with you."},
	"notebook": {"name": "Notebook", "description": "Lecture notes and a few sketches. Use it on campus to study.", "action": "Study"},
	"wallet": {"name": "Wallet", "description": "Check your available money and how many bus rides you can afford.", "action": "Check budget"},
	"laptop": {"name": "Laptop", "description": "Practice coding once each day at home or on campus. Uses 25% battery; charge at the home outlet.", "action": "Practice coding"},
	"calculator": {"name": "Calculator", "description": "Practice engineering math once each day at home or on campus.", "action": "Practice math"},
	"charger": {"name": "Charger", "description": "Bring this and your laptop to the home outlet to restore its battery.", "action": "Charge laptop"},
	"alex_calculator": {"name": "Alex's Calculator", "description": "Alex's scientific calculator found in the Library. Return it to Alex in the campus forecourt.", "action": "Inspect", "message": "Alex's scientific calculator. Return it to Alex in the campus forecourt."},
}

var _slots: Array[String] = ["", "", "", "", ""]

func add(item_id: String) -> bool:
	if not DEFINITIONS.has(item_id) or has(item_id) or not _slots.has(""):
		return false
	_slots[_slots.find("")] = item_id
	changed.emit()
	return true

func remove(item_id: String) -> bool:
	if not has(item_id):
		return false
	_slots[_slots.find(item_id)] = ""
	changed.emit()
	return true

func has(item_id: String) -> bool:
	return not item_id.is_empty() and _slots.has(item_id)

func item_at(index: int) -> String:
	return _slots[index] if index >= 0 and index < SLOT_COUNT else ""

func items() -> Array[String]:
	var result: Array[String] = []
	for item_id in _slots:
		if not item_id.is_empty():
			result.append(item_id)
	return result

func size() -> int:
	return items().size()

func is_empty() -> bool:
	return size() == 0

func definition(item_id: String) -> Dictionary:
	return DEFINITIONS.get(item_id, {}).duplicate()

func summary() -> String:
	var names := PackedStringArray()
	for item_id in items():
		names.append(DEFINITIONS[item_id].name)
	return ", ".join(names) if not names.is_empty() else "Empty"
