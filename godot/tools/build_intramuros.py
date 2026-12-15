"""Author the explorable Intramuros district as editable scenes, with no runtime generation.

The old Pygame room supplies stone paving, perimeter walls, cathedral landmark,
bus, and school connection. This compressed layout is a gameplay adaptation.
"""
from pathlib import Path

from build_campus import Scene, vec


SCENES = Path(__file__).resolve().parents[1] / "scenes"
EXTERNAL = '''[ext_resource type="Script" path="res://scripts/intramuros.gd" id="world"]
[ext_resource type="Script" path="res://scripts/day_action.gd" id="action"]
[ext_resource type="PackedScene" path="res://scenes/interaction_marker.tscn" id="marker"]
[ext_resource type="PackedScene" path="res://scenes/props/bench.tscn" id="bench"]
[ext_resource type="PackedScene" path="res://scenes/props/tree.tscn" id="tree"]
'''


def build():
    s = Scene()
    colors = {
        "stone": (.62, .58, .49), "mortar": (.43, .41, .36),
        "cream": (.88, .80, .65), "roof": (.45, .16, .12),
        "wood": (.35, .23, .15), "glass": (.18, .29, .30),
        "road": (.36, .36, .33), "green": (.36, .45, .27),
        "blue": (.16, .35, .48), "ochre": (.76, .56, .31),
    }
    mats = {name: s.resource("StandardMaterial3D",
                            f'albedo_color = Color({r}, {g}, {b}, 1)\nroughness = 0.9')
            for name, (r, g, b) in colors.items()}
    env = s.resource("Environment", (
        'background_mode = 1\nbackground_color = Color(0.71, 0.82, 0.87, 1)\n'
        'ambient_light_source = 3\nambient_light_color = Color(1, 0.94, 0.83, 1)\n'
        'ambient_light_energy = 0.35\ntonemap_mode = 0'
    ))
    s.node("IntramurosWorld", parent=None, properties='script = ExtResource("world")')
    s.node("Environment", "WorldEnvironment", properties=f'environment = {env}')
    s.node("Sun", "DirectionalLight3D", properties=(
        'rotation_degrees = Vector3(-58, -28, 0)\nlight_energy = 0.65\n'
        'light_color = Color(1, 0.93, 0.82, 1)\nshadow_enabled = true\n'
        'directional_shadow_max_distance = 115.0'
    ))
    # One flat collision surface avoids seams and raised curbs blocking the walk.
    s.box("Ground", (0, -.15, 0), (84, .3, 84), mats["stone"])
    s.box("SouthStreet", (0, .007, 26), (79, .014, 10), mats["road"], solid=False)
    s.box("Plaza", (0, .009, 6), (36, .018, 28), mats["cream"], solid=False)
    # Thin decorative mortar lines suggest stone courses without separate colliders.
    for i in range(27):
        z = -6 + i
        s.box(f"PavingRow{i}", (0, .021, z), (36, .008, .035), mats["mortar"], solid=False)
        for j in range(12):
            x = -16.5 + j * 3 + (1.5 if i % 2 else 0)
            if x < 18:
                s.box(f"PavingJoint{i}_{j}", (x, .022, z + .5), (.035, .008, .97), mats["mortar"], solid=False)
    for x in [-28, 28]:
        s.box(f"Lane{x}", (x, .007, -2), (10, .014, 42), mats["cream"], solid=False)
    for name, pos, size in [
        ("NorthWall", (0, 2, -41), (82, 4, 2)),
        ("SouthWall", (0, 2, 41), (82, 4, 2)),
        ("WestWall", (-41, 2, 0), (2, 4, 84)),
        ("EastWall", (41, 2, 0), (2, 4, 84)),
    ]:
        s.box(name, pos, size, mats["stone"])
    for i in range(21):
        s.box(f"NorthBattlement{i}", (-38 + i * 3.8, 4.35, -41), (1.7, .7, 2), mats["stone"])
        s.box(f"WestBattlement{i}", (-41, 4.35, -38 + i * 3.8), (2, .7, 1.7), mats["stone"])

    # Accessible west wall promenade, with a gentle collision ramp and visual treads.
    s.box("WallWalk", (-36, 3, -11), (5, .4, 31), mats["stone"])
    s.box("WallWalkOuterRail", (-38.5, 3.7, -11), (.22, 1.0, 30), mats["stone"])
    s.box("WallWalkInnerRail", (-33.5, 3.7, -12), (.22, 1.0, 28), mats["stone"])
    s.node("Ramp", properties='position = Vector3(-36, 1.505, 9.5)\nrotation = Vector3(0.309703, 0, 0)')
    s.box("Slope", (0, 0, 0), (5, .2, 10.4995), mats["stone"], "Ramp")
    # The ramp top at z=4.5 meets the promenade surface at y=3.2.
    for i in range(20):
        s.box(f"Tread{i}", (-36, .08 + i * .16, 14.2 - i * .5), (5, .08, .48), mats["cream"], solid=False)
    s.label("WallSign", "WALL WALK", (-36, 2.3, 15.5))

    lamp_positions = [
        (-16.5, -2), (16.5, -2), (-16.5, 9), (16.5, 9),
        (-16.5, 20), (16.5, 20), (-34, 24), (34, 24),
        (-34, 34), (34, 34),
    ]
    for index, (x, z) in enumerate(lamp_positions):
        inward = 1 if x < 0 else -1
        s.detail(f"VintageLampBase{index}", (x, .2, z), (.48, .4, .48), mats["mortar"])
        s.detail(f"VintageLampPole{index}", (x, 2.45, z), (.14, 4.5, .14), mats["wood"])
        s.detail(f"VintageLampArm{index}", (x + inward * .42, 4.48, z), (.9, .12, .12), mats["wood"])
        s.detail(f"VintageLampLantern{index}", (x + inward * .82, 4.2, z), (.42, .5, .42), mats["ochre"])
        s.detail(f"VintageLampCap{index}", (x + inward * .82, 4.5, z), (.5, .1, .5), mats["wood"])

    s.node("Cathedral", properties='position = Vector3(0, 0, -20)')
    s.box("Nave", (0, 5.5, -2), (18, 11, 22), mats["cream"], "Cathedral")
    s.box("Cornice", (0, 10.8, -2), (19, .5, 23), mats["stone"], "Cathedral")
    s.node("RoofLeft", parent="Cathedral", properties='position = Vector3(-4.5, 12.2, -2)\nrotation = Vector3(0, 0, 0.28)')
    s.box("Tiles", (0, 0, 0), (9.8, .3, 23), mats["roof"], "Cathedral/RoofLeft", False)
    s.node("RoofRight", parent="Cathedral", properties='position = Vector3(4.5, 12.2, -2)\nrotation = Vector3(0, 0, -0.28)')
    s.box("Tiles", (0, 0, 0), (9.8, .3, 23), mats["roof"], "Cathedral/RoofRight", False)
    for x in [-6, 0, 6]:
        s.box(f"Portal{x}", (x, 2.1, 9.03), (2.6, 4.2, .12), mats["wood"], "Cathedral", False)
        for side in [-1, 1]:
            s.box(f"Frame{x}_{side}", (x + side * 1.55, 2.5, 9.16), (.35, 5, .4), mats["stone"], "Cathedral", False)
        s.box(f"Lintel{x}", (x, 5, 9.16), (3.5, .4, .4), mats["stone"], "Cathedral", False)
    disk = s.resource("CylinderMesh", f'material = {mats["glass"]}\ntop_radius = 1.4\nbottom_radius = 1.4\nheight = 0.16\nradial_segments = 24')
    s.node("RoseWindow", "MeshInstance3D", "Cathedral", f'position = Vector3(0, 7.8, 9.08)\nrotation = Vector3(1.570796, 0, 0)\nmesh = {disk}')
    for x in [-11, 11]:
        tower = f"Tower{x}"
        s.node(tower, parent="Cathedral", properties=f'position = {vec((x, 0, 6))}')
        path = f"Cathedral/{tower}"
        s.box("Base", (0, 6, 0), (4, 12, 5), mats["stone"], path)
        s.box("BellOpening", (0, 13.2, 0), (4.1, 2.4, 5.1), mats["mortar"], path, False)
        for dx in [-1.7, 1.7]:
            for dz in [-2.2, 2.2]:
                s.box(f"Pillar{dx}_{dz}", (dx, 13.2, dz), (.6, 2.4, .6), mats["cream"], path)
        s.detail("Bell", (0, 13.1, 2.62), (.72, .82, .72), mats["ochre"], path)
        s.detail("BellClapper", (0, 12.72, 2.88), (.16, .42, .16), mats["wood"], path)
        s.detail("BellBrace", (0, 13.75, 2.72), (1.3, .12, .12), mats["wood"], path)
        s.box("Cap", (0, 14.5, 0), (4.8, .4, 5.8), mats["roof"], path)
        s.box("CrossUpright", (0, 15.8, 0), (.18, 2.3, .18), mats["wood"], path, False)
        s.box("CrossArm", (0, 16.2, 0), (1.25, .18, .18), mats["wood"], path, False)
    s.detail("CathedralPedimentBase", (0, 11.35, 9.25), (13.5, .42, .5), mats["stone"], "Cathedral")
    s.detail("CathedralPedimentLeft", (-3.15, 12.02, 9.25), (6.6, .48, .5), mats["stone"], "Cathedral", rotation=(0, 0, .28))
    s.detail("CathedralPedimentRight", (3.15, 12.02, 9.25), (6.6, .48, .5), mats["stone"], "Cathedral", rotation=(0, 0, -.28))
    s.detail("PedimentMedallion", (0, 11.85, 9.55), (.9, .9, .16), mats["ochre"], "Cathedral")
    for side in [-1, 1]:
        for index, z in enumerate([-11, -5, 1, 7]):
            s.detail(f"CathedralButtress{side}_{index}", (side * 9.45, 3.2, z), (.9, 6.4, 1.5), mats["stone"], "Cathedral")
    s.label("CathedralSign", "CATHEDRAL FORECOURT", (0, 1.4, -6))

    # Heritage shells give the lanes structure without claiming functioning shops.
    for side in [-1, 1]:
        for i, z in enumerate([-25, -12, 1]):
            name = f"Heritage{side}_{i}"
            x = side * 23
            s.node(name, properties=f'position = {vec((x, 0, z))}')
            s.box("Shell", (0, 3.5, 0), (7, 7, 10), mats["cream" if i % 2 else "ochre"], name)
            s.box("Roof", (0, 7.2, 0), (8, .4, 11), mats["roof"], name)
            for y in [2, 5]:
                for dz in [-3, 0, 3]:
                    s.box(f"Window{y}_{dz}", (-side * 3.56, y, dz), (.12, 1.7, 1.4), mats["glass"], name, False)
                    facade_x = -side * 3.68
                    for frame_side in [-1, 1]:
                        s.detail(f"VentanillaFrame{y}_{dz}_{frame_side}", (facade_x, y, dz + frame_side * .76), (.16, 1.92, .12), mats["wood"], name)
                    s.detail(f"VentanillaSill{y}_{dz}", (facade_x, y - .9, dz), (.28, .14, 1.7), mats["stone"], name)
                    s.detail(f"VentanillaHead{y}_{dz}", (facade_x, y + .9, dz), (.2, .14, 1.7), mats["wood"], name)
                    if y == 5:
                        balcony_x = -side * 4.08
                        s.detail(f"JulietBalconyFloor{dz}", (balcony_x, 4.05, dz), (.9, .14, 2.8), mats["stone"], name)
                        s.detail(f"JulietBalconyRail{dz}", (-side * 4.55, 4.62, dz), (.1, .1, 2.8), mats["wood"], name)
                        for baluster in range(7):
                            rail_z = dz - 1.2 + baluster * .4
                            s.detail(f"JulietBaluster{dz}_{baluster}", (-side * 4.55, 4.27, rail_z), (.08, .68, .08), mats["wood"], name)
            s.box("Awning", (-side * 4, 3.2, 0), (1.8, .2, 10.5), mats["roof"], name, False)
            for index, z in enumerate([-4.7, 4.7]):
                s.detail(f"StonePilaster{index}", (-side * 3.68, 3.5, z), (.34, 7, .45), mats["stone"], name)
    for i, (x, z) in enumerate([(-13, 9), (13, 9), (-13, -3), (13, -3)]):
        s.box(f"Planter{i}", (x, .18, z), (3, .36, 3), mats["stone"])
        s.node(f"Tree{i}", properties=f'position = {vec((x, .36, z))}', instance="tree")
    for i, x in enumerate([-9, 9]):
        s.node(f"Bench{i}", properties=f'position = {vec((x, 0, 13))}', instance="bench")
    s.box("FountainBase", (0, .4, 5), (3.4, .8, 3.4), mats["stone"])
    s.box("FountainWater", (0, .83, 5), (2.7, .06, 2.7), mats["blue"], solid=False)
    s.box("FountainColumn", (0, 1.2, 5), (.7, .8, .7), mats["stone"])
    s.detail("FountainLowerTier", (0, .92, 5), (3.8, .18, 3.8), mats["stone"])
    s.detail("FountainUpperTier", (0, 1.64, 5), (2.65, .18, 2.65), mats["stone"])
    s.detail("FountainUpperWater", (0, 1.75, 5), (2.2, .04, 2.2), mats["blue"])
    s.detail("FountainFinial", (0, 2.05, 5), (.34, .58, .34), mats["ochre"])

    # Parked bus is visible beside, rather than across, the walking route.
    s.node("BusModel", properties='position = Vector3(-29, 0, 30)')
    s.box("Body", (0, 1.6, 0), (10, 2.5, 3.2), mats["blue"], "BusModel")
    s.box("Roof", (0, 2.95, 0), (10.2, .2, 3.4), mats["cream"], "BusModel")
    for x in [-3.5, -1.2, 1.2, 3.5]:
        s.box(f"Window{x}", (x, 2.15, -1.66), (1.8, 1.0, .1), mats["glass"], "BusModel", False)
    s.detail("Windshield", (0, 2.12, 1.63), (4.6, 1.08, .08), mats["glass"], "BusModel")
    s.detail("DestinationBoard", (0, 3.05, 1.67), (3.8, .3, .1), mats["wood"], "BusModel")
    s.label("Destination", "CAMPUS / HOME", (0, 3.06, 1.74), "BusModel", 3.141593)
    for side in [-1, 1]:
        s.detail(f"Headlight{side}", (side * 3.7, 1.25, 1.66), (.52, .34, .1), mats["ochre"], "BusModel")
        s.detail(f"TailLight{side}", (side * 3.7, 1.2, -1.66), (.36, .3, .1), mats["roof"], "BusModel")
    s.detail("PassengerDoor", (2.3, 1.65, -1.68), (1.05, 1.95, .08), mats["glass"], "BusModel")
    s.detail("PassengerStep", (2.3, .22, -1.98), (1.45, .38, .68), mats["mortar"], "BusModel")
    for x in [-3, 3]:
        for z in [-1.6, 1.6]:
            s.box(f"Wheel{x}_{z}", (x, .5, z), (1.1, 1, .25), mats["wood"], "BusModel", False)
    s.box("BusPole", (-29, 1.2, 21), (.15, 2.4, .15), mats["wood"])
    s.label("BusSign", "BUS / HOME", (-29, 2.8, 21))
    s.label("CampusSign", "MAPWA CAMPUS  >", (23, 2.5, 21))
    # A visible approach arch identifies the scene connection before the boundary.
    for z in [19.5, 28.5]:
        s.box(f"CampusArchPost{z}", (28, 2.5, z), (1.2, 5, 1.2), mats["stone"])
    s.box("CampusArchLintel", (28, 5.2, 24), (1.4, .6, 10.4), mats["cream"])
    s.label("CampusArchLabel", "CAMPUS", (27.2, 4.6, 24), yaw=-1.570796)
    s.label("StreetSign", "INTRAMUROS", (0, 2.8, 35))

    def target(name, position, label, action_id=None, text=None, has_seat=False, seat_offset=(0, 0, 0)):
        props = f'position = {vec(position)}\ndisplay_name = "{label}"'
        if action_id:
            props += f'\nscript = ExtResource("action")\naction_id = "{action_id}"'
        if text:
            props += f'\ninteraction_text = "{text}"'
        if has_seat:
            props += f'\nhas_seat = true\nseat_offset = {vec(seat_offset)}'
        s.node(name, properties=props, instance="marker")

    target("Bus", (-24, .1, 24), "Bus home / ₱20", "bus")
    target("WalkHome", (-19, .1, 35), "Walk home / Free", "walk_home")
    target("CampusRoad", (26, .1, 24), "Walk to campus / Free", "walk_campus")
    target("CathedralView", (0, .1, -3), "Look at the cathedral", text="The cathedral rises above the quiet plaza. You take a moment before the campus rush.")
    target("PlazaBench", (9, .1, 14.8), "Pause by the plaza bench", text="A patch of shade, an open plaza, and nowhere you need to rush. The campus can wait a little.", has_seat=True, seat_offset=(0, -.1, -1.8))
    target("WallView", (-36, 3.25, 3.6), "Look across Intramuros", text="From the old wall, the plaza and the road to campus stretch out below. You found this view by taking the long way around.")
    s.node("Spawn", "Marker3D", properties='position = Vector3(-24, 0.1, 24)')
    s.node("CampusSpawn", "Marker3D", properties='position = Vector3(24, 0.1, 24)')
    content = "[gd_scene format=3]\n\n" + EXTERNAL + "\n"
    content += "\n".join(s.resources) + "\n" + "\n".join(s.nodes)
    (SCENES / "intramuros_world.tscn").write_text(content, encoding="utf-8")


if __name__ == "__main__":
    build()
