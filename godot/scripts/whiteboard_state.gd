extends RefCounted
## Session-owned interactive whiteboard problem bank and daily reward tracking
## across Mapúa BS Computer Engineering classrooms grouped by nature.

const DAILY_XP_REWARD := 5

const ROOM_NATURES := {
	"classroom": "Classroom 101  ·  Lecture (Main Building)",
	"chemistry_lab": "Chemistry Lab (N401)  ·  North Building",
	"physics_lab": "Physics Lab (W312)  ·  West Building",
	"programming_lab": "Programming Lab (N302)  ·  North Building",
	"electronics_lab": "Electronics Lab (N305)  ·  North Building",
}

const ROOM_COURSES := {
	"classroom": ["academics", "math", "ged"],
	"chemistry_lab": ["chemistry"],
	"physics_lab": ["physics"],
	"programming_lab": ["programming"],
	"electronics_lab": ["electronics"],
}

const COURSE_LABELS := {
	"academics": "Academics",
	"math": "Math",
	"ged": "GED",
	"chemistry": "Chemistry",
	"physics": "Physics",
	"programming": "Programming",
	"electronics": "Electronics",
}

const COURSE_SKILLS := {
	"academics": "academics",
	"math": "math",
	"ged": "academics",
	"chemistry": "science",
	"physics": "science",
	"programming": "programming",
	"electronics": "electronics",
}

const PROBLEM_BANK := {
	"academics": [
		{
			"id": "acad-glider-cg",
			"title": "Glider Stability",
			"prompt": "Your paper glider pitches nose-up and stalls. What moves its balance forward?",
			"choices": [
				"Add a paperclip to the nose",
				"Bend both wingtips down",
				"Cut the nose shorter",
				"Add tape to the tail",
			],
			"correct_index": 0,
			"hint": "It is tail-heavy—add weight to the front.",
			"explanation": "Weight at the nose moves the center of gravity forward.",
		},
		{
			"id": "acad-si-force",
			"title": "Engineering SI Units",
			"prompt": "What is one Newton (1 N) in SI base units?",
			"choices": [
				"kg · m / s",
				"kg · m / s²",
				"kg · m² / s²",
				"kg / (m · s²)",
			],
			"correct_index": 1,
			"hint": "Use F = m × a (kg times m/s²).",
			"explanation": "Force = mass × acceleration, so 1 N = 1 kg · m / s².",
		},
		{
			"id": "acad-cpu-cache",
			"title": "Computer Architecture",
			"prompt": "Which memory is closest to the CPU and fastest to read?",
			"choices": [
				"NVMe SSD",
				"Main RAM",
				"L1 cache / CPU registers",
				"External flash drive",
			],
			"correct_index": 2,
			"hint": "Smaller memory right on the CPU chip is fastest.",
			"explanation": "Registers and L1 cache sit on the CPU die for near-instant access.",
		},
		{
			"id": "acad-control-var",
			"title": "Experimental Method",
			"prompt": "When testing how wing angle affects flight distance, why keep launch speed the same?",
			"choices": [
				"So only wing angle changes the result",
				"So every glider lands in the same spot",
				"Because launch speed does not matter",
				"To avoid measuring more than once",
			],
			"correct_index": 0,
			"hint": "Keep other factors fixed so you test one change at a time.",
			"explanation": "A constant launch speed isolates wing angle as the cause.",
		},
	],
	"math": [
		{
			"id": "math-derivative-power",
			"title": "Calculus: Power Rule",
			"prompt": "Find the derivative f'(x) of f(x) = 3x² + 5x − 2.",
			"choices": [
				"3x + 5",
				"6x + 5",
				"6x² + 5",
				"6x − 2",
			],
			"correct_index": 1,
			"hint": "Use d/dx (a·xⁿ) = a·n·xⁿ⁻¹; constants become 0.",
			"explanation": "d/dx(3x²) = 6x, d/dx(5x) = 5, and d/dx(−2) = 0.",
		},
		{
			"id": "math-matrix-det",
			"title": "Linear Algebra: 2×2 Determinant",
			"prompt": "What is the determinant of [[4, 2], [1, 3]]?",
			"choices": [
				"10",
				"14",
				"8",
				"6",
			],
			"correct_index": 0,
			"hint": "For [[a, b], [c, d]], compute (a × d) − (b × c).",
			"explanation": "(4 × 3) − (2 × 1) = 12 − 2 = 10.",
		},
		{
			"id": "math-discrete-subsets",
			"title": "Discrete Math: Power Set",
			"prompt": "How many subsets does a set with 4 items have?",
			"choices": [
				"8",
				"12",
				"16",
				"24",
			],
			"correct_index": 2,
			"hint": "A set of n items has 2ⁿ subsets.",
			"explanation": "With n = 4, there are 2⁴ = 16 subsets.",
		},
		{
			"id": "math-trig-sin30",
			"title": "Trigonometry: Special Angles",
			"prompt": "What is sin(30°) + cos(60°)?",
			"choices": [
				"0",
				"1/2",
				"1",
				"√3",
			],
			"correct_index": 2,
			"hint": "Both sin(30°) and cos(60°) equal 1/2.",
			"explanation": "1/2 + 1/2 = 1.",
		},
	],
	"ged": [
		{
			"id": "ged-ethics-framework",
			"title": "GED107 · Engineering Ethics",
			"prompt": "You spot a safety flaw right before a deadline. What should you do?",
			"choices": [
				"Hide it to ship on time",
				"Report it and fix it before release",
				"Blame a teammate",
				"Skip safety tests to save budget",
			],
			"correct_index": 1,
			"hint": "Public safety and honesty come first.",
			"explanation": "Reporting and fixing hazards protects users.",
		},
		{
			"id": "ged-sts-impact",
			"title": "GED104 · Science, Tech & Society",
			"prompt": "Why judge new tech on more than just speed?",
			"choices": [
				"Its social, ethical, and environmental effects matter too",
				"Speed never matters in engineering",
				"Only old tech can be studied",
				"Society has no effect on engineering",
			],
			"correct_index": 0,
			"hint": "Think about how tech affects people and the environment.",
			"explanation": "Good engineering weighs community and environmental impact.",
		},
		{
			"id": "ged-comm-audience",
			"title": "GED106 · Purposive Communication",
			"prompt": "How should you present a technical design to non-engineers?",
			"choices": [
				"Fill slides with jargon and raw logs",
				"Use plain words, clear goals, and simple visuals",
				"Read the source code line by line",
				"Leave out the conclusion",
			],
			"correct_index": 1,
			"hint": "Match your words and visuals to your audience.",
			"explanation": "Plain language and clear visuals help everyone follow along.",
		},
		{
			"id": "ged-history-primary",
			"title": "GED103 · Philippine History",
			"prompt": "Which of these is a primary source about old Intramuros?",
			"choices": [
				"A modern blog summarizing a textbook",
				"An original 1800s map or letter from Intramuros",
				"A recent movie set in Manila",
				"An unsourced trivia post",
			],
			"correct_index": 1,
			"hint": "Primary sources come directly from the time period.",
			"explanation": "Original maps and letters are firsthand records from that era.",
		},
	],
	"chemistry": [
		{
			"id": "chem-molarity",
			"title": "Solution Molarity",
			"prompt": "You dissolve 0.50 mol of NaCl in 0.25 L of solution. What is its molarity (mol / L)?",
			"choices": [
				"0.125 M",
				"0.50 M",
				"2.0 M",
				"4.0 M",
			],
			"correct_index": 2,
			"hint": "Divide moles by liters: 0.50 / 0.25.",
			"explanation": "0.50 mol / 0.25 L = 2.0 M.",
		},
		{
			"id": "chem-ph-scale",
			"title": "Acids, Bases & pH",
			"prompt": "A solution has pH 3.0 at 25 °C. What is it?",
			"choices": [
				"Strongly acidic",
				"Neutral",
				"Weakly basic",
				"Strongly basic",
			],
			"correct_index": 0,
			"hint": "pH 7 is neutral; below 7 is acidic.",
			"explanation": "pH 3.0 is well below 7, so it is acidic.",
		},
		{
			"id": "chem-balance-water",
			"title": "Balancing Equations",
			"prompt": "Which equation is balanced for hydrogen and oxygen forming water?",
			"choices": [
				"H₂ + O₂ → H₂O",
				"2 H₂ + O₂ → 2 H₂O",
				"H₂ + 2 O₂ → 2 H₂O",
				"2 H₂ + 2 O₂ → H₂O",
			],
			"correct_index": 1,
			"hint": "Count H and O atoms on both sides.",
			"explanation": "2 H₂ + O₂ → 2 H₂O has 4 H and 2 O on each side.",
		},
		{
			"id": "chem-bonding",
			"title": "Chemical Bonding",
			"prompt": "Which bond joins two nonmetals by sharing electrons (like in H₂O)?",
			"choices": [
				"Ionic bond",
				"Metallic bond",
				"Covalent bond",
				"Nuclear bond",
			],
			"correct_index": 2,
			"hint": "Ionic bonds transfer electrons; this one shares them.",
			"explanation": "Covalent bonds share electron pairs between nonmetals.",
		},
	],
	"physics": [
		{
			"id": "phys-newton-second",
			"title": "Newton's Second Law",
			"prompt": "A 20 N force pushes a 4 kg cart on a smooth track. What is its acceleration?",
			"choices": [
				"0.2 m/s²",
				"5 m/s²",
				"16 m/s²",
				"80 m/s²",
			],
			"correct_index": 1,
			"hint": "Use a = F / m.",
			"explanation": "a = 20 N / 4 kg = 5 m/s².",
		},
		{
			"id": "phys-kinematics",
			"title": "Constant Acceleration",
			"prompt": "Starting from rest, a glider speeds up at 3 m/s² for 4 s. What is its final speed?",
			"choices": [
				"0.75 m/s",
				"7 m/s",
				"12 m/s",
				"24 m/s",
			],
			"correct_index": 2,
			"hint": "Use v = a × t.",
			"explanation": "v = 3 m/s² × 4 s = 12 m/s.",
		},
		{
			"id": "phys-kinetic-energy",
			"title": "Kinetic Energy",
			"prompt": "A 2 kg object moves at 3 m/s. What is its kinetic energy (½ m v²)?",
			"choices": [
				"3 J",
				"6 J",
				"9 J",
				"18 J",
			],
			"correct_index": 2,
			"hint": "Square speed first (3² = 9), then multiply by ½ × 2.",
			"explanation": "KE = 0.5 × 2 × 3² = 9 J.",
		},
		{
			"id": "phys-wave-speed",
			"title": "Waves & Optics",
			"prompt": "A wave has frequency 50 Hz and wavelength 2 m. What is its speed (v = f × λ)?",
			"choices": [
				"25 m/s",
				"52 m/s",
				"100 m/s",
				"200 m/s",
			],
			"correct_index": 2,
			"hint": "Multiply frequency by wavelength.",
			"explanation": "50 Hz × 2 m = 100 m/s.",
		},
	],
	"programming": [
		{
			"id": "prog-loop-sum",
			"title": "Loop Output Trace",
			"prompt": "total = 0\nfor i in [2, 4, 6]:\n    total = total + i\nprint(total)\nWhat does this print?",
			"choices": [
				"6",
				"10",
				"12",
				"14",
			],
			"correct_index": 2,
			"hint": "Add each number in the list: 2 + 4 + 6.",
			"explanation": "2 + 4 + 6 = 12.",
		},
		{
			"id": "prog-stack-lifo",
			"title": "Data Structures: Stack",
			"prompt": "You push A, B, then C onto a stack, then call pop(). What comes out?",
			"choices": [
				"A",
				"B",
				"C",
				"Empty error",
			],
			"correct_index": 2,
			"hint": "Stacks are Last In, First Out (LIFO).",
			"explanation": "C went in last, so pop() returns C first.",
		},
		{
			"id": "prog-bigo-hash",
			"title": "Algorithm Complexity",
			"prompt": "What is the average lookup time in a hash table?",
			"choices": [
				"O(1)",
				"O(log n)",
				"O(n)",
				"O(n²)",
			],
			"correct_index": 0,
			"hint": "Hashing jumps straight to the key's slot.",
			"explanation": "Hash tables find keys in O(1) average time.",
		},
		{
			"id": "prog-oop-encap",
			"title": "Object-Oriented Programming",
			"prompt": "Hiding an object's data and exposing only safe methods is called:",
			"choices": [
				"Encapsulation",
				"Recursion",
				"Overclocking",
				"Compilation",
			],
			"correct_index": 0,
			"hint": "Think of keeping private fields inside a capsule.",
			"explanation": "Encapsulation protects internal state behind methods.",
		},
	],
	"electronics": [
		{
			"id": "elec-ohms-law",
			"title": "Ohm's Law Check",
			"prompt": "A 12 V supply powers a 4 Ω resistor (V = I × R). What is the current?",
			"choices": [
				"0.33 A",
				"3 A",
				"8 A",
				"48 A",
			],
			"correct_index": 1,
			"hint": "Use I = V / R.",
			"explanation": "I = 12 V / 4 Ω = 3 A.",
		},
		{
			"id": "elec-series-resistors",
			"title": "Series Resistance",
			"prompt": "Three resistors (100 Ω, 220 Ω, 330 Ω) are in series. What is the total resistance?",
			"choices": [
				"54 Ω",
				"330 Ω",
				"650 Ω",
				"750 Ω",
			],
			"correct_index": 2,
			"hint": "Add series resistors directly.",
			"explanation": "100 + 220 + 330 = 650 Ω.",
		},
		{
			"id": "elec-parallel-resistors",
			"title": "Parallel Resistance",
			"prompt": "Two 10 Ω resistors are connected in parallel. What is the total resistance?",
			"choices": [
				"2 Ω",
				"5 Ω",
				"10 Ω",
				"20 Ω",
			],
			"correct_index": 1,
			"hint": "Two equal resistors in parallel cut resistance in half.",
			"explanation": "10 Ω / 2 = 5 Ω.",
		},
		{
			"id": "elec-logic-nand",
			"title": "Digital Logic: NAND Gate",
			"prompt": "A 2-input NAND gate gets A = 1 and B = 1. What is the output?",
			"choices": [
				"0",
				"1",
				"2",
				"Undefined",
			],
			"correct_index": 0,
			"hint": "NAND is NOT(A AND B).",
			"explanation": "1 AND 1 = 1; inverting gives 0.",
		},
	],
}

var _solved_ids: Dictionary = {}
var _bonus_day_by_course: Dictionary = {}
var _index_by_course: Dictionary = {}

func has_whiteboard(room: String) -> bool:
	return ROOM_COURSES.has(room)

func room_nature(room: String) -> String:
	return String(ROOM_NATURES.get(room, ""))

func courses_for_room(room: String) -> Array[String]:
	var result: Array[String] = []
	if not ROOM_COURSES.has(room):
		return result
	for entry in ROOM_COURSES[room]:
		result.append(String(entry))
	return result

func course_label(course: String) -> String:
	return String(COURSE_LABELS.get(course, course.capitalize()))

func skill_for_course(course: String) -> String:
	return String(COURSE_SKILLS.get(course, course))

func default_course_for_room(room: String, weekday: String) -> String:
	var courses := courses_for_room(room)
	if courses.is_empty():
		return ""
	if room == "classroom":
		if weekday == "Tuesday":
			return "math"
		if weekday == "Thursday":
			return "ged"
		return "academics"
	return courses[0]

func total_count(course: String) -> int:
	if not PROBLEM_BANK.has(course):
		return 0
	return PROBLEM_BANK[course].size()

func solved_count(course: String) -> int:
	if not PROBLEM_BANK.has(course):
		return 0
	var count := 0
	for problem in PROBLEM_BANK[course]:
		if _solved_ids.has(problem["id"]):
			count += 1
	return count

func is_problem_solved(problem_id: String) -> bool:
	return _solved_ids.has(problem_id)

func is_daily_bonus_claimed(course: String, day: int) -> bool:
	return int(_bonus_day_by_course.get(course, 0)) == day

func _current_index(course: String, day: int) -> int:
	var count := total_count(course)
	if count == 0:
		return 0
	if not _index_by_course.has(course):
		_index_by_course[course] = posmod(maxi(day, 1) - 1, count)
	return posmod(int(_index_by_course[course]), count)

func current_problem(course: String, day: int) -> Dictionary:
	if not PROBLEM_BANK.has(course):
		return {}
	var bank: Array = PROBLEM_BANK[course]
	if bank.is_empty():
		return {}
	var index := _current_index(course, day)
	var problem: Dictionary = bank[index].duplicate(true)
	problem["index"] = index
	problem["total"] = bank.size()
	problem["solved"] = is_problem_solved(String(problem["id"]))
	return problem

func advance_problem(course: String, day: int) -> Dictionary:
	var count := total_count(course)
	if count == 0:
		return {}
	var current := _current_index(course, day)
	var bank: Array = PROBLEM_BANK[course]
	var chosen := posmod(current + 1, count)
	for step in range(1, count):
		var candidate := posmod(current + step, count)
		if not is_problem_solved(String(bank[candidate]["id"])):
			chosen = candidate
			break
	_index_by_course[course] = chosen
	return current_problem(course, day)

func submit_answer(course: String, day: int, choice_index: int) -> Dictionary:
	var problem := current_problem(course, day)
	if problem.is_empty():
		return {
			"ok": false,
			"correct": false,
			"xp_reward": 0,
			"skill": "",
			"daily_bonus_awarded": false,
			"message": "No questions for this subject.",
		}
	var choices: Array = problem["choices"]
	if choice_index < 0 or choice_index >= choices.size():
		return {
			"ok": false,
			"correct": false,
			"xp_reward": 0,
			"skill": skill_for_course(course),
			"daily_bonus_awarded": false,
			"message": "Pick an answer first.",
		}
	var skill := skill_for_course(course)
	if choice_index != int(problem["correct_index"]):
		return {
			"ok": true,
			"correct": false,
			"choice_index": choice_index,
			"xp_reward": 0,
			"skill": skill,
			"daily_bonus_awarded": false,
			"hint": String(problem["hint"]),
			"solved_count": solved_count(course),
			"total_count": total_count(course),
			"message": "Try again. Hint: %s" % String(problem["hint"]),
		}
	_solved_ids[String(problem["id"])] = true
	var bonus_awarded := not is_daily_bonus_claimed(course, day)
	var xp_reward := DAILY_XP_REWARD if bonus_awarded else 0
	if bonus_awarded:
		_bonus_day_by_course[course] = day
	var explanation := String(problem["explanation"])
	var message := ""
	if bonus_awarded:
		message = "Correct! +%d %s XP. %s" % [
			xp_reward,
			skill.capitalize(),
			explanation,
		]
	else:
		message = "Correct! (Practice) %s" % explanation
	return {
		"ok": true,
		"correct": true,
		"choice_index": choice_index,
		"xp_reward": xp_reward,
		"skill": skill,
		"daily_bonus_awarded": bonus_awarded,
		"explanation": explanation,
		"solved_count": solved_count(course),
		"total_count": total_count(course),
		"message": message,
	}

func board_summary(room: String, day: int, weekday: String, active_course := "") -> Dictionary:
	if not has_whiteboard(room):
		return {}
	var course := active_course if (not active_course.is_empty() and active_course in courses_for_room(room)) else default_course_for_room(room, weekday)
	var problem := current_problem(course, day)
	var claimed := is_daily_bonus_claimed(course, day)
	var solved := solved_count(course)
	var total := total_count(course)
	var heading := "%s  ·  %s" % [room_nature(room).split("  ·  ")[0].to_upper(), course_label(course).to_upper()]
	var prompt_line := "Q%d: %s" % [int(problem.get("index", 0)) + 1, String(problem.get("title", "Quick Problem"))]
	var status_line := ""
	if claimed:
		status_line = "✓ Daily %s board solved (%d/%d mastered)" % [course_label(course), solved, total]
	else:
		status_line = "Solve at Whiteboard for +%d %s XP (%d/%d mastered)" % [DAILY_XP_REWARD, skill_for_course(course).capitalize(), solved, total]
	return {
		"heading": heading,
		"prompt": prompt_line,
		"problem_prompt": String(problem.get("prompt", "Answer a question on the whiteboard.")),
		"status": status_line,
		"solved": claimed,
	}
