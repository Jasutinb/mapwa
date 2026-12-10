"""Author the first-day home and campus activity scenes; runtime needs no Python.

Run from the repository root. Regeneration replaces home_world.tscn and
campus_activities.tscn, so make reproducible geometry edits here.
"""
from pathlib import Path
import math

from build_campus import Scene, vec


SCENES = Path(__file__).resolve().parents[1] / "scenes"
EXTERNAL = '''[ext_resource type="Script" path="res://scripts/exploration_world.gd" id="world"]
[ext_resource type="Script" path="res://scripts/day_action.gd" id="action"]
[ext_resource type="PackedScene" path="res://scenes/interaction_marker.tscn" id="marker"]
[ext_resource type="PackedScene" path="res://scenes/mom.tscn" id="mom"]
'''
ADMISSION_EXTERNAL = '''
[ext_resource type="PackedScene" path="res://scenes/campus_student.tscn" id="staff_model"]
[ext_resource type="Script" path="res://scripts/day_staff.gd" id="staff"]
[ext_resource type="Script" path="res://scripts/campus_admission.gd" id="admission_script"]
'''


def material(scene, color):
    return scene.resource("StandardMaterial3D", f"albedo_color = Color({color}, 1)")


def action(scene, name, position, action_id, label):
    scene.node(name, properties=(
        f'position = {vec(position)}\nscript = ExtResource("action")\n'
        f'action_id = "{action_id}"\ndisplay_name = "{label}"'
    ), instance="marker")


def write(scene, name):
    content = "[gd_scene format=3]\n\n" + EXTERNAL + "\n"
    if name == "campus_admission.tscn":
        content += ADMISSION_EXTERNAL + "\n"
    elif name == "campus_activities.tscn":
        content += '[ext_resource type="PackedScene" path="res://scenes/campus_admission.tscn" id="admission"]\n'
        content += '[ext_resource type="PackedScene" path="res://scenes/classmate_alex.tscn" id="alex"]\n\n'
    content += "\n".join(scene.resources) + "\n" + "\n".join(scene.nodes)
    (SCENES / name).write_text(content, encoding="utf-8")


def build_home():
    scene = Scene()
    cream = material(scene, "0.89, 0.82, 0.67")
    wood = material(scene, "0.37, 0.21, 0.13")
    floor = material(scene, "0.67, 0.51, 0.35")
    red = material(scene, "0.60, 0.22, 0.27")
    blue = material(scene, "0.18, 0.37, 0.51")
    paper = material(scene, "0.97, 0.93, 0.79")
    grass = material(scene, "0.40, 0.50, 0.32")
    paving = material(scene, "0.71, 0.70, 0.64")
    scene.node("HomeWorld", parent=None, properties=(
        'script = ExtResource("world")\n'
        'observation = "Home  /  Mom, your notebook, and the bus stop outside."'
    ))
    environment = scene.resource("Environment", (
        "background_mode = 1\nbackground_color = Color(0.65, 0.79, 0.87, 1)\n"
        "ambient_light_source = 3\nambient_light_color = Color(1, 0.93, 0.82, 1)\n"
        "ambient_light_energy = 0.35\ntonemap_mode = 0"
    ))
    scene.node("Environment", "WorldEnvironment", properties=f"environment = {environment}")
    scene.node("Sun", "DirectionalLight3D", properties=(
        "rotation_degrees = Vector3(-55, -25, 0)\nlight_energy = 0.75\nshadow_enabled = true"
    ))
    scene.box("Garden", (0, -.21, 2), (28, .4, 34), grass)
    scene.box("Floor", (0, -.1, -2), (18, .2, 20), floor)
    scene.box("Path", (0, -.06, 11), (4, .12, 6), paving)
    scene.box("Street", (0, -.06, 16), (28, .12, 4), paving)
    scene.box("BackWall", (0, 1.5, -12), (18, 3, .3), cream)
    scene.box("LeftWall", (-9, 1.5, -2), (.3, 3, 20), cream)
    scene.box("RightWall", (9, 1.5, -2), (.3, 3, 20), cream)
    # Wide front doorway and bedroom opening keep both camera and player clear.
    scene.box("FrontLeft", (-5.5, 1.5, 8), (7, 3, .3), cream)
    scene.box("FrontRight", (5.5, 1.5, 8), (7, 3, .3), cream)
    scene.box("BedroomWall", (-5.5, 1.5, -4), (7, 3, .25), cream)
    scene.box("BedroomWallRight", (5.5, 1.5, -4), (7, 3, .25), cream)
    scene.box("Rug", (-3.8, .015, 1.6), (5, .03, 3), red, solid=False)
    scene.box("SofaSeat", (-6, .38, .4), (3.5, .76, 1.3), red)
    scene.box("SofaBack", (-6, .95, -.1), (3.5, 1.3, .35), red)
    scene.box("DeskTop", (4.5, .85, -1.6), (2.6, .18, 1.4), wood)
    scene.box("DeskLegLeft", (3.6, .4, -1.6), (.18, .8, 1), wood)
    scene.box("DeskLegRight", (5.4, .4, -1.6), (.18, .8, 1), wood)
    scene.box("NotebookCover", (4.5, .98, -1.6), (.65, .07, .9), blue, solid=False)
    scene.box("NotebookPages", (4.5, 1.025, -1.6), (.59, .035, .85), paper, solid=False)
    scene.box("BedFrame", (-5, .3, -8.5), (2.8, .6, 4), wood)
    scene.box("Blanket", (-5, .68, -8), (2.7, .18, 2.8), blue)
    scene.box("Pillow", (-5, .72, -9.8), (1.7, .3, .8), paper)
    scene.box("BedsideTable", (-7.1, .4, -9), (1, .8, 1), wood)
    scene.box("BusPole", (2.8, 1.2, 12), (.14, 2.4, .14), wood)
    scene.box("BusSign", (2.8, 2.25, 12), (1.6, .9, .12), blue)
    scene.label("BusLabel", "BUS / INTRAMUROS", (2.8, 2.25, 12.09))
    scene.label("BedroomLabel", "BEDROOM", (-5.5, 2.25, -3.84))
    scene.label("HomeLabel", "A LITTLE ROOM TO GROW", (4.5, 2.25, -3.84))
    scene.node("Mom", properties="position = Vector3(-3.8, 0, -0.8)", instance="mom")
    action(scene, "Notebook", (4.5, .05, -.5), "notebook", "Pick up notebook")
    action(scene, "StudentID", (-7.1, .05, -9), "student_id", "Pick up Student ID")
    scene.box("Card", (0, .78, 0), (.55, .025, .35), paper, parent="StudentID", solid=False)
    scene.box("RedBand", (0, .795, -.1), (.55, .01, .09), red, parent="StudentID", solid=False)
    action(scene, "Bed", (-3, .05, -8.5), "sleep", "Sleep until tomorrow")
    action(scene, "Bus", (.8, .05, 12), "bus", "Bus to Intramuros / ₱20")
    scene.node("Spawn", "Marker3D", properties="position = Vector3(0, 0.1, 4)")
    write(scene, "home_world.tscn")


def build_campus_activities():
    scene = Scene()
    wood = material(scene, "0.37, 0.21, 0.13")
    blue = material(scene, "0.18, 0.37, 0.51")
    paper = material(scene, "0.97, 0.93, 0.79")
    scene.node("DayActivities", parent=None)
    scene.node("Admission", instance="admission")
    # A separate authored layer survives regeneration of the campus blockout.
    scene.box("StudyDesk", (-6, .9, -11.8), (2.6, .18, 1.2), wood)
    scene.box("StudyDeskLeg", (-6, .45, -11.8), (.25, .9, .7), wood)
    scene.box("StudyNotes", (-6, 1.01, -11.8), (.8, .04, .6), paper, solid=False)
    action(scene, "Study", (-6, .1, -10.6), "study", "Study / 10 energy / +10 XP")
    # Classroom portal occupies the east side of the lounge, clear of the study
    # desk, center table, benches, and existing courtyard/roof paths.
    scene.box("ClassroomDoor", (9.5, 1.4, -9.5), (.1, 2.8, 2), blue, solid=False)
    scene.label("ClassroomSign", "CLASSROOM 101", (9.4, 2.7, -9.5), yaw=-math.pi/2)
    action(scene, "Classroom", (7.7, .1, -9.5), "enter_classroom", "Enter Classroom 101")
    scene.node("ClassroomReturn", "Marker3D", properties="position = Vector3(7, 0.1, -9.5)")

    # Campus facility portals sit along building arcades and the Research facade,
    # staying clear of courtyard walking routes, columns, trees, and benches.
    red = material(scene, "0.60, 0.22, 0.27")
    green = material(scene, "0.14, 0.35, 0.24")
    # South Building arcade (west side of courtyard): Cafeteria & Library
    scene.box("CafeteriaDoor", (-19.92, 1.4, -1.8), (.1, 2.8, 2), red, solid=False)
    scene.label("CafeteriaSign", "CAFETERIA", (-19.8, 2.75, -1.8), yaw=math.pi/2)
    action(scene, "Cafeteria", (-18.6, .1, -1.8), "enter_cafeteria", "Enter Cafeteria")
    scene.node("CafeteriaReturn", "Marker3D", properties="position = Vector3(-18, 0.1, -1.8)")

    scene.box("LibraryDoor", (-19.92, 1.4, -12.75), (.1, 2.8, 2), wood, solid=False)
    scene.label("LibrarySign", "LIBRARY", (-19.8, 2.75, -12.75), yaw=math.pi/2)
    action(scene, "Library", (-18.6, .1, -12.75), "enter_library", "Enter Library")
    scene.node("LibraryReturn", "Marker3D", properties="position = Vector3(-18, 0.1, -12.75)")

    # North Building arcade (east side of courtyard): Programming Lab
    scene.box("ProgrammingLabDoor", (19.92, 1.4, -1.8), (.1, 2.8, 2), blue, solid=False)
    scene.label("ProgrammingLabSign", "PROGRAMMING LAB", (19.8, 2.75, -1.8), yaw=-math.pi/2)
    action(scene, "ProgrammingLab", (18.6, .1, -1.8), "enter_programming_lab", "Enter Programming Lab")
    scene.node("ProgrammingLabReturn", "Marker3D", properties="position = Vector3(18, 0.1, -1.8)")

    # Research Building north facade (facing forecourt): Electronics Lab
    scene.box("ElectronicsLabDoor", (6.5, 1.4, 13.92), (2, 2.8, .1), green, solid=False)
    scene.label("ElectronicsLabSign", "ELECTRONICS LAB", (6.5, 2.75, 13.8), yaw=math.pi)
    action(scene, "ElectronicsLab", (6.5, .1, 12.7), "enter_electronics_lab", "Enter Electronics Lab")
    scene.node("ElectronicsLabReturn", "Marker3D", properties="position = Vector3(6.5, 0.1, 12.2)")

    # Classmate Alex stands on the east forecourt, clear of trees, bench, and main path.
    scene.node("ClassmateAlex", instance="alex", properties="position = Vector3(6.5, 0, 5.5)")

    scene.box("BusPole", (-24.5, 1.2, 33), (.12, 2.4, .12), wood)
    scene.box("BusSign", (-24.5, 2.25, 33), (1.6, .9, .12), blue)
    scene.label("BusLabel", "INTRAMUROS / BUS STOP", (-24.5, 2.25, 33.09))
    action(scene, "Intramuros", (-23.5, .1, 33), "walk_intramuros", "Walk to Intramuros / Free")
    action(scene, "WalkHome", (-23.5, .1, 37), "walk_home", "Walk home / Free")
    write(scene, "campus_activities.tscn")


def build_campus_admission():
    scene = Scene()
    cream = material(scene, "0.89, 0.82, 0.67")
    metal = material(scene, "0.18, 0.25, 0.27")
    red = material(scene, "0.40, 0.10, 0.085")
    wood = material(scene, "0.37, 0.21, 0.13")
    paper = material(scene, "0.97, 0.93, 0.79")
    scene.node("CampusAdmission", parent=None, properties='script = ExtResource("admission_script")')

    def fence(name, start, end):
        dx, dz = end[0]-start[0], end[1]-start[1]
        length = math.hypot(dx, dz)
        scene.node(name, properties=f'position = {vec(((start[0]+end[0])/2, 0, (start[1]+end[1])/2))}\nrotation = Vector3(0, {-math.atan2(dz, dx)}, 0)')
        # Rail gaps are decorative; a continuous collider prevents jumping between bars.
        scene.node("Boundary", "StaticBody3D", name)
        shape = scene.resource("BoxShape3D", f'size = {vec((length, 3.4, .16))}')
        scene.node("Collision", "CollisionShape3D", name+"/Boundary", f'position = Vector3(0, 1.7, 0)\nshape = {shape}')
        for index in range(int(length/1.4)+1):
            x = -length/2 + index*length/max(1, int(length/1.4))
            scene.box(f"Bar{index}", (x, 1.7, 0), (.1, 3.4, .12), metal, name, False)
        for y in [1, 3.3]:
            scene.box(f"Rail{int(y)}", (0, y, 0), (length, .12, .12), metal, name, False)

    fence("SolanaFence", (-29, -44.5), (29, -44.5))
    fence("SouthFence", (-29, -44.5), (-29, 25.01))
    fence("NorthFence", (29, -44.5), (29, 42.99))
    fence("MurallaWestFence", (-29, 25.01), (-20, 27.8))
    fence("MurallaEastFence", (-14, 29.66), (29, 42.99))
    scene.node("GateHinge", properties='position = Vector3(-20, 0, 27.8)\nrotation = Vector3(0, -0.300606, 0)')
    gate_width = math.hypot(6, 1.86)
    # Gate leaf collider is disabled when admitted. The fence remains solid.
    scene.node("Leaf", "StaticBody3D", "GateHinge", f'position = {vec((gate_width/2, 1.7, 0))}')
    shape = scene.resource("BoxShape3D", f'size = {vec((gate_width, 3.4, .18))}')
    scene.node("Collision", "CollisionShape3D", "GateHinge/Leaf", f'shape = {shape}')
    for i in range(14):
        scene.box(f"GateBar{i}", (i*gate_width/13, 1.7, 0), (.1, 3.4, .18), metal, "GateHinge", False)
    for y in [1, 3.3]:
        scene.box(f"GateRail{int(y)}", (gate_width/2, y, 0), (gate_width, .14, .18), metal, "GateHinge", False)
    scene.label("GateStatus", "STUDENT ID / TODAY'S PASS", (-17, 3.85, 29.1))
    scene.node("Guard", instance="staff_model", properties='position = Vector3(-20, 0, 31)\nscript = ExtResource("staff")\naction_id = "guard"\ndisplay_name = "Gate guard"')

    # Street-side reception room: a game adaptation accessible before admission.
    scene.box("OfficeFloor", (-7, -.08, 37.5), (10, .16, 6), cream)
    scene.box("OfficeBack", (-7, 2.25, 34.5), (10, 4.5, .2), cream)
    scene.box("OfficeLeft", (-12, 2.25, 37.5), (.2, 4.5, 6), cream)
    scene.box("OfficeRight", (-2, 2.25, 37.5), (.2, 4.5, 6), cream)
    scene.box("OfficeFrontLeft", (-10.5, 2.25, 40.5), (3, 4.5, .2), cream)
    scene.box("OfficeFrontRight", (-3.5, 2.25, 40.5), (3, 4.5, .2), cream)
    scene.box("OfficeRoof", (-7, 4.65, 37.5), (10.4, .3, 6.4), red)
    scene.label("OfficeSign", "ADMIN OFFICE", (-7, 4.1, 40.65))
    scene.box("ReceptionDesk", (-7, .65, 35.6), (3, 1.3, .7), wood)
    scene.box("PassPaper", (-7.8, 1.32, 35.6), (.5, .03, .35), paper, solid=False)
    scene.node("Attendant", instance="staff_model", properties='position = Vector3(-7, 0, 36.5)\nscript = ExtResource("staff")\naction_id = "admin"\ndisplay_name = "Admin attendant"')
    write(scene, "campus_admission.tscn")


if __name__ == "__main__":
    build_home()
    build_campus_admission()
    build_campus_activities()
