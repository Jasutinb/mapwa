extends RefCounted
## Session-owned skill XP registry across all tracked student disciplines.

const TRACKED_SKILLS := [
	"academics",
	"math",
	"science",
	"discipline",
	"programming",
	"electronics",
	"social",
	"finance",
	"commuting",
	"health",
]

var _xp: Dictionary = {}

func _init() -> void:
	for skill in TRACKED_SKILLS:
		_xp[skill] = 0

func add(skill: String, amount: int) -> int:
	if not _xp.has(skill):
		return 0
	if amount > 0:
		_xp[skill] = int(_xp[skill]) + amount
	return int(_xp[skill])

func get_xp(skill: String) -> int:
	return int(_xp.get(skill, 0))

func set_xp(skill: String, value: int) -> void:
	if _xp.has(skill):
		_xp[skill] = maxi(0, value)

func total_xp() -> int:
	var total := 0
	for value in _xp.values():
		total += int(value)
	return total

func all() -> Dictionary:
	return _xp.duplicate()
