"""Author the bedroom equipment shelf layer without changing the home scene."""
from pathlib import Path

from build_campus import Scene, vec


def build():
    scene = Scene()
    wood = scene.resource("StandardMaterial3D", "albedo_color = Color(0.37, 0.21, 0.13, 1)")
    dark = scene.resource("StandardMaterial3D", "albedo_color = Color(0.12, 0.18, 0.20, 1)")
    blue = scene.resource("StandardMaterial3D", "albedo_color = Color(0.18, 0.37, 0.51, 1)")
    paper = scene.resource("StandardMaterial3D", "albedo_color = Color(0.97, 0.93, 0.79, 1)")
    scene.node("HomeEquipment", parent=None, properties='script = ExtResource("equipment")')
    placements = {"Laptop": (3, -7), "Calculator": (6, -7), "Wallet": (3, -10), "Charger": (6, -10)}
    for name, (x, z) in placements.items():
        scene.box(name + "Shelf", (x, .35, z), (1.45, .7, .85), wood)
        scene.node(name, properties=(
            f'position = {vec((x, .05, z))}\nscript = ExtResource("action")\n'
            f'action_id = "equipment_{name.lower()}"\ndisplay_name = "Pick up {name.lower()}"\nactivation_radius = 1.6'
        ), instance="marker")
        if name == "Laptop":
            scene.box("Keyboard", (0, .7, 0), (.85, .05, .58), dark, name, False)
            scene.box("Screen", (0, .96, -.26), (.85, .48, .045), blue, name, False)
        elif name == "Calculator":
            scene.box("Body", (0, .7, 0), (.26, .07, .47), dark, name, False)
            scene.box("Display", (0, .74, -.12), (.2, .02, .12), blue, name, False)
            for row in range(3):
                scene.box(f"Keys{row}", (0, .74, row*.08), (.2, .02, .045), paper, name, False)
        elif name == "Charger":
            scene.box("Plug", (0, .72, 0), (.25, .1, .28), paper, name, False)
            scene.box("Cable", (.22, .71, 0), (.3, .04, .05), dark, name, False)
        else:
            scene.box("Leather", (0, .71, 0), (.45, .07, .28), dark, name, False)
            scene.box("Fold", (0, .75, 0), (.02, .01, .28), wood, name, False)
    scene.box("Outlet", (8.80, .9, -6), (.08, .24, .18), paper, solid=False)
    scene.node("ReturnItems", properties=(
        f'position = {vec((7.5, .05, -5.5))}\nscript = ExtResource("action")\n'
        'action_id = "equipment_store"\ndisplay_name = "Return items home / Free a slot"\nactivation_radius = 1.6'
    ), instance="marker")
    content = '''[gd_scene format=3]

[ext_resource type="Script" path="res://scripts/home_equipment.gd" id="equipment"]
[ext_resource type="Script" path="res://scripts/day_action.gd" id="action"]
[ext_resource type="PackedScene" path="res://scenes/interaction_marker.tscn" id="marker"]

'''
    content += "\n".join(scene.resources) + "\n" + "\n".join(scene.nodes)
    (Path(__file__).resolve().parents[1] / "scenes" / "home_equipment.tscn").write_text(content, encoding="utf-8")


if __name__ == "__main__":
    build()
