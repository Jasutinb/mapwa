"""Author the reference-based blockout as ordinary, editable Godot scene nodes.

Run from any directory with Python. No runtime generation or external packages.
The supplied site plan determines relative placement; dimensions are game units.
"""
from pathlib import Path
import math
import re


class Scene:
    def __init__(self):
        self.resources = []
        self.nodes = []
        self.serial = 0
        self.cache = {}

    def resource(self, kind, properties):
        if (kind, properties) in self.cache:
            return self.cache[kind, properties]
        self.serial += 1
        name = f"{kind}_{self.serial}"
        self.resources.append(f'[sub_resource type="{kind}" id="{name}"]\n{properties}\n')
        ref = f'SubResource("{name}")'
        self.cache[kind, properties] = ref
        return ref

    def node(self, name, kind="Node3D", parent=".", properties="", instance=None):
        attrs = f'name="{name}"'
        if instance:
            attrs += f' parent="{parent}" instance=ExtResource("{instance}")'
        else:
            attrs += f' type="{kind}"'
            if parent is not None:
                attrs += f' parent="{parent}"'
        self.nodes.append(f'[node {attrs}]\n{properties}\n')

    def box(self, name, pos, size, mat, parent=".", solid=True, yaw=0):
        mesh = self.resource("BoxMesh", f'material = {mat}\nsize = {vec(size)}')
        self.node(name, "StaticBody3D" if solid else "Node3D", parent,
                  f'position = {vec(pos)}\nrotation = Vector3(0, {yaw}, 0)')
        path = name if parent == "." else f"{parent}/{name}"
        self.node("Mesh", "MeshInstance3D", path, f'mesh = {mesh}')
        if solid:
            shape = self.resource("BoxShape3D", f'size = {vec(size)}')
            self.node("Collision", "CollisionShape3D", path, f'shape = {shape}')

    def detail(self, name, pos, size, mat, parent=".", rotation=(0, 0, 0),
               mesh_type="BoxMesh", mesh_properties=""):
        properties = f'material = {mat}\nsize = {vec(size)}'
        if mesh_properties:
            properties += "\n" + mesh_properties
        mesh = self.resource(mesh_type, properties)
        self.node(name, "MeshInstance3D", parent,
                  f'position = {vec(pos)}\nrotation = {vec(rotation)}\nmesh = {mesh}')

    def collider(self, name, pos, size, parent="."):
        self.node(name, "StaticBody3D", parent, f'position = {vec(pos)}')
        body = name if parent == "." else f"{parent}/{name}"
        shape = self.resource("BoxShape3D", f'size = {vec(size)}')
        self.node("Collision", "CollisionShape3D", body, f'shape = {shape}')

    def label(self, name, text, pos, parent=".", yaw=0):
        self.node(name, "Label3D", parent,
                  f'position = {vec(pos)}\nrotation = Vector3(0, {yaw}, 0)\n'
                  f'text = "{text}"\nfont_size = 40\npixel_size = 0.009\n'
                  'outline_size = 0\nmodulate = Color(0.24, 0.16, 0.13, 1)')


def vec(values):
    return "Vector3(" + ", ".join(f"{v:.5f}" for v in values) + ")"


def build_main_building():
    """Bake the lounge's enlarged footprint into geometry, keeping physics unscaled."""
    scenes = Path(__file__).resolve().parents[1] / "scenes"
    source = (scenes / "lounge.tscn").read_text(encoding="utf-8")
    def dimensions(match):
        x, y, z = map(float, match.group(1).split(","))
        if abs(z-12.9) < .001:  # Inclined access: preserve endpoints, no shear.
            z *= math.hypot(.33035043, .9438584*1.2)/1.2
        return "size = " + vec((x*1.5, y, z*1.2))
    source = re.sub(r"size = Vector3\(([^)]+)\)", dimensions, source)
    def transform(match):
        values = list(map(float, match.group(1).split(",")))
        values[9] *= 1.5
        values[11] *= 1.2
        if abs(values[5]) > .01:
            angle = math.atan2(-.33035043, .9438584*1.2)
            values[4:9] = [math.cos(angle), math.sin(angle), 0, -math.sin(angle), math.cos(angle)]
            values[10] -= .12  # Bury the leading edge so walking has no tiny lip.
        return "transform = Transform3D(" + ", ".join(f"{v:.6f}" for v in values) + ")"
    source = re.sub(r"transform = Transform3D\(([^)]+)\)", transform, source)
    def position(match):
        x, y, z = map(float, match.group(1).split(","))
        return "position = " + vec((x*1.5, y, z*1.2))
    source = re.sub(r"position = Vector3\(([^)]+)\)", position, source)
    source = source.replace('parent="Ramp" unique_id=1173692483]\n', 'parent="Ramp" unique_id=1173692483]\nvisible = false\n')
    (scenes / "main_building.tscn").write_text(source, encoding="utf-8")


def build():
    build_main_building()
    s = Scene()
    palette = {
        "cream": (.85, .79, .64), "roof": (.40, .10, .085),
        "trim": (.65, .51, .34), "glass": (.22, .37, .40),
        "paving": (.66, .64, .58), "path": (.79, .76, .66),
        "road": (.28, .31, .32), "green": (.35, .46, .27),
    }
    mats = {k: s.resource("StandardMaterial3D", f'albedo_color = Color({r}, {g}, {b}, 1)\nroughness = 0.9')
            for k, (r, g, b) in palette.items()}
    env = s.resource("Environment", 'background_mode = 1\nbackground_color = Color(0.71, 0.82, 0.87, 1)\nambient_light_source = 2\nambient_light_color = Color(0.85, 0.89, 1, 1)\nambient_light_energy = 0.3\ntonemap_mode = 0')
    s.node("Courtyard", parent=None, properties='script = ExtResource("world")')
    s.node("Environment", "WorldEnvironment", properties=f'environment = {env}')
    s.node("Sun", "DirectionalLight3D", properties='rotation_degrees = Vector3(-58, -28, 0)\nlight_color = Color(1, 0.92, 0.8, 1)\nlight_energy = 0.55\nshadow_enabled = true\ndirectional_shadow_max_distance = 130.0')
    s.box("Ground", (0, -.32, 0), (76, .6, 104), mats["road"])
    # A five-sided lot follows the diagonal Muralla edge (z = 34 + .31*x).
    # Narrow adjacent strips approximate the slant without a rectangular lawn.
    for i in range(58):
        x = -28.5 + i
        end = 34 + .31*x
        s.box(f"Lot{i:02}", (x, -.012, (end-44)/2), (1, .022, end+44), mats["paving"], solid=False)
    s.box("Forecourt", (0, .006, 3), (29, .025, 18), mats["path"], solid=False)

    def wing(name, title, x, z, width, depth, height=9):
        s.node(name, properties=f'position = {vec((x, 0, z))}')
        s.box("Shell", (0, height/2, 0), (width, height, depth), mats["cream"], name)
        s.box("Roof", (0, height+.15, 0), (width+.5, .3, depth+.5), mats["roof"], name)
        for floor in range(3):
            y = 1.8 + floor*2.7
            for face in (-1, 1):
                s.box(f"Band{floor}_{face}", (0, y-1, face*(depth/2+.025)), (width, .16, .10), mats["trim"], name, False)
                for bay in range(max(1, int(width/3))):
                    bx = (bay+.5)*width/max(1, int(width/3))-width/2
                    s.detail(f"WindowFrame{floor}_{face}_{bay}", (bx, y, face*(depth/2+.02)), (1.72, 1.62, .08), mats["trim"], name)
                    s.box(f"Window{floor}_{face}_{bay}", (bx, y, face*(depth/2+.055)), (1.5, 1.4, .08), mats["glass"], name, False)
                    s.detail(f"WindowSill{floor}_{face}_{bay}", (bx, y-.78, face*(depth/2+.12)), (1.85, .14, .26), mats["trim"], name)
                for bay in range(max(1, int(depth/3))):
                    bz = (bay+.5)*depth/max(1, int(depth/3))-depth/2
                    s.detail(f"SideWindowFrame{floor}_{face}_{bay}", (face*(width/2+.02), y, bz), (.08, 1.62, 1.72), mats["trim"], name)
                    s.box(f"SideWindow{floor}_{face}_{bay}", (face*(width/2+.055), y, bz), (.08, 1.4, 1.5), mats["glass"], name, False)
                    s.detail(f"SideWindowSill{floor}_{face}_{bay}", (face*(width/2+.12), y-.78, bz), (.26, .14, 1.85), mats["trim"], name)
        s.label("Sign", title, (0, height-.6, depth/2+.12), name)

    wing("SouthWestBuilding", "SOUTH WEST BUILDING", -21, -39, 14, 10)
    wing("WestBuilding", "WEST BUILDING", 0, -40, 28, 8)
    wing("NorthWestBuilding", "NORTH WEST BUILDING", 21, -39, 14, 10)
    wing("SouthBuilding", "SOUTH BUILDING", -24, -9, 8, 50)
    wing("NorthBuilding", "NORTH BUILDING", 24, -9, 8, 50)
    wing("ResearchBuilding", "RESEARCH BUILDING", 0, 20, 24, 12, 9)
    wing("ResearchExtension", "", 8, 30, 8, 8, 9)

    s.node("Gymnasium", properties='position = Vector3(0, 0, -27)')
    s.box("Hall", (0, 3, 0), (20, 6, 18), mats["cream"], "Gymnasium")
    # Shallow barrel roof, faceted deliberately to match the low-poly campus.
    for segment in range(16):
        a = math.pi*segment/16
        b = math.pi*(segment+1)/16
        x1, y1 = 10.5*math.cos(a), 2.4*math.sin(a)
        x2, y2 = 10.5*math.cos(b), 2.4*math.sin(b)
        length = math.hypot(x2-x1, y2-y1)
        name = f"RoofPanel{segment:02}"
        s.node(name, parent="Gymnasium", properties=f'position = {vec(((x1+x2)/2, 6+(y1+y2)/2, 0))}\nrotation = Vector3(0, 0, {math.atan2(y2-y1, x2-x1)})')
        s.box("Panel", (0, 0, 0), (length+.04, .16, 18.6), mats["roof"], f"Gymnasium/{name}")
    s.label("Sign", "GYMNASIUM", (0, 5.3, 9.1), "Gymnasium")
    s.node("Lounge", instance="lounge")
    s.label("MainSign", "MAIN BUILDING", (0, 3.25, -5.7))
    # Visual treads follow the lounge's smooth collision slope.
    for step in range(18):
        height = .23*(step+1)
        s.box(f"RoofStair{step:02}", (-13.05, height/2, 2.05-step*.8), (4.2, height, .8), mats["trim"], solid=False)
    stair_rail_angle = -math.atan2(3.9, -13.6)
    stair_rail_length = math.hypot(13.6, 3.9)
    for side in (-1, 1):
        rail_x = -13.05 + side*1.72
        s.detail(f"RoofStairHandrail{side}", (rail_x, 3.13, -4.75), (.12, .12, stair_rail_length), mats["trim"], rotation=(stair_rail_angle, 0, 0))
        for index in range(9):
            t = (index+1)/10
            z = 2.05 - 13.6*t
            rail_y = 1.18 + 3.9*t
            s.detail(f"RoofStairBaluster{side}_{index}", (rail_x, rail_y-.45, z), (.1, .9, .1), mats["trim"])

    def roof_edge(name, start, end, along_x):
        if along_x:
            x1, x2 = start[0], end[0]
            z = start[1]
            length = abs(x2-x1)
            center = ((x1+x2)/2, 4.53, z)
            s.detail(name, center, (length, .12, .12), mats["trim"])
            for index in range(int(length/1.5)+1):
                x = x1 + (x2-x1)*index/max(1, int(length/1.5))
                s.detail(f"{name}Post{index}", (x, 4.17, z), (.1, .72, .1), mats["trim"])
        else:
            x = start[0]
            z1, z2 = start[1], end[1]
            length = abs(z2-z1)
            center = (x, 4.53, (z1+z2)/2)
            s.detail(name, center, (.12, .12, length), mats["trim"])
            for index in range(int(length/1.5)+1):
                z = z1 + (z2-z1)*index/max(1, int(length/1.5))
                s.detail(f"{name}Post{index}", (x, 4.17, z), (.1, .72, .1), mats["trim"])

    roof_edge("RoofFrontRailing", (-9.8, -5.7), (9.8, -5.7), True)
    roof_edge("RoofWestRailingBack", (-10.05, -18.1), (-10.05, -15.0), False)
    roof_edge("RoofWestRailingFront", (-10.05, -11.6), (-10.05, -5.9), False)

    s.node("Chapel", properties='position = Vector3(23, 0, 29)')
    mesh = s.resource("CylinderMesh", f'material = {mats["cream"]}\ntop_radius = 4.3\nbottom_radius = 4.3\nheight = 5\nradial_segments = 16')
    shape = s.resource("CylinderShape3D", 'radius = 4.3\nheight = 5')
    s.node("Shell", "StaticBody3D", "Chapel", 'position = Vector3(0, 2.5, 0)')
    s.node("Mesh", "MeshInstance3D", "Chapel/Shell", f'mesh = {mesh}')
    s.node("Collision", "CollisionShape3D", "Chapel/Shell", f'shape = {shape}')
    roof = s.resource("CylinderMesh", f'material = {mats["roof"]}\ntop_radius = 0.7\nbottom_radius = 4.7\nheight = 1.5\nradial_segments = 16')
    s.node("Roof", "MeshInstance3D", "Chapel", f'position = Vector3(0, 5.75, 0)\nmesh = {roof}')
    s.box("Door", (0, 1.35, -4.31), (1.7, 2.7, .1), mats["roof"], "Chapel", False)
    s.box("CrossVertical", (0, 7.2, 0), (.14, 1.5, .14), mats["trim"], "Chapel", False)
    s.box("CrossHorizontal", (0, 7.4, 0), (.85, .14, .14), mats["trim"], "Chapel", False)
    s.label("Sign", "CHAPEL", (0, 3.8, -4.4), "Chapel", math.pi)

    # Covered paths along the inward-facing academic wings.
    for side in (-1, 1):
        x = side*18.2
        s.box(f"ArcadeRoof{side}", (x, 3.3, -10), (3.5, .18, 48), mats["roof"])
        for i in range(9):
            z = -32+i*5.5
            s.box(f"Column{side}_{i}", (side*16.8, 1.55, z), (.28, 3.1, .28), mats["cream"])
            s.detail(f"ColumnBase{side}_{i}", (side*16.8, .22, z), (.52, .44, .52), mats["trim"])
            s.detail(f"ColumnCapital{side}_{i}", (side*16.8, 3.03, z), (.54, .24, .54), mats["trim"])
    s.box("RearWalkRoof", (0, 3.3, -33.8), (34, .18, 2.8), mats["roof"])

    # Perimeter collision follows the streets; the Muralla entrance is a gap.
    s.box("SolanaBoundary", (0, .5, -44.5), (59, 1, .35), mats["trim"])
    s.box("LeftBoundary", (-29, .5, -9), (.35, 1, 70), mats["trim"])
    s.box("SanFranciscoBoundary", (29, .5, -1), (.35, 1, 88), mats["trim"])
    def slant(name, left, right):
        center = (left+right)/2
        s.box(name, (center, .5, 34+.31*center), ((right-left)*math.sqrt(1+.31**2), 1, .35), mats["trim"], yaw=-math.atan(.31))
    slant("MurallaWest", -29, -20)
    slant("MurallaEast", -14, 29)
    s.node("MurallaEntry", "Marker3D", properties='position = Vector3(-17, 0.1, 28.7)')
    s.node("Spawn", "Marker3D", properties='position = Vector3(0, 0.1, 9)')
    s.node("Mila", instance="student", properties='position = Vector3(-8.5, 0.1, 7)')
    for name, x, z in [("WestTree", -12, 7), ("EastTree", 12, 6), ("GymWestTree", -13, -24), ("GymEastTree", 13, -24), ("ChapelTree", 17, 34)]:
        s.box(name+"Bed", (x, .12, z), (3.4, .24, 3.4), mats["green"])
        s.node(name, instance="tree", properties=f'position = {vec((x, .24, z))}')
    s.node("EastBench", instance="bench", properties='position = Vector3(11, 0, 9)')
    s.node("BenchInteraction", instance="marker", properties='position = Vector3(11, 0.2, 8.1)\ndisplay_name = "Sit for a moment"\ninteraction_text = "You take a breath and let the courtyard sounds fill the quiet. No rush. The campus will still be here."\nhas_seat = true\nseat_offset = Vector3(0, -0.2, 0.9)')

    extensions = '\n'.join(f'[ext_resource type="{kind}" path="res://{path}" id="{key}"]' for key, kind, path in [
        ("world", "Script", "scripts/courtyard.gd"),
        ("lounge", "PackedScene", "scenes/main_building.tscn"),
        ("student", "PackedScene", "scenes/campus_student.tscn"),
        ("tree", "PackedScene", "scenes/props/tree.tscn"),
        ("bench", "PackedScene", "scenes/props/bench.tscn"),
        ("marker", "PackedScene", "scenes/interaction_marker.tscn")])
    output = Path(__file__).resolve().parents[1] / "scenes/courtyard.tscn"
    output.write_text('[gd_scene format=3]\n\n'+extensions+'\n\n'+'\n'.join(s.resources+s.nodes), encoding="utf-8")
    print(f"Authored {output.name}: {len(s.nodes)} editable nodes")


if __name__ == "__main__":
    build()
