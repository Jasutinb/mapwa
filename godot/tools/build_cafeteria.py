"""Author the Campus Cafeteria as editable scene nodes; no runtime Python needed."""
from pathlib import Path

from build_campus import Scene
from build_day_spaces import action, material, room_trim


SCENES = Path(__file__).resolve().parents[1] / "scenes"


def build():
    scene = Scene()
    cream = material(scene, "0.93, 0.85, 0.71")
    tile = material(scene, "0.80, 0.72, 0.60")
    wood = material(scene, "0.49, 0.30, 0.17")
    terracotta = material(scene, "0.68, 0.29, 0.20")
    slate = material(scene, "0.20, 0.24, 0.25")
    sky = material(scene, "0.55, 0.74, 0.82")
    apron = material(scene, "0.95, 0.91, 0.82")
    tray = material(scene, "0.78, 0.44, 0.22")
    trim = material(scene, "0.61, 0.43, 0.28")
    light = material(scene, "0.98, 0.85, 0.62")
    rice = material(scene, "0.97, 0.91, 0.74")
    scene.node("CafeteriaWorld", parent=None, properties=(
        'script = ExtResource("world")\n'
        'observation = "Campus Cafeteria  /  Grab a hot meal to restore energy, or return to the courtyard."\n'
        'preferred_camera_distance = 2.35'
    ))
    environment = scene.resource("Environment", (
        "background_mode = 1\nbackground_color = Color(0.75, 0.82, 0.84, 1)\n"
        "ambient_light_source = 3\nambient_light_color = Color(1, 0.91, 0.78, 1)\n"
        "ambient_light_energy = 0.7\ntonemap_mode = 0"
    ))
    scene.node("Environment", "WorldEnvironment", properties=f"environment = {environment}")
    scene.node("CeilingLight", "OmniLight3D", properties=(
        "position = Vector3(0, 5.5, 0)\nlight_color = Color(1, 0.94, 0.84, 1)\n"
        "light_energy = 1.35\nomni_range = 24.0"
    ))
    scene.box("Floor", (0, -.12, 0), (18, .24, 20), tile)
    scene.box("BackWall", (0, 3, -10), (18, 6, .24), cream)
    scene.box("FrontWall", (0, 3, 10), (18, 6, .24), cream)
    scene.box("LeftWall", (-9, 3, 0), (.24, 6, 20), cream)
    scene.box("RightWall", (9, 3, 0), (.24, 6, 20), cream)
    # A tall ceiling gives the third-person spring arm space over dining tables.
    scene.box("Ceiling", (0, 6.15, 0), (18, .3, 20), cream)
    for side in [-1, 1]:
        for index, z in enumerate([-5, 0, 5]):
            scene.box(f"Window{side}_{index}", (side*8.85, 3, z), (.08, 2.2, 2.8), sky, solid=False)
    room_trim(scene, cream, trim, light)
    scene.box("MenuBoard", (0, 2.7, -9.8), (7.6, 2.6, .08), slate, solid=False)
    for name, text, y in [
        ("MenuHeading", "HOT MEAL - P50", 3.15),
        ("MenuDetails", "Restores Energy +40 · +5 Finance XP", 2.35),
    ]:
        scene.node(name, "Label3D", properties=(
            f'position = Vector3(0, {y}, -9.65)\ntext = "{text}"\n'
            'font_size = 32\npixel_size = 0.009\noutline_size = 0\n'
            'modulate = Color(0.97, 0.93, 0.79, 1)'
        ))
    # Dining tables and benches flank a wide central aisle from Spawn to Vendor.
    for side in [-1, 1]:
        for index, z in enumerate([-1.5, 2.0, 5.5]):
            x = side*4.8
            prefix = f"Table{side}_{index}"
            scene.box(prefix, (x, .82, z), (3.0, .16, 1.3), wood)
            for leg in [-1, 1]:
                scene.box(f"{prefix}Leg{leg}", (x+leg*1.15, .37, z), (.15, .74, .8), wood)
            for bench_side in [-1, 1]:
                bench_z = z + bench_side*1.0
                scene.box(f"{prefix}Bench{bench_side}", (x, .24, bench_z), (2.6, .48, .44), terracotta)
            scene.box(f"{prefix}Tray", (x, .92, z), (.7, .03, .45), tray, solid=False)
            scene.box(f"{prefix}Plate", (x - .38, .95, z), (.48, .04, .4), apron, solid=False)
            scene.box(f"{prefix}Rice", (x - .38, .99, z), (.3, .07, .27), rice, solid=False)
            scene.box(f"{prefix}SideDish", (x + .42, .96, z), (.24, .08, .24), terracotta, solid=False)
            scene.box(f"{prefix}Cup", (x + .72, 1.04, z + .18), (.16, .22, .16), apron, solid=False)
    scene.box("ServiceCounter", (0, .55, -7.2), (8.6, 1.1, 1.2), terracotta)
    scene.box("CounterTop", (0, 1.14, -7.2), (8.8, .08, 1.35), wood, solid=False)
    for index, tray_x in enumerate([-2.4, 0, 2.4]):
        scene.box(f"SteamTray{index}", (tray_x, 1.22, -7.2), (1.3, .08, .75), apron, solid=False)
    scene.node("Vendor", instance="staff_model", properties=(
        'position = Vector3(0, 0, -5.4)\nscript = ExtResource("staff")\n'
        'action_id = "buy_meal"\ndisplay_name = "Cafeteria vendor / hot meal (₱50)"'
    ))
    # Role-specific apron and hat reuse the campus character proportions.
    scene.box("Apron", (0, .80, .195), (.54, .78, .04), apron, "Vendor/Model", False)
    scene.box("Hat", (0, 1.94, .02), (.48, .18, .44), apron, "Vendor/Model", False)
    scene.box("Door", (0, 1.5, 9.82), (2.4, 3, .08), terracotta, solid=False)
    scene.label("ExitSign", "CAMPUS COURTYARD", (0, 3.5, 9.7), yaw=3.14159265)
    action(scene, "LeaveCafeteria", (0, .1, 7), "leave_room", "Return to campus")
    scene.node("Spawn", "Marker3D", properties="position = Vector3(0, 0.1, 6)")
    external = '''[ext_resource type="Script" path="res://scripts/exploration_world.gd" id="world"]
[ext_resource type="Script" path="res://scripts/day_action.gd" id="action"]
[ext_resource type="PackedScene" path="res://scenes/interaction_marker.tscn" id="marker"]
[ext_resource type="PackedScene" path="res://scenes/campus_student.tscn" id="staff_model"]
[ext_resource type="Script" path="res://scripts/day_staff.gd" id="staff"]
'''
    content = "[gd_scene format=3]\n\n" + external + "\n"
    content += "\n".join(scene.resources) + "\n" + "\n".join(scene.nodes)
    (SCENES / "cafeteria_world.tscn").write_text(content, encoding="utf-8")


if __name__ == "__main__":
    build()
