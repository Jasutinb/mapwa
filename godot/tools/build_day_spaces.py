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


def portal(scene, name, center, width, height, axis, trim, awning=None, normal=1):
    x, y, z = center
    if axis == "x":
        post_size = (.18, height, .18)
        scene.box(name + "Left", (x - width / 2, y / 2, z), post_size, trim, solid=False)
        scene.box(name + "Right", (x + width / 2, y / 2, z), post_size, trim, solid=False)
        scene.box(name + "Lintel", (x, height, z), (width + .36, .18, .18), trim, solid=False)
        if awning is not None:
            scene.box(name + "Awning", (x, height + .3, z + normal * .55), (width + .7, .16, 1.2), awning, solid=False)
    else:
        post_size = (.18, height, .18)
        scene.box(name + "Left", (x, y / 2, z - width / 2), post_size, trim, solid=False)
        scene.box(name + "Right", (x, y / 2, z + width / 2), post_size, trim, solid=False)
        scene.box(name + "Lintel", (x, height, z), (.18, .18, width + .36), trim, solid=False)
        if awning is not None:
            scene.box(name + "Awning", (x + normal * .55, height + .3, z), (1.2, .16, width + .7), awning, solid=False)


def room_trim(scene, wall_mat, trim_mat, light_mat, width=18, depth=20,
              center_z=0, front_door_width=2.4, add_windows=True, wall_height=6):
    left, right = -width / 2, width / 2
    back, front = center_z - depth / 2, center_z + depth / 2
    scene.box("BaseboardBack", (0, .11, back + .17), (width - .5, .22, .12), trim_mat, solid=False)
    scene.box("BaseboardLeft", (left + .17, .11, center_z), (.12, .22, depth - .5), trim_mat, solid=False)
    scene.box("BaseboardRight", (right - .17, .11, center_z), (.12, .22, depth - .5), trim_mat, solid=False)
    segment = (width - front_door_width - .5) / 2
    scene.box("BaseboardFrontLeft", (left + segment / 2, .11, front - .17), (segment, .22, .12), trim_mat, solid=False)
    scene.box("BaseboardFrontRight", (right - segment / 2, .11, front - .17), (segment, .22, .12), trim_mat, solid=False)
    door_height = min(3.05, wall_height - .2)
    portal(scene, "InteriorDoorTrim", (0, 0, front - .18), front_door_width, door_height, "x", trim_mat)
    if add_windows:
        window_height = wall_height * .42
        window_center = wall_height * .5
        for side in (-1, 1):
            for index, z in enumerate([center_z - 5, center_z, center_z + 5]):
                scene.box(f"WindowFrame{side}_{index}A", (side * (right - .25), window_center, z - 1.48), (.12, window_height + .12, .12), trim_mat, solid=False)
                scene.box(f"WindowFrame{side}_{index}B", (side * (right - .25), window_center, z + 1.48), (.12, window_height + .12, .12), trim_mat, solid=False)
                scene.box(f"WindowSill{side}_{index}", (side * (right - .25), window_center - window_height / 2, z), (.2, .12, 3.05), trim_mat, solid=False)
                scene.box(f"WindowHead{side}_{index}", (side * (right - .25), window_center + window_height / 2, z), (.16, .12, 3.05), trim_mat, solid=False)
    for index, x in enumerate([-5, 0, 5]):
        scene.box(f"CeilingFixture{index}", (x, wall_height - .22, center_z), (1.4, .08, .3), light_mat, solid=False)


def action(scene, name, position, action_id, label):
    scene.node(name, properties=(
        f'position = {vec(position)}\nscript = ExtResource("action")\n'
        f'action_id = "{action_id}"\ndisplay_name = "{label}"'
    ), instance="marker")


def write(scene, name):
    external = EXTERNAL
    if name == "home_world.tscn":
        external = external.replace("res://scripts/exploration_world.gd", "res://scripts/home_world.gd")
        external += '[ext_resource type="PackedScene" path="res://scenes/props/bench.tscn" id="bench"]\n'
        external += '[ext_resource type="PackedScene" path="res://scenes/props/tree.tscn" id="tree"]\n'
    content = "[gd_scene format=3]\n\n" + external + "\n"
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
    trim = material(scene, "0.64, 0.50, 0.33")
    lamp = material(scene, "0.95, 0.82, 0.54")
    window = material(scene, "0.55, 0.74, 0.82")
    fence = material(scene, "0.38, 0.34, 0.28")
    metal = material(scene, "0.24, 0.28, 0.29")
    hedge = material(scene, "0.25, 0.38, 0.25")
    crosswalk = material(scene, "0.94, 0.91, 0.82")
    porch_roof = material(scene, "0.47, 0.22, 0.17")
    house = material(scene, "0.82, 0.68, 0.48")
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
    scene.box("Garden", (0, -.21, 6), (38, .4, 50), grass)
    scene.box("Floor", (0, -.1, -2), (18, .2, 20), floor)
    scene.box("Path", (0, -.06, 11), (4, .12, 6), paving)
    scene.box("Street", (0, -.06, 17), (34, .12, 6), paving)
    scene.box("Sidewalk", (0, -.015, 14), (34, .03, 1.2), paving, solid=False)
    scene.box("StreetCurbNear", (0, .04, 14.6), (34, .08, .18), trim, solid=False)
    scene.box("StreetCurbFar", (0, .04, 20), (34, .08, .18), trim, solid=False)
    for index, z in enumerate([15.3, 16.0, 16.7, 17.4, 18.1]):
        scene.box(f"CrosswalkStripe{index}", (0, .012, z), (4.2, .025, .32), crosswalk, solid=False)
    scene.box("BackWall", (0, 1.5, -12), (18, 3, .3), cream)
    scene.box("LeftWall", (-9, 1.5, -2), (.3, 3, 20), cream)
    scene.box("RightWall", (9, 1.5, -2), (.3, 3, 20), cream)
    # Wide front doorway and bedroom opening keep both camera and player clear.
    scene.box("FrontLeft", (-5.5, 1.5, 8), (7, 3, .3), cream)
    scene.box("FrontRight", (5.5, 1.5, 8), (7, 3, .3), cream)
    scene.box("BedroomWall", (-5.5, 1.5, -4), (7, 3, .25), cream)
    scene.box("BedroomWallRight", (5.5, 1.5, -4), (7, 3, .25), cream)
    for side in (-1, 1):
        for index, z in enumerate([-7, -2, 3]):
            scene.box(f"HomeWindow{side}_{index}", (side * 8.84, 1.5, z), (.06, 1.35, 2.8), window, solid=False)
    room_trim(scene, cream, trim, lamp, center_z=-2, front_door_width=4, wall_height=3)
    portal(scene, "BedroomDoorTrim", (0, 0, -4), 4, 2.8, "x", trim)
    scene.box("PorchRoof", (0, 3.2, 9.2), (14, .3, 3.2), porch_roof, solid=False)
    for side in (-1, 1):
        scene.box(f"PorchColumn{side}", (side * 6.5, 1.6, 10.1), (.3, 3.2, .3), cream)
        scene.box(f"PorchCapital{side}", (side * 6.5, 3.15, 10.1), (.5, .2, .5), trim, solid=False)
        scene.box(f"YardSideFence{side}", (side * 10, .72, 11), (.16, 1.44, 6), fence)
        scene.box(f"YardHedge{side}", (side * 10.75, .68, 11), (.8, 1.25, 5.8), hedge, solid=False)
        for index, z in enumerate([8, 11, 14]):
            scene.box(f"YardFencePost{side}_{index}", (side * 10, .8, z), (.24, 1.6, .24), trim)
    scene.box("YardFenceFrontLeft", (-6.5, .72, 14), (7, 1.44, .16), fence)
    scene.box("YardFenceFrontRight", (6.5, .72, 14), (7, 1.44, .16), fence)
    for side in (-1, 1):
        scene.box(f"YardGatePost{side}", (side * 3.25, .8, 14), (.28, 1.6, .28), trim)
    scene.box("MailboxPost", (-4.6, .75, 10.7), (.14, 1.5, .14), metal)
    scene.box("MailboxBody", (-4.6, 1.55, 10.7), (.62, .5, .42), blue)
    scene.box("MailboxFlag", (-4.28, 1.6, 10.7), (.32, .06, .06), red, solid=False)
    scene.box("BusShelterRoof", (6.4, 2.8, 12.35), (4.2, .2, 2.8), porch_roof, solid=False)
    for side in (-1, 1):
        scene.box(f"BusShelterPost{side}", (6.4 + side * 1.85, 1.4, 12.35), (.16, 2.8, .16), metal)
    scene.box("BusShelterBack", (6.4, 1.25, 13.65), (3.9, 2.5, .1), window, solid=False)
    scene.node("ShelterBench", instance="bench", properties="position = Vector3(6.4, 0, 13.0)")
    scene.label("ShelterSign", "BUS STOP", (6.4, 2.3, 12.28))
    for side in (-1, 1):
        for index, z in enumerate([16.2, 23.0]):
            x = side * (8.5 if index == 0 else 13.5)
            scene.box(f"StreetLampPole{side}_{index}", (x, 2.5, z), (.16, 5, .16), metal)
            scene.box(f"StreetLampArm{side}_{index}", (x - side * .42, 4.85, z), (.84, .12, .12), metal, solid=False)
            scene.box(f"StreetLampHead{side}_{index}", (x - side * .78, 4.68, z), (.46, .28, .42), lamp, solid=False)
    for index, x in enumerate([-13, 13]):
        scene.node(f"NeighborhoodTree{index}", instance="tree", properties=f"position = {vec((x, 0, 10.5))}")
        scene.box(f"NeighborhoodPlanter{index}", (x, .16, 10.5), (2.8, .32, 2.8), trim)
    for index, x in enumerate([-9, 0, 9]):
        scene.box(f"DistantHouse{index}", (x, 2.2, 26.5), (5.4, 4.4, 4.2), house, solid=False)
        scene.box(f"DistantHouseRoof{index}", (x, 4.65, 26.5), (6.1, .6, 4.8), porch_roof, solid=False)
    scene.box("OuterBoundLeft", (-19, 1.5, 6), (.5, 3, 50), fence)
    scene.box("OuterBoundRight", (19, 1.5, 6), (.5, 3, 50), fence)
    scene.box("OuterBoundBack", (0, 1.5, -19), (38, 3, .5), fence)
    scene.box("OuterBoundStreet", (0, 1.5, 32), (38, 3, .5), fence)
    scene.box("Rug", (-3.8, .015, 1.6), (5, .03, 3), red, solid=False)
    scene.box("SofaSeat", (-6, .38, .4), (3.5, .76, 1.3), red)
    scene.box("SofaBack", (-6, .95, -.1), (3.5, 1.3, .35), red)
    scene.box("SofaArmLeft", (-7.68, .84, .4), (.3, .95, 1.3), red, solid=False)
    scene.box("SofaArmRight", (-4.32, .84, .4), (.3, .95, 1.3), red, solid=False)
    scene.box("SofaCushionLeft", (-6.78, .82, .18), (1.25, .16, .75), paper, solid=False)
    scene.box("SofaCushionRight", (-5.25, .82, .18), (1.25, .16, .75), paper, solid=False)
    scene.box("DeskTop", (4.5, .85, -1.6), (2.6, .18, 1.4), wood)
    scene.box("DeskLegLeft", (3.6, .4, -1.6), (.18, .8, 1), wood)
    scene.box("DeskLegRight", (5.4, .4, -1.6), (.18, .8, 1), wood)
    scene.box("NotebookCover", (4.5, .98, -1.6), (.65, .07, .9), blue, solid=False)
    scene.box("NotebookPages", (4.5, 1.025, -1.6), (.59, .035, .85), paper, solid=False)
    scene.box("DeskCup", (5.25, 1.04, -1.9), (.18, .2, .18), trim, solid=False)
    scene.box("DeskPencil", (4.95, 1.04, -1.35), (.08, .05, .5), red, solid=False)
    scene.box("BedFrame", (-5, .3, -8.5), (2.8, .6, 4), wood)
    scene.box("Blanket", (-5, .68, -8), (2.7, .18, 2.8), blue)
    scene.box("Pillow", (-5, .72, -9.8), (1.7, .3, .8), paper)
    scene.box("BedHeadboard", (-5, .95, -10.48), (2.9, 1.2, .2), wood, solid=False)
    scene.box("BedsideTable", (-7.1, .4, -9), (1, .8, 1), wood)
    scene.box("BedsideLampBase", (-7.1, .84, -9), (.3, .08, .3), trim, solid=False)
    scene.box("BedsideLampStem", (-7.1, 1.04, -9), (.07, .35, .07), trim, solid=False)
    scene.box("BedsideLampShade", (-7.1, 1.27, -9), (.34, .24, .34), lamp, solid=False)
    scene.node("PorchBench", instance="bench", properties="position = Vector3(4.1, 0, 10.4)")
    scene.node("PorchBenchInteraction", instance="marker", properties=(
        'position = Vector3(4.1, 0.2, 9.5)\n'
        'display_name = "Sit on the porch bench"\n'
        'interaction_text = "You pause on the porch and watch the neighborhood wake up."\n'
        'has_seat = true\nseat_offset = Vector3(0, -0.2, 0.9)'
    ))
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
    trim = material(scene, "0.65, 0.51, 0.34")
    awning = material(scene, "0.40, 0.10, 0.085")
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
    portal(scene, "ClassroomPortal", (9.5, 0, -9.5), 2, 2.8, "z", trim, awning, 1)
    scene.label("ClassroomSign", "CLASSROOM 101", (9.4, 2.7, -9.5), yaw=-math.pi/2)
    action(scene, "Classroom", (7.7, .1, -9.5), "enter_classroom", "Enter Classroom 101")
    scene.node("ClassroomReturn", "Marker3D", properties="position = Vector3(7, 0.1, -9.5)")

    # Campus facility portals sit along building arcades and the Research facade,
    # staying clear of courtyard walking routes, columns, trees, and benches.
    red = material(scene, "0.60, 0.22, 0.27")
    green = material(scene, "0.14, 0.35, 0.24")
    # South Building arcade (west side of courtyard): Cafeteria & Library
    scene.box("CafeteriaDoor", (-19.92, 1.4, -1.8), (.1, 2.8, 2), red, solid=False)
    portal(scene, "CafeteriaPortal", (-19.92, 0, -1.8), 2, 2.8, "z", trim, awning, -1)
    scene.label("CafeteriaSign", "CAFETERIA", (-19.8, 2.75, -1.8), yaw=math.pi/2)
    action(scene, "Cafeteria", (-18.6, .1, -1.8), "enter_cafeteria", "Enter Cafeteria")
    scene.node("CafeteriaReturn", "Marker3D", properties="position = Vector3(-18, 0.1, -1.8)")

    scene.box("LibraryDoor", (-19.92, 1.4, -12.75), (.1, 2.8, 2), wood, solid=False)
    portal(scene, "LibraryPortal", (-19.92, 0, -12.75), 2, 2.8, "z", trim, awning, -1)
    scene.label("LibrarySign", "LIBRARY", (-19.8, 2.75, -12.75), yaw=math.pi/2)
    action(scene, "Library", (-18.6, .1, -12.75), "enter_library", "Enter Library")
    scene.node("LibraryReturn", "Marker3D", properties="position = Vector3(-18, 0.1, -12.75)")

    # North Building arcade (east side of courtyard): Electronics (N305), Programming (N302), Chemistry (N401)
    teal = material(scene, "0.14, 0.44, 0.48")
    amber = material(scene, "0.62, 0.42, 0.14")
    scene.box("ElectronicsLabDoor", (19.92, 1.4, 3.75), (.1, 2.8, 2), green, solid=False)
    portal(scene, "ElectronicsLabPortal", (19.92, 0, 3.75), 2, 2.8, "z", trim, awning, 1)
    scene.label("ElectronicsLabSign", "ELECTRONICS LAB (N305)", (19.8, 2.75, 3.75), yaw=-math.pi/2)
    action(scene, "ElectronicsLab", (18.6, .1, 3.75), "enter_electronics_lab", "Enter Electronics Lab (N305)")
    scene.node("ElectronicsLabReturn", "Marker3D", properties="position = Vector3(18, 0.1, 3.75)")

    scene.box("ProgrammingLabDoor", (19.92, 1.4, -1.8), (.1, 2.8, 2), blue, solid=False)
    portal(scene, "ProgrammingLabPortal", (19.92, 0, -1.8), 2, 2.8, "z", trim, awning, 1)
    scene.label("ProgrammingLabSign", "PROGRAMMING LAB (N302)", (19.8, 2.75, -1.8), yaw=-math.pi/2)
    action(scene, "ProgrammingLab", (18.6, .1, -1.8), "enter_programming_lab", "Enter Programming Lab (N302)")
    scene.node("ProgrammingLabReturn", "Marker3D", properties="position = Vector3(18, 0.1, -1.8)")

    scene.box("ChemistryLabDoor", (19.92, 1.4, -12.75), (.1, 2.8, 2), teal, solid=False)
    portal(scene, "ChemistryLabPortal", (19.92, 0, -12.75), 2, 2.8, "z", trim, awning, 1)
    scene.label("ChemistryLabSign", "CHEMISTRY LAB (N401)", (19.8, 2.75, -12.75), yaw=-math.pi/2)
    action(scene, "ChemistryLab", (18.6, .1, -12.75), "enter_chemistry_lab", "Enter Chemistry Lab (N401)")
    scene.node("ChemistryLabReturn", "Marker3D", properties="position = Vector3(18, 0.1, -12.75)")

    # West Building south facade (real Mapúa W312/W314 Physics wing): Physics Lab (W312)
    scene.box("PhysicsLabDoor", (12.0, 1.4, -35.92), (2, 2.8, .1), amber, solid=False)
    portal(scene, "PhysicsLabPortal", (12.0, 0, -35.92), 2, 2.8, "x", trim, awning, 1)
    scene.label("PhysicsLabSign", "PHYSICS LAB (W312)", (12.0, 2.75, -35.8))
    action(scene, "PhysicsLab", (12.0, .1, -34.7), "enter_physics_lab", "Enter Physics Lab (W312)")
    scene.node("PhysicsLabReturn", "Marker3D", properties="position = Vector3(12.0, 0.1, -34.2)")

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
        scene.box("StonePlinth", (0, .24, 0), (length, .48, .42), cream, name, False)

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
    scene.box("GuardCanopy", (-20, 4.1, 31), (4.8, .24, 3.2), red, solid=False)
    for side in (-1, 1):
        scene.box(f"GuardCanopyPost{side}", (-20 + side * 2.15, 2.05, 31), (.18, 4.1, .18), cream, solid=False)
    scene.box("GuardCap", (0, 2.02, 0), (.58, .14, .5), red, "Guard/Model", False)
    scene.box("GuardCapBrim", (0, 1.95, .15), (.64, .045, .48), wood, "Guard/Model", False)
    scene.box("GuardBadge", (.17, 1.26, .24), (.14, .18, .045), paper, "Guard/Model", False)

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
    lanyard = material(scene, "0.72, 0.16, 0.12")
    scene.box("AdminLanyardLeft", (-.1, 1.11, .22), (.04, .42, .035), lanyard, "Attendant/Model", False)
    scene.box("AdminLanyardRight", (.1, 1.11, .22), (.04, .42, .035), lanyard, "Attendant/Model", False)
    scene.box("AdminBadge", (0, .88, .245), (.2, .22, .05), paper, "Attendant/Model", False)
    write(scene, "campus_admission.tscn")


if __name__ == "__main__":
    build_home()
    build_campus_admission()
    build_campus_activities()
