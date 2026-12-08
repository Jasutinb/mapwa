# Campus visit milestone — draft 01

Status: reference-shaped playable blockout implemented (2026-09-07).
The user requested the milestone with saving progress paused, and asked to see
a draft of the real-world-inspired campus first. Notion ticket work stays paused.

## Revised site-plan implementation

The user subsequently supplied a campus site drawing and approved rebuilding
the campus around it. That drawing controls placement; the earlier generated
concept controls the cream walls, burgundy roofs, covered paths, and planting.
The drawing's on-screen orientation is preserved without assigning compass
directions that the reference does not establish.

| Reference position | Implemented blockout |
| --- | --- |
| Top, along Solana | South West, West, and North West Buildings |
| Left edge | Long South Building |
| Right, along San Francisco | Long North Building |
| Center | Barrel-roof gym immediately behind Main Building |
| Lower center | Research Building with its stepped/L-shaped footprint |
| Lower right | Round Chapel |
| Slanted lower boundary | Muralla edge with a playable entrance gap |

This first deliverable includes the full building footprint, covered side
passages, forecourt, Main Building lounge, and walkable roof access. The gate
and roof route are explicit gameplay adaptations. Most other buildings are
solid exterior shells; their interiors, exact heights, detailed facades, and
historical accuracy remain outside this blockout.

The original lounge is baked into a larger `main_building.tscn`, avoiding
nonuniform scale on physics bodies. Visual stair treads cover a smooth collision
slope so the player can walk up without jumping each step. The generator writes
editable authored scenes, not a runtime-generated campus.

Verification: 49 Godot gameplay checks and 5 launcher checks passed. Keyboard
movement covers the Muralla-to-forecourt route and both gym passages; touch
movement reaches Chapel walk. Tests also check roof access, collision, camera
retraction, NPC/spawn clearance, and blocked interaction through a wall.
Rendered overhead, oblique, and third-person PNGs are produced by
`tools/capture_campus.gd` into the ignored `build/` directory. Browser exports
and physical-phone performance have not been checked for this larger scene.

### Next visual and interaction pass

Review the blockout against the supplied drawing before adding architectural
detail. Remaining work includes refined entrances, railings, facade details,
additional landscaping, and visible sitting/paper-airplane actions. Existing
bench and airplane interactions still show text; they are not animated yet.
Saving remains paused, with no Notion or OpenSpec workflow introduced.

## Proposed playable visit

- Freely explore an Intramuros-inspired entrance, paved courtyard, shaded
  corridor, small student lounge, and rooftop lookout.
- Meet one student beside a bench. An optional conversation hints at a rooftop
  doodle; talking is never required to access the discovery.
- Inspect the lounge noticeboard, sit on a bench, and launch a paper airplane
  from a table. These are small optional interactions, without quest counters,
  stat rewards, or required completion order.
- Follow the side stairs to find a chalk doodle and a courtyard viewpoint.
- Keep any interaction state only for the current play session. Do not add
  saving, loading, persistence, or save migration to this milestone.

## Visual direction and fidelity

Use connected cream academic wings, repeated rectangular windows, red covered
walkways, paved spaces, and modest planting. Retain a central gymnasium mass as
a recognizable spatial anchor. Compress distances for the first playable area.
Buildings outside that area provide context without requiring full interiors.

Draft 01 is generated concept art, not a Godot screenshot or an accurate campus
survey. Exact building positions, facade details, ornament, signage, and the
rooftop route are proposed game adaptations. The concept's incidental gym
lettering/date is not verified historical information and should not be copied
as fact. The playable Godot art will use simpler geometry and materials.

## References consulted

- [Mapúa official fourth-floor accessibility layout](https://fs2.mapua.edu.ph/MapuaWebsite7/Campus/PWD%20MAPPING%20FOURTH%20FLOOR%20LAYOUT%20%28100223%29.pdf):
  connected wings and central gymnasium arrangement; a fourth-floor plan does
  not establish the ground-floor routes proposed here.
- [Inside Mapua1, Rafael Yrjosmiel Legaspi, 2019](https://commons.wikimedia.org/wiki/File:Inside_Mapua1.jpg):
  observed cream facades, repeated windows, red covered walkways, paving, and
  mature trees. Used as architectural reference, not as a game texture.
- [Mapúa University Viewbook 2023](https://www.mapua.edu.ph/storage/modular-frame-resources/JuIYebqD1LWfXnzWhsjYn4uW6zuttPC0FhZnmQi0.pdf):
  Intramuros campus context. These dated references do not establish every
  detail of the campus's current appearance.

## Implementation checks after draft review

Follow `unit-testing.md`. Test interaction range and obstruction, keyboard/touch
interaction parity, conversation dismissal and return to movement, repeatable
object actions, and discovery access without completing a conversation.
Recheck collision, stairs, camera clearance, and fall recovery in the new layout.
Use fresh scenarios and assert observable behavior. Verify the visible campus
and touch layout separately from headless checks.
