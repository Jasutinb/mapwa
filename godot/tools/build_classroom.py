"""Author Classroom 101 as editable scene nodes; no runtime Python needed."""
from pathlib import Path

from build_campus import Scene
from build_day_spaces import action, material, room_trim


SCENES = Path(__file__).resolve().parents[1] / "scenes"


def build():
    scene = Scene()
    cream = material(scene, "0.89, 0.82, 0.67")
    tile = material(scene, "0.76, 0.72, 0.61")
    wood = material(scene, "0.45, 0.29, 0.17")
    green = material(scene, "0.14, 0.31, 0.24")
    blue = material(scene, "0.18, 0.37, 0.51")
    paper = material(scene, "0.97, 0.93, 0.79")
    trim = material(scene, "0.64, 0.50, 0.33")
    light = material(scene, "0.96, 0.87, 0.68")
    scene.node("ClassroomWorld", parent=None, properties=(
        'script = ExtResource("world")\n'
        'observation = "Classroom 101  /  Wander between the desks, meet the professor, or return to the lounge."\n'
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
    scene.box("Floor", (0, -.12, 0), (18, .24, 20), tile)
    scene.box("BackWall", (0, 3, -10), (18, 6, .24), cream)
    scene.box("FrontWall", (0, 3, 10), (18, 6, .24), cream)
    scene.box("LeftWall", (-9, 3, 0), (.24, 6, 20), cream)
    scene.box("RightWall", (9, 3, 0), (.24, 6, 20), cream)
    # A tall ceiling gives the third-person spring arm space over desks.
    scene.box("Ceiling", (0, 6.15, 0), (18, .3, 20), cream)
    for side in [-1, 1]:
        for index, z in enumerate([-5, 0, 5]):
            scene.box(f"Window{side}_{index}", (side*8.85, 3, z), (.08, 2.2, 2.8), blue, solid=False)
    room_trim(scene, cream, trim, light)
    scene.box("Blackboard", (0, 2.6, -9.8), (7, 2.8, .08), green, solid=False)
    scene.box("ChalkTray", (0, 1.12, -9.62), (7.2, .1, .22), trim, solid=False)
    for name, text, y in [
        ("BoardHeading", "BUILD SOMETHING THAT FLIES", 3.1),
        ("BoardNotes", "Fold. Try. Adjust. Try again.", 2.3),
    ]:
        scene.node(name, "Label3D", properties=(
            f'position = Vector3(0, {y}, -9.65)\ntext = "{text}"\n'
            'font_size = 32\npixel_size = 0.009\noutline_size = 0\n'
            'modulate = Color(0.97, 0.93, 0.79, 1)'
        ))
    # Central and outside aisles stay clear; each furniture piece has real collision.
    for side in [-1, 1]:
        for index, z in enumerate([-1.5, 2, 5.5]):
            x = side*4.5
            prefix = f"Desk{side}_{index}"
            scene.box(prefix, (x, .82, z), (3, .16, 1.2), wood)
            for leg in [-1, 1]:
                scene.box(f"{prefix}Leg{leg}", (x+leg*1.15, .37, z), (.15, .74, .8), wood)
            scene.box(f"{prefix}Chair", (x, .45, z+1.1), (.8, .9, .7), blue)
            scene.box(f"{prefix}Paper", (x, .92, z), (.5, .025, .4), paper, solid=False)
    scene.box("ProfessorDesk", (0, .85, -7.6), (3.5, .2, 1), wood)
    scene.box("ProfessorDeskLeg", (0, .4, -7.6), (.3, .8, .7), wood)
    scene.box("ProfessorNotebook", (-.65, .98, -7.6), (.55, .035, .4), paper, solid=False)
    scene.box("ProfessorCup", (.95, 1.08, -7.55), (.18, .2, .18), blue, solid=False)
    scene.box("ExamTable", (-5.5, .85, -7.4), (2.2, .18, 1.0), wood)
    scene.box("ExamTableLeg", (-5.5, .4, -7.4), (.25, .8, .7), wood)
    scene.box("ExamPaper", (-5.5, .96, -7.4), (.65, .03, .45), paper, solid=False)
    scene.label("ExamSign", "EXAM DESK", (-5.5, 1.65, -7.4))
    action(scene, "ExamDesk", (-5.5, .1, -6.1), "room_exam", "Take scheduled exam")
    scene.node("Professor", instance="staff_model", properties=(
        'position = Vector3(0, 0, -5.4)\nscript = ExtResource("staff")\n'
        'action_id = "attend_class"\ndisplay_name = "Professor / paper-plane lesson"\nteaches = true'
    ))
    scene.node("LessonGlider", instance="airplane", properties=(
        'position = Vector3(0.35, 1.05, -7.25)\n'
        'flight_offset = Vector3(6.0, 0.0, 1.5)\nflight_duration = 1.7'
    ))
    # Role-specific glasses reuse the existing student's character proportions.
    scene.box("Glasses", (0, 1.56, .235), (.47, .08, .04), green, "Professor/Model", False)
    scene.box("Door", (0, 1.5, 9.82), (2.4, 3, .08), blue, solid=False)
    scene.label("ExitSign", "MAIN BUILDING LOUNGE", (0, 3.5, 9.7), yaw=3.14159265)
    action(scene, "LeaveClassroom", (0, .1, 7), "leave_classroom", "Return to Main Building lounge")
    scene.node("Spawn", "Marker3D", properties="position = Vector3(0, 0.1, 6)")
    external = '''[ext_resource type="Script" path="res://scripts/exploration_world.gd" id="world"]
[ext_resource type="Script" path="res://scripts/day_action.gd" id="action"]
[ext_resource type="PackedScene" path="res://scenes/interaction_marker.tscn" id="marker"]
[ext_resource type="PackedScene" path="res://scenes/campus_student.tscn" id="staff_model"]
[ext_resource type="Script" path="res://scripts/day_staff.gd" id="staff"]
[ext_resource type="PackedScene" path="res://scenes/props/paper_airplane.tscn" id="airplane"]
'''
    content = "[gd_scene format=3]\n\n" + external + "\n"
    content += "\n".join(scene.resources) + "\n" + "\n".join(scene.nodes)
    (SCENES / "classroom_world.tscn").write_text(content, encoding="utf-8")


if __name__ == "__main__":
    build()
