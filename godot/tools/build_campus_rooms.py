"""Author the campus interior rooms as editable scene nodes; no runtime Python needed."""
from pathlib import Path

from build_campus import Scene
from build_day_spaces import action, material, room_trim


SCENES = Path(__file__).resolve().parents[1] / "scenes"
EXTERNAL = '''[ext_resource type="Script" path="res://scripts/exploration_world.gd" id="world"]
[ext_resource type="Script" path="res://scripts/day_action.gd" id="action"]
[ext_resource type="PackedScene" path="res://scenes/interaction_marker.tscn" id="marker"]
[ext_resource type="PackedScene" path="res://scenes/campus_student.tscn" id="staff_model"]
[ext_resource type="Script" path="res://scripts/day_staff.gd" id="staff"]
'''


def create_room_shell(root_name, observation, wall_color, floor_color, exit_label):
    scene = Scene()
    wall = material(scene, wall_color)
    floor = material(scene, floor_color)
    window_blue = material(scene, "0.18, 0.37, 0.51")
    trim = material(scene, "0.64, 0.50, 0.33")
    light = material(scene, "0.96, 0.87, 0.68")
    scene.node(root_name, parent=None, properties=(
        'script = ExtResource("world")\n'
        f'observation = "{observation}"\n'
        'preferred_camera_distance = 2.35'
    ))
    environment = scene.resource("Environment", (
        "background_mode = 1\nbackground_color = Color(0.65, 0.79, 0.87, 1)\n"
        "ambient_light_source = 3\nambient_light_color = Color(1, 0.93, 0.82, 1)\n"
        "ambient_light_energy = 0.65\ntonemap_mode = 0"
    ))
    scene.node("Environment", "WorldEnvironment", properties=f"environment = {environment}")
    scene.node("CeilingLight", "OmniLight3D", properties=(
        "position = Vector3(0, 5.5, 0)\nlight_energy = 1.3\nomni_range = 22.0"
    ))
    scene.box("Floor", (0, -.12, 0), (18, .24, 20), floor)
    scene.box("BackWall", (0, 3, -10), (18, 6, .24), wall)
    scene.box("FrontWall", (0, 3, 10), (18, 6, .24), wall)
    scene.box("LeftWall", (-9, 3, 0), (.24, 6, 20), wall)
    scene.box("RightWall", (9, 3, 0), (.24, 6, 20), wall)
    # A 6m ceiling keeps the third-person camera spring arm clear over furniture.
    scene.box("Ceiling", (0, 6.15, 0), (18, .3, 20), wall)
    for side in [-1, 1]:
        for index, z in enumerate([-5, 0, 5]):
            scene.box(f"Window{side}_{index}", (side*8.85, 3, z), (.08, 2.2, 2.8), window_blue, solid=False)
    scene.box("Door", (0, 1.5, 9.82), (2.4, 3, .08), window_blue, solid=False)
    scene.label("ExitSign", exit_label, (0, 3.5, 9.7), yaw=3.14159265)
    room_trim(scene, wall, trim, light)
    action(scene, "LeaveRoom", (0, .1, 7), "leave_room", "Return to campus")
    scene.node("Spawn", "Marker3D", properties="position = Vector3(0, 0.1, 6)")
    return scene


def add_wall_board(scene, heading, notes, board_mat):
    scene.box("WallBoard", (0, 2.6, -9.8), (7.4, 2.8, .08), board_mat, solid=False)
    for name, text, y in [
        ("BoardHeading", heading, 3.1),
        ("BoardNotes", notes, 2.3),
    ]:
        scene.node(name, "Label3D", properties=(
            f'position = Vector3(0, {y}, -9.65)\ntext = "{text}"\n'
            'font_size = 32\npixel_size = 0.009\noutline_size = 0\n'
            'modulate = Color(0.97, 0.93, 0.79, 1)'
        ))


def add_staff_station(scene, npc_name, display_name, desk_mat, glasses_mat):
    scene.box("InstructorDesk", (0, .85, -7.6), (3.5, .2, 1), desk_mat)
    scene.box("InstructorDeskLeg", (0, .4, -7.6), (.3, .8, .7), desk_mat)
    scene.node(npc_name, instance="staff_model", properties=(
        'position = Vector3(0, 0, -5.4)\nscript = ExtResource("staff")\n'
        f'action_id = "room_class"\ndisplay_name = "{display_name}"\nteaches = true'
    ))
    scene.box("Glasses", (0, 1.56, .235), (.47, .08, .04), glasses_mat, f"{npc_name}/Model", False)
    paper = material(scene, "0.97, 0.93, 0.79")
    scene.box("InstructorNotebook", (-.65, .98, -7.6), (.55, .035, .4), paper, solid=False)
    scene.box("InstructorCup", (.95, 1.08, -7.55), (.18, .2, .18), glasses_mat, solid=False)


def write_scene(scene, filename):
    content = "[gd_scene format=3]\n\n" + EXTERNAL + "\n"
    content += "\n".join(scene.resources) + "\n" + "\n".join(scene.nodes)
    (SCENES / filename).write_text(content, encoding="utf-8")


def build_programming_lab():
    scene = create_room_shell(
        "ProgrammingLabWorld",
        "Programming Lab  /  Code at a workstation, attend lab class, or take a practical exam.",
        "0.84, 0.87, 0.90",
        "0.58, 0.62, 0.66",
        "RETURN TO CAMPUS",
    )
    bench_top = material(scene, "0.34, 0.37, 0.42")
    metal = material(scene, "0.22, 0.25, 0.29")
    chassis = material(scene, "0.14, 0.16, 0.20")
    screen = material(scene, "0.24, 0.56, 0.78")
    chair_mat = material(scene, "0.18, 0.37, 0.51")
    board = material(scene, "0.12, 0.20, 0.32")
    add_wall_board(scene, "PROGRAMMING LAB", "Code · Test · Debug", board)
    # Benches sit at x = +/-4.8 (spanning |x| in [3.2, 6.4]), keeping central aisle clear.
    for side in [-1, 1]:
        for index, z in enumerate([-1.2, 2.0, 5.0]):
            x = side * 4.8
            prefix = f"Bench{side}_{index}"
            scene.box(prefix, (x, .82, z), (3.2, .16, 1.2), bench_top)
            for leg in [-1, 1]:
                scene.box(f"{prefix}Leg{leg}", (x + leg * 1.3, .37, z), (.15, .74, .8), metal)
            for seat in [-1, 1]:
                sx = x + seat * 0.78
                scene.box(f"{prefix}Chair{seat}", (sx, .42, z + .95), (.65, .84, .65), chair_mat)
                scene.box(f"{prefix}Stand{seat}", (sx, .98, z - .25), (.14, .18, .14), metal, solid=False)
                scene.box(f"{prefix}Monitor{seat}", (sx, 1.24, z - .25), (.78, .48, .08), chassis, solid=False)
                scene.box(f"{prefix}Screen{seat}", (sx, 1.24, z - .20), (.70, .40, .02), screen, solid=False)
                scene.box(f"{prefix}Keyboard{seat}", (sx, .92, z + .18), (.58, .03, .22), chassis, solid=False)
    add_staff_station(scene, "LabInstructor", "Lab Instructor / scheduled class", bench_top, board)
    action(scene, "Workstation", (-2.2, .1, -1.0), "lab_programming", "Workstation / practice coding (10 energy)")
    action(scene, "ExamTerminal", (2.2, .1, -1.0), "room_exam", "Exam terminal / Programming Practical")
    write_scene(scene, "programming_lab_world.tscn")


def build_electronics_lab():
    scene = create_room_shell(
        "ElectronicsLabWorld",
        "Electronics Lab  /  Build circuits at the workbench, join lab class, or return to campus.",
        "0.86, 0.87, 0.80",
        "0.62, 0.60, 0.54",
        "RETURN TO CAMPUS",
    )
    bench_top = material(scene, "0.47, 0.35, 0.22")
    metal = material(scene, "0.24, 0.27, 0.28")
    scope_body = material(scene, "0.20, 0.24, 0.26")
    scope_crt = material(scene, "0.24, 0.74, 0.44")
    breadboard = material(scene, "0.94, 0.92, 0.84")
    wire_red = material(scene, "0.68, 0.22, 0.20")
    meter = material(scene, "0.78, 0.62, 0.18")
    board = material(scene, "0.14, 0.31, 0.24")
    add_wall_board(scene, "ELECTRONICS LAB", "Measure · Wire · Verify", board)
    # Workbenches sit at x = +/-4.8 (spanning |x| in [3.2, 6.4]), keeping central aisle clear.
    for side in [-1, 1]:
        for index, z in enumerate([-1.2, 2.0, 5.0]):
            x = side * 4.8
            prefix = f"Bench{side}_{index}"
            scene.box(prefix, (x, .82, z), (3.2, .16, 1.3), bench_top)
            for leg in [-1, 1]:
                scene.box(f"{prefix}Leg{leg}", (x + leg * 1.3, .37, z), (.15, .74, .85), metal)
                scene.box(f"{prefix}Stool{leg}", (x + leg * 0.75, .32, z + 1.0), (.55, .64, .55), metal)
            scene.box(f"{prefix}Scope", (x - .8, 1.12, z - .2), (.65, .44, .36), scope_body, solid=False)
            scene.box(f"{prefix}ScopeCrt", (x - .8, 1.14, z - .01), (.38, .26, .03), scope_crt, solid=False)
            scene.box(f"{prefix}Breadboard", (x + .35, .925, z + .1), (.78, .05, .42), breadboard, solid=False)
            scene.box(f"{prefix}Wires", (x + .35, .96, z + .1), (.55, .03, .08), wire_red, solid=False)
            scene.box(f"{prefix}Meter", (x + 1.15, 1.02, z - .22), (.42, .24, .30), meter, solid=False)
    add_staff_station(scene, "LabInstructor", "Lab Instructor / scheduled class", bench_top, board)
    scene.box("InstructorScope", (0.9, 1.17, -7.65), (.60, .42, .34), scope_body, solid=False)
    scene.box("InstructorScopeCrt", (0.9, 1.19, -7.47), (.34, .24, .03), scope_crt, solid=False)
    action(scene, "Workbench", (-2.2, .1, -1.0), "lab_electronics", "Workbench / practice electronics (10 energy)")
    write_scene(scene, "electronics_lab_world.tscn")


def build_library():
    scene = create_room_shell(
        "LibraryWorld",
        "Campus Library  /  Quiet study tables, assignment drop-off, and shelves of references.",
        "0.91, 0.86, 0.76",
        "0.66, 0.56, 0.43",
        "RETURN TO CAMPUS",
    )
    wood = material(scene, "0.42, 0.27, 0.16")
    shelf_wood = material(scene, "0.33, 0.20, 0.12")
    chair_mat = material(scene, "0.22, 0.35, 0.28")
    paper = material(scene, "0.97, 0.93, 0.79")
    book_red = material(scene, "0.58, 0.20, 0.22")
    book_blue = material(scene, "0.18, 0.34, 0.50")
    book_gold = material(scene, "0.72, 0.56, 0.22")
    calc_body = material(scene, "0.16, 0.20, 0.26")
    calc_lcd = material(scene, "0.62, 0.76, 0.64")
    board = material(scene, "0.34, 0.16, 0.18")
    add_wall_board(scene, "CAMPUS LIBRARY", "Quiet Study · Assignments", board)
    # Side-wall bookshelves sit between windows without blocking the central or perimeter aisles.
    book_mats = [book_red, book_blue, book_gold, chair_mat]
    for side in [-1, 1]:
        for index, z in enumerate([-7.6, -2.5, 2.5, 7.6]):
            prefix = f"Bookshelf{side}_{index}"
            scene.box(prefix, (side * 8.4, 1.4, z), (.7, 2.8, 1.8), shelf_wood)
            for row, y in enumerate([.55, 1.25, 1.95, 2.45]):
                mat = book_mats[(index + row) % len(book_mats)]
                scene.box(f"{prefix}Books{row}", (side * 8.03, y, z), (.08, .36, 1.55), mat, solid=False)
    # Reading tables sit at x = +/-5.0 (spanning |x| in [3.6, 6.4]); central aisle is 7.2m wide.
    for side in [-1, 1]:
        for index, z in enumerate([-1.0, 2.2, 5.2]):
            x = side * 5.0
            prefix = f"Table{side}_{index}"
            scene.box(prefix, (x, .82, z), (2.8, .16, 1.4), wood)
            for leg in [-1, 1]:
                scene.box(f"{prefix}Leg{leg}", (x + leg * 1.1, .37, z), (.16, .74, .9), wood)
            scene.box(f"{prefix}Chair", (x, .42, z + 1.05), (.75, .84, .65), chair_mat)
            if not (side == -1 and index == 1):
                scene.box(f"{prefix}Book", (x - side * 0.5, .93, z - .15), (.48, .06, .34), book_blue, solid=False)
                scene.box(f"{prefix}Notes", (x + side * 0.45, .915, z + .15), (.46, .03, .36), paper, solid=False)
    # Assignment drop tray rests on the east reading table beside AssignmentDrop.
    scene.box("DropTray", (4.3, .95, -1.0), (.75, .10, .55), shelf_wood, solid=False)
    scene.box("DropPapers", (4.3, 1.01, -1.0), (.58, .04, .42), paper, solid=False)
    add_staff_station(scene, "Librarian", "Study Tutor / scheduled session", wood, board)
    action(scene, "StudyTable", (-2.2, .1, -1.0), "library_study", "Study table / quiet study (10 energy)")
    action(scene, "AssignmentDrop", (2.2, .1, -1.0), "submit_assignment", "Submission desk / submit assignment")
    action(scene, "AlexCalculator", (-5.0, .1, 2.2), "pickup_alex_calculator", "Pick up Alex's calculator")
    # Calculator visual rests on the (-5.0, 2.2) reading table top (world y = 0.90) and toggles with AlexCalculator.
    scene.box("CalculatorBody", (0, .83, 0), (.26, .06, .38), calc_body, parent="AlexCalculator", solid=False)
    scene.box("CalculatorScreen", (0, .865, -.10), (.20, .015, .10), calc_lcd, parent="AlexCalculator", solid=False)
    scene.box("CalculatorKeys", (0, .865, .06), (.20, .015, .16), paper, parent="AlexCalculator", solid=False)
    write_scene(scene, "library_world.tscn")


def build():
    build_programming_lab()
    build_electronics_lab()
    build_library()


if __name__ == "__main__":
    build()
