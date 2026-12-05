extends "res://tests/support/exploration_test_base.gd"

const Inventory = preload("res://scripts/inventory.gd")
const Equipment = preload("res://scripts/equipment.gd")

func run() -> void:
	pickup_and_storage_capacity()
	programming_battery_and_daily_limit()
	calculator_and_location_rejection()
	charger_requirements()
	wallet_and_session_isolation()
	finish()

func pickup_and_storage_capacity() -> void:
	var bag := Inventory.new()
	var equipment := Equipment.new(bag)
	for item in ["student_id", "notebook", "wallet", "laptop", "calculator"]:
		bag.add(item)
	check(equipment.collect("charger", "home").contains("full") and not bag.has("charger"), "Full bag leaves equipment available at home")
	check(equipment.store("wallet", "campus").contains("home") and bag.has("wallet"), "Items cannot be stored away from home")
	check(equipment.store("wallet", "home").contains("returned") and bag.size() == 4, "Home storage frees a slot without consuming the item")
	check(equipment.collect("charger", "home").contains("added") and bag.size() == 5, "A waiting pickup can fill the freed slot")
	check(equipment.collect("laptop", "home").contains("already") and bag.size() == 5, "Duplicate equipment pickup does not change capacity")
	equipment.store("charger", "home")
	check(equipment.collect("charger", "campus").contains("home") and not bag.has("charger"), "Equipment cannot be collected away from its home shelf")

func programming_battery_and_daily_limit() -> void:
	var bag := Inventory.new()
	bag.add("laptop")
	var equipment := Equipment.new(bag)
	check(equipment.use("laptop", "home", 1, 0).contains("+10 programming") and equipment.laptop_charge == 75, "Coding practice earns skill XP and spends battery")
	equipment.use("laptop", "home", 1, 0)
	check(equipment.programming_xp == 10 and equipment.laptop_charge == 75, "Repeated daily practice cannot duplicate rewards or battery costs")
	for day in [2, 3, 4]:
		equipment.use("laptop", "home", day, 0)
	check(equipment.programming_xp == 40 and equipment.laptop_charge == 0, "Programming practice persists across days until the battery is empty")
	check(equipment.use("laptop", "home", 5, 0).contains("charger") and equipment.programming_xp == 40 and equipment.last_programming_day == 4, "Empty battery rejects practice without partial progress")

func calculator_and_location_rejection() -> void:
	var bag := Inventory.new()
	bag.add("calculator")
	bag.add("laptop")
	var equipment := Equipment.new(bag)
	check(equipment.use("calculator", "intramuros", 1, 0).contains("quiet") and equipment.mathematics_xp == 0, "Street calculator practice rejects without XP")
	check(equipment.use("laptop", "intramuros", 1, 0).contains("quiet") and equipment.laptop_charge == 100, "Street coding rejects without battery cost")
	equipment.use("calculator", "classroom", 1, 0)
	equipment.use("calculator", "campus", 1, 0)
	check(equipment.mathematics_xp == 10, "Classroom and campus share the same daily math practice limit")
	equipment.use("calculator", "home", 2, 0)
	check(equipment.mathematics_xp == 20 and bag.has("calculator"), "A new day enables another reusable calculator practice")

func charger_requirements() -> void:
	var bag := Inventory.new()
	bag.add("charger")
	var equipment := Equipment.new(bag)
	equipment.laptop_charge = 25
	check(equipment.use("charger", "home", 1, 0).contains("Bring your laptop") and equipment.laptop_charge == 25, "Charger needs the carried laptop")
	bag.add("laptop")
	check(equipment.use("charger", "campus", 1, 0).contains("outlet") and equipment.laptop_charge == 25, "Charging requires the home outlet")
	check(equipment.use("charger", "home", 1, 0).contains("100%") and equipment.laptop_charge == 100 and bag.has("charger"), "Home charger restores battery and remains reusable")
	check(equipment.use("charger", "home", 1, 0).contains("already") and equipment.laptop_charge == 100, "Already charged feedback leaves battery bounded")

func wallet_and_session_isolation() -> void:
	var bag := Inventory.new()
	bag.add("wallet")
	var equipment := Equipment.new(bag)
	check(equipment.use("wallet", "intramuros", 1, 39).contains("1 bus ride") and bag.has("wallet"), "Wallet budget uses live money and affordable whole bus fares")
	check(equipment.use("laptop", "home", 1, 0).contains("not in") and equipment.programming_xp == 0, "Using missing equipment cannot grant XP")
	equipment.laptop_charge = 0
	var other := Equipment.new(Inventory.new())
	check(other.laptop_charge == 100 and other.programming_xp == 0 and other.inventory.is_empty(), "Fresh equipment sessions do not share inventory or battery")
