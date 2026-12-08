extends RefCounted
## In-memory student progress, owned by one game and independent of level lifetime.

const Inventory = preload("res://scripts/inventory.gd")
const Equipment = preload("res://scripts/equipment.gd")
const ALLOWANCE := 250
const BUS_FARE := 20
const MAX_ENERGY := 100
const STUDY_ENERGY := 10
const STUDY_XP := 10
const CLASS_ENERGY := 5
const CLASS_XP := 15

var day := 1
var location := "home"
var money := 0
var energy := MAX_ENERGY
var academic_xp := 0
var health_xp := 0
var commuting_xp := 0
var last_allowance_day := 0
var last_study_day := 0
var last_class_day := 0
var inventory := Inventory.new()
var equipment := Equipment.new(inventory)
var temporary_pass_day := 0
var admin_checked_in := false

func can_enter_campus() -> bool:
	return inventory.has("student_id") or temporary_pass_day == day

func talk_to_guard() -> String:
	if location != "campus":
		return "The guard is at the Muralla campus entrance."
	if inventory.has("student_id"):
		return "Guard: Student ID verified. You may proceed through the gate."
	if temporary_pass_day == day:
		return "Guard: Temporary campus pass verified. You may enter today."
	return "Guard: Please bring your Student ID, or visit the Admin Office along Muralla for a temporary campus pass. The office entrance is outside the gate."

func visit_admin() -> String:
	if location != "campus":
		return "The Admin Office is beside the campus entrance."
	if inventory.has("student_id"):
		if admin_checked_in:
			return "Admin: Your enrollment record is already active."
		admin_checked_in = true
		academic_xp += 5
		return "Admin: Student ID verified. Your enrollment record is now active. +5 academic XP."
	if temporary_pass_day == day:
		return "Admin: Your temporary campus pass is already active for today. You can use the gate."
	temporary_pass_day = day
	return "Admin: Here is a temporary campus pass for today. Bring your Student ID tomorrow. Return to the Muralla gate when you're ready."

func collect_allowance() -> String:
	if last_allowance_day == day:
		return "Mom: You already have today's allowance. Spend it wisely!"
	money += ALLOWANCE
	last_allowance_day = day
	return "Mom: Here's ₱250 for today. Your notebook is on the desk. Have a good day!"

func collect_notebook() -> String:
	if inventory.has("notebook"):
		return "Your notebook is already in your backpack."
	if not inventory.add("notebook"):
		return "Your backpack is full. The notebook stays on the desk."
	return "Notebook added to your backpack. Take it to the study desk in the Main Building lounge."

func collect_student_id() -> String:
	if inventory.has("student_id"):
		return "Your Student ID is already in your backpack."
	if not inventory.add("student_id"):
		return "Your backpack is full. Your Student ID stays on the bedside table."
	return "Student ID added to your backpack. Keep it with you on campus."

func use_item(item_id: String) -> String:
	if not inventory.has(item_id):
		return "That item is not in your backpack."
	if item_id == "notebook":
		return study()
	if item_id in ["laptop", "calculator", "charger", "wallet"]:
		if item_id in ["laptop", "calculator"] and location in ["campus", "classroom"] and not can_enter_campus():
			return "Bring your Student ID or today's temporary pass before practicing on campus."
		return equipment.use(item_id, location, day, money)
	return inventory.definition(item_id).get("message", "You inspect the item.")

func collect_equipment(item_id: String) -> String:
	return equipment.collect(item_id, location)

func store_item(item_id: String) -> String:
	return equipment.store(item_id, location)

func travel(destination: String) -> bool:
	if [location, destination] not in [["home", "intramuros"], ["intramuros", "home"]] or money < BUS_FARE:
		return false
	money -= BUS_FARE
	commuting_xp += 5
	location = destination
	return true

func walk_to(destination: String) -> bool:
	if [location, destination] not in [["intramuros", "campus"], ["campus", "intramuros"]]:
		return false
	location = destination
	return true

func enter_classroom() -> bool:
	if location != "campus" or not can_enter_campus():
		return false
	location = "classroom"
	return true

func leave_classroom() -> bool:
	if location != "classroom":
		return false
	location = "campus"
	return true

func attend_class() -> String:
	if location != "classroom":
		return "Meet the professor in the Main Building classroom."
	if not can_enter_campus():
		return "Bring your Student ID or today's temporary pass before joining class."
	if last_class_day == day:
		return "You've joined today's lesson. Feel free to look around or explore campus."
	if energy < CLASS_ENERGY:
		return "You're too tired for class. Head home and rest first."
	energy -= CLASS_ENERGY
	academic_xp += CLASS_XP
	last_class_day = day
	return "You try a paper glider with the class and compare how far it travels. Lesson complete! +15 academic XP · −5 energy. You're free to explore."

func study() -> String:
	if location not in ["campus", "classroom"]:
		return "The study desk is on campus."
	if not can_enter_campus():
		return "Campus entry needs your Student ID or today's temporary pass. Visit the guard or Admin Office first."
	if not inventory.has("notebook"):
		return "You need your notebook. Pick it up from the desk at home."
	if energy < STUDY_ENERGY:
		return "You're too tired to study. Head home and sleep to recover energy."
	energy -= STUDY_ENERGY
	academic_xp += STUDY_XP
	last_study_day = day
	return "Study complete! +10 academic XP · −10 energy. You can explore, study again, or take the bus home."

func walk_home() -> void:
	location = "home"

func sleep() -> String:
	if location != "home":
		return "Head home to sleep."
	day += 1
	temporary_pass_day = 0
	energy = MAX_ENERGY
	health_xp += 10
	return "Good morning! Day %d begins. Energy restored. Mom has a new allowance for you." % day

func objective() -> String:
	if location == "classroom":
		if last_class_day == day:
			return "Today's lesson is done. Explore the room or return to the lounge when you're ready."
		return "Try the professor's lesson, browse the room, or use the doorway to return to the lounge."
	if location == "intramuros":
		return "Explore the plaza and wall walk. Follow the campus signs, or return to the bus stop for home."
	if location == "campus":
		if not can_enter_campus():
			return "Visit the guard at Muralla, or the Admin Office outside the gate for today's pass."
		if last_study_day == day:
			return "Walk back to Intramuros for the bus stop when you're ready to go home."
		if not inventory.has("notebook"):
			return "Explore campus or join a lesson in Classroom 101. Your notebook is at home if you want to study."
		return "Explore campus, join a Classroom 101 lesson, or study at the desk in the Main Building lounge."
	if last_study_day == day:
		return "Your study is done. Sleep in your bed to start the next day."
	if last_allowance_day != day:
		return "Talk to Mom for today's allowance."
	if not inventory.has("notebook"):
		return "Pick up your notebook from the desk."
	if not inventory.has("student_id"):
		return "Your Student ID is on the bedroom bedside table. Bring it to campus."
	return "The bus stop outside takes you to Intramuros for ₱20. Follow the street to campus."
