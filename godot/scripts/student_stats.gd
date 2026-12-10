extends RefCounted
## Session-owned student stress, academic standing, and daily recovery rules.

const MIN_STRESS := 0
const MAX_STRESS := 100
const STARTING_STRESS := 0
const MIN_GRADE_STANDING := 0
const MAX_GRADE_STANDING := 100
const STARTING_GRADE_STANDING := 75
const EXCELLENT_MINIMUM := 90
const GOOD_MINIMUM := 60
const RECOGNITION_BONUS := 50
const SLEEP_STRESS_RECOVERY := 20
const LOW_ENERGY_THRESHOLD := 20
const LOW_ENERGY_STRESS := 5
const MEAL_PRICE := 50
const MEAL_ENERGY_RECOVERY := 40
const MEAL_FINANCE_XP := 5

var stress := STARTING_STRESS
var grade_standing := STARTING_GRADE_STANDING

func standing_label() -> String:
	if grade_standing >= EXCELLENT_MINIMUM:
		return "Excellent Standing"
	if grade_standing >= GOOD_MINIMUM:
		return "Good Standing"
	return "Probation"

func standing_feedback() -> String:
	if grade_standing >= EXCELLENT_MINIMUM:
		return "Your Excellent Standing earns a ₱50 daily recognition bonus."
	if grade_standing >= GOOD_MINIMUM:
		return "Your academic standing is steady."
	return "You're on Probation. Focus on classes and assignments to recover."

func add_stress(amount: int) -> int:
	var previous := stress
	stress = clampi(stress + amount, MIN_STRESS, MAX_STRESS)
	return stress - previous

func adjust_standing(amount: int) -> int:
	var previous := grade_standing
	grade_standing = clampi(grade_standing + amount, MIN_GRADE_STANDING, MAX_GRADE_STANDING)
	return grade_standing - previous

func apply_low_energy_stress(current_energy: int) -> int:
	if current_energy <= LOW_ENERGY_THRESHOLD:
		return add_stress(LOW_ENERGY_STRESS)
	return 0

func apply_sleep_recovery() -> Dictionary:
	var recovered := -add_stress(-SLEEP_STRESS_RECOVERY)
	return {
		"stress_recovered": recovered,
		"recognition_bonus": RECOGNITION_BONUS if grade_standing >= EXCELLENT_MINIMUM else 0,
	}
