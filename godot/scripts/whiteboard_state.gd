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
			"prompt": "Your paper glider pitches sharply nose-up and stalls mid-flight. Which adjustment moves the center of gravity forward?",
			"choices": [
				"Add a small paperclip near the nose",
				"Bend both wingtips straight down",
				"Cut the nose shorter by 2 cm",
				"Add tape to the trailing edge of the tail",
			],
			"correct_index": 0,
			"hint": "A nose-up stall usually means the glider is tail-heavy—shift weight toward the front.",
			"explanation": "Adding slight mass at the nose moves the center of gravity forward for a steadier glide.",
		},
		{
			"id": "acad-si-force",
			"title": "Engineering SI Units",
			"prompt": "In SI base units, one Newton (1 N) is equivalent to which combination?",
			"choices": [
				"kg · m / s",
				"kg · m / s²",
				"kg · m² / s²",
				"kg / (m · s²)",
			],
			"correct_index": 1,
			"hint": "Use F = m × a with mass in kg and acceleration in m/s².",
			"explanation": "Force equals mass times acceleration, so 1 N = 1 kg · m / s².",
		},
		{
			"id": "acad-cpu-cache",
			"title": "Computer Architecture",
			"prompt": "Which memory level sits closest to the CPU core with the lowest access latency?",
			"choices": [
				"NVMe solid-state drive",
				"Main RAM (DDR)",
				"L1 cache / CPU registers",
				"External flash storage",
			],
			"correct_index": 2,
			"hint": "In the memory hierarchy, smaller on-die memory is faster than off-chip RAM or disk.",
			"explanation": "CPU registers and L1 cache live directly on the processor die for single-cycle or few-cycle access.",
		},
		{
			"id": "acad-control-var",
			"title": "Experimental Method",
			"prompt": "When testing how wing angle affects glider range, why should launch speed stay constant across trials?",
			"choices": [
				"So wing angle is isolated as the tested independent variable",
				"To make every trial land at the exact same spot",
				"Because launch speed has no effect on flight",
				"To avoid recording more than one measurement",
			],
			"correct_index": 0,
			"hint": "Think about controlling confounding variables so results clearly reflect one change.",
			"explanation": "Holding launch speed constant isolates wing angle as the variable driving range differences.",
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
			"hint": "Apply d/dx (a·xⁿ) = a·n·xⁿ⁻¹ to each term; constants differentiate to 0.",
			"explanation": "d/dx(3x²) = 6x, d/dx(5x) = 5, and d/dx(−2) = 0, giving 6x + 5.",
		},
		{
			"id": "math-matrix-det",
			"title": "Linear Algebra: 2×2 Determinant",
			"prompt": "Compute the determinant of the matrix [[4, 2], [1, 3]].",
			"choices": [
				"10",
				"14",
				"8",
				"6",
			],
			"correct_index": 0,
			"hint": "For [[a, b], [c, d]], the determinant is (a · d) − (b · c).",
			"explanation": "det = (4 × 3) − (2 × 1) = 12 − 2 = 10.",
		},
		{
			"id": "math-discrete-subsets",
			"title": "Discrete Math: Power Set",
			"prompt": "How many subsets does a set S with 4 distinct elements have?",
			"choices": [
				"8",
				"12",
				"16",
				"24",
			],
			"correct_index": 2,
			"hint": "Each element is either included or excluded, giving 2ⁿ possible subsets.",
			"explanation": "A set of size n = 4 has |P(S)| = 2⁴ = 16 subsets (including the empty set and S itself).",
		},
		{
			"id": "math-trig-sin30",
			"title": "Trigonometry: Special Angles",
			"prompt": "What is the exact value of sin(30°) + cos(60°)?",
			"choices": [
				"0",
				"1/2",
				"1",
				"√3",
			],
			"correct_index": 2,
			"hint": "Recall that sin(30°) = 1/2 and cos(60°) = 1/2.",
			"explanation": "sin(30°) + cos(60°) = 1/2 + 1/2 = 1.",
		},
	],
	"ged": [
		{
			"id": "ged-ethics-framework",
			"title": "GED107 · Engineering Ethics",
			"prompt": "You spot a safety flaw in a prototype right before a deadline. Which response aligns with professional engineering ethics?",
			"choices": [
				"Hide the flaw to ship on time",
				"Report the hazard transparently and address it before deployment",
				"Blame a teammate in the final report",
				"Skip safety testing to save budget",
			],
			"correct_index": 1,
			"hint": "Engineering codes of ethics hold public safety, honesty, and accountability paramount.",
			"explanation": "Disclosing and fixing safety issues protects users and upholds engineering integrity.",
		},
		{
			"id": "ged-sts-impact",
			"title": "GED104 · Science, Tech & Society",
			"prompt": "In Science, Technology, and Society (STS), why are new technologies evaluated beyond pure technical speed?",
			"choices": [
				"Because social, environmental, and ethical impacts shape whether tech benefits communities",
				"Because technical accuracy never matters in engineering",
				"Because only older technologies can be studied",
				"Because society cannot influence engineering choices",
			],
			"correct_index": 0,
			"hint": "STS studies how innovation and human communities shape each other.",
			"explanation": "Responsible innovation weighs environmental, ethical, and community effects alongside technical performance.",
		},
		{
			"id": "ged-comm-audience",
			"title": "GED106 · Purposive Communication",
			"prompt": "When presenting a technical design to non-engineer stakeholders, what makes the message clearest?",
			"choices": [
				"Fill every slide with dense jargon and raw logs",
				"Lead with the core goal, plain-language tradeoffs, and clear visuals",
				"Read the full source code line by line",
				"Omit conclusions so listeners guess the recommendation",
			],
			"correct_index": 1,
			"hint": "Purposive communication tailors structure and vocabulary to the audience's needs.",
			"explanation": "Adapting language and visuals to the audience ensures stakeholders grasp decisions quickly.",
		},
		{
			"id": "ged-history-primary",
			"title": "GED103 · Philippine History",
			"prompt": "Which item is a primary source when studying the Intramuros heritage district?",
			"choices": [
				"A modern blog summarizing a textbook chapter",
				"An original 19th-century city map or eyewitness letter from Intramuros",
				"A recent movie loosely inspired by Spanish-era Manila",
				"An unsigned trivia post without citations",
			],
			"correct_index": 1,
			"hint": "Primary sources are firsthand artifacts or accounts created during the period being studied.",
			"explanation": "Original period maps and eyewitness letters provide direct contemporary evidence.",
		},
	],
	"chemistry": [
		{
			"id": "chem-molarity",
			"title": "Solution Molarity",
			"prompt": "You dissolve 0.50 mol of NaCl in enough water to make 0.25 L of solution. What is its molarity (M = mol / L)?",
			"choices": [
				"0.125 M",
				"0.50 M",
				"2.0 M",
				"4.0 M",
			],
			"correct_index": 2,
			"hint": "Divide moles of solute by volume of solution in liters: 0.50 / 0.25.",
			"explanation": "M = 0.50 mol / 0.25 L = 2.0 M.",
		},
		{
			"id": "chem-ph-scale",
			"title": "Acids, Bases & pH",
			"prompt": "A lab sample measures pH = 3.0 at 25 °C. How is this solution classified?",
			"choices": [
				"Strongly acidic",
				"Neutral",
				"Weakly basic",
				"Strongly basic",
			],
			"correct_index": 0,
			"hint": "At 25 °C, pH 7 is neutral; values below 7 are acidic and above 7 are basic.",
			"explanation": "Because pH 3.0 is well below 7, the solution has a high H⁺ concentration and is acidic.",
		},
		{
			"id": "chem-balance-water",
			"title": "Balancing Equations",
			"prompt": "Which balanced equation correctly represents hydrogen gas reacting with oxygen gas to form water?",
			"choices": [
				"H₂ + O₂ → H₂O",
				"2 H₂ + O₂ → 2 H₂O",
				"H₂ + 2 O₂ → 2 H₂O",
				"2 H₂ + 2 O₂ → H₂O",
			],
			"correct_index": 1,
			"hint": "Count H and O atoms on both sides so mass is conserved.",
			"explanation": "2 H₂ + O₂ → 2 H₂O balances 4 H atoms and 2 O atoms on both sides.",
		},
		{
			"id": "chem-bonding",
			"title": "Chemical Bonding",
			"prompt": "What type of bond holds two nonmetal atoms together by sharing electron pairs (as in H₂O or CO₂)?",
			"choices": [
				"Ionic bond",
				"Metallic bond",
				"Covalent bond",
				"Nuclear bond",
			],
			"correct_index": 2,
			"hint": "Ionic bonds transfer electrons; think of the bond that shares valence electrons.",
			"explanation": "Covalent bonds form when nonmetal atoms share pairs of valence electrons.",
		},
	],
	"physics": [
		{
			"id": "phys-newton-second",
			"title": "Newton's Second Law",
			"prompt": "A net horizontal force of 20 N pushes a 4 kg lab cart across a frictionless track. What is its acceleration?",
			"choices": [
				"0.2 m/s²",
				"5 m/s²",
				"16 m/s²",
				"80 m/s²",
			],
			"correct_index": 1,
			"hint": "Rearrange F = m · a to solve for acceleration: a = F / m.",
			"explanation": "a = 20 N / 4 kg = 5 m/s².",
		},
		{
			"id": "phys-kinematics",
			"title": "Constant Acceleration",
			"prompt": "Starting from rest (v₀ = 0), a glider accelerates at 3 m/s² for 4 s. What is its final speed?",
			"choices": [
				"0.75 m/s",
				"7 m/s",
				"12 m/s",
				"24 m/s",
			],
			"correct_index": 2,
			"hint": "Use v = v₀ + a · t.",
			"explanation": "v = 0 + (3 m/s²)(4 s) = 12 m/s.",
		},
		{
			"id": "phys-kinetic-energy",
			"title": "Kinetic Energy",
			"prompt": "A 2 kg mass moves at 3 m/s. What is its kinetic energy (KE = ½ m v²)?",
			"choices": [
				"3 J",
				"6 J",
				"9 J",
				"18 J",
			],
			"correct_index": 2,
			"hint": "Square the velocity first (3² = 9), then multiply by ½ × 2.",
			"explanation": "KE = 0.5 × 2 kg × (3 m/s)² = 9 J.",
		},
		{
			"id": "phys-wave-speed",
			"title": "Waves & Optics",
			"prompt": "A wave has frequency f = 50 Hz and wavelength λ = 2 m. What is its wave speed (v = f · λ)?",
			"choices": [
				"25 m/s",
				"52 m/s",
				"100 m/s",
				"200 m/s",
			],
			"correct_index": 2,
			"hint": "Multiply frequency by wavelength: v = f × λ.",
			"explanation": "v = 50 Hz × 2 m = 100 m/s.",
		},
	],
	"programming": [
		{
			"id": "prog-loop-sum",
			"title": "Loop Output Trace",
			"prompt": "total = 0\nfor i in [2, 4, 6]:\n    total = total + i\nprint(total)\nWhat value is printed?",
			"choices": [
				"6",
				"10",
				"12",
				"14",
			],
			"correct_index": 2,
			"hint": "Accumulate each value in the list one by one: 0 + 2 + 4 + 6.",
			"explanation": "Summing 2 + 4 + 6 produces 12.",
		},
		{
			"id": "prog-stack-lifo",
			"title": "Data Structures: Stack",
			"prompt": "You push A, then B, then C onto an empty stack, then call pop() once. Which item is returned?",
			"choices": [
				"A",
				"B",
				"C",
				"Empty error",
			],
			"correct_index": 2,
			"hint": "A stack follows LIFO — Last In, First Out.",
			"explanation": "C was pushed last, so pop() removes and returns C first.",
		},
		{
			"id": "prog-bigo-hash",
			"title": "Algorithm Complexity",
			"prompt": "What is the average-case time complexity of looking up a key in a hash table / dictionary?",
			"choices": [
				"O(1)",
				"O(log n)",
				"O(n)",
				"O(n²)",
			],
			"correct_index": 0,
			"hint": "A hash function maps a key directly to its bucket without scanning every item.",
			"explanation": "Hash table lookup runs in O(1) average time.",
		},
		{
			"id": "prog-oop-encap",
			"title": "Object-Oriented Programming",
			"prompt": "Bundling an object's internal state with methods that guard how it is modified is known as:",
			"choices": [
				"Encapsulation",
				"Recursion",
				"Overclocking",
				"Compilation",
			],
			"correct_index": 0,
			"hint": "Think of keeping private fields inside a class capsule behind a clean interface.",
			"explanation": "Encapsulation hides internal state and exposes controlled operations through methods.",
		},
	],
	"electronics": [
		{
			"id": "elec-ohms-law",
			"title": "Ohm's Law Check",
			"prompt": "A 12 V DC supply drives a single 4 Ω resistor (V = I × R). What current flows through the resistor?",
			"choices": [
				"0.33 A",
				"3 A",
				"8 A",
				"48 A",
			],
			"correct_index": 1,
			"hint": "Rearrange Ohm's Law to solve for current: I = V / R.",
			"explanation": "I = 12 V / 4 Ω = 3 A.",
		},
		{
			"id": "elec-series-resistors",
			"title": "Series Resistance",
			"prompt": "Three resistors of 100 Ω, 220 Ω, and 330 Ω are wired in series. What is the total equivalent resistance?",
			"choices": [
				"54 Ω",
				"330 Ω",
				"650 Ω",
				"750 Ω",
			],
			"correct_index": 2,
			"hint": "Resistors in series simply add: R_total = R₁ + R₂ + R₃.",
			"explanation": "100 Ω + 220 Ω + 330 Ω = 650 Ω.",
		},
		{
			"id": "elec-parallel-resistors",
			"title": "Parallel Resistance",
			"prompt": "Two identical 10 Ω resistors are connected in parallel. What is their equivalent resistance?",
			"choices": [
				"2 Ω",
				"5 Ω",
				"10 Ω",
				"20 Ω",
			],
			"correct_index": 1,
			"hint": "Two equal resistors R in parallel divide the resistance in half: R / 2.",
			"explanation": "1/R_eq = 1/10 + 1/10 = 2/10, so R_eq = 5 Ω.",
		},
		{
			"id": "elec-logic-nand",
			"title": "Digital Logic: NAND Gate",
			"prompt": "A 2-input NAND gate receives inputs A = 1 and B = 1. What is the output?",
			"choices": [
				"0",
				"1",
				"2",
				"Undefined",
			],
			"correct_index": 0,
			"hint": "NAND is NOT(A AND B): evaluate A AND B first, then invert.",
			"explanation": "1 AND 1 = 1, and inverting gives 0.",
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
			"message": "No whiteboard problem is available for this course.",
		}
	var choices: Array = problem["choices"]
	if choice_index < 0 or choice_index >= choices.size():
		return {
			"ok": false,
			"correct": false,
			"xp_reward": 0,
			"skill": skill_for_course(course),
			"daily_bonus_awarded": false,
			"message": "Select an answer choice first.",
		}
	var skill := skill_for_course(course)
	if choice_index != int(problem["correct_index"]):
		return {
			"ok": true,
			"correct": false,
			"xp_reward": 0,
			"skill": skill,
			"daily_bonus_awarded": false,
			"hint": String(problem["hint"]),
			"solved_count": solved_count(course),
			"total_count": total_count(course),
			"message": "Not quite. Hint: %s" % String(problem["hint"]),
		}
	_solved_ids[String(problem["id"])] = true
	var bonus_awarded := not is_daily_bonus_claimed(course, day)
	var xp_reward := DAILY_XP_REWARD if bonus_awarded else 0
	if bonus_awarded:
		_bonus_day_by_course[course] = day
	var explanation := String(problem["explanation"])
	var message := ""
	if bonus_awarded:
		message = "Correct! +%d %s XP (Daily %s board bonus). %s" % [
			xp_reward,
			skill.capitalize(),
			course_label(course),
			explanation,
		]
	else:
		message = "Correct! (Practice mode — today's %s bonus already claimed.) %s" % [
			course_label(course),
			explanation,
		]
	return {
		"ok": true,
		"correct": true,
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
		"status": status_line,
		"solved": claimed,
	}
