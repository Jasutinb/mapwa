# Godot best practices: review for Mapwa

Reviewed on 2026-09-05 against the official [stable best-practices section](https://docs.godotengine.org/en/stable/tutorials/best_practices/index.html) and all 12 linked chapters. This is an analysis and proposed direction; it does not change gameplay or approve a ticket implementation.

Follow-up on 2026-09-06: the user authorized the small scene refactor. Student,
courtyard, lounge, props, and HUD are now saved scenes, with Inspector tuning,
typed input wiring, an explicit HUD mode signal, and a level spawn marker. The
review below is the original snapshot; its old code line references are historical.
See [the current editing guide](</C:/Users/My PC/PycharmProjects/mapwa/godot/README.md>)
for the implemented structure. Discovery regions and delivery automation remain
future work.

**Assessment at review time:** Mapwa's Godot app had working exploration; its next step was to make campus spaces, props, the student, and the HUD editable as reusable scenes. The immediate benefit was faster iteration on how the game feels and what players discover. A large framework was unnecessary for this courtyard.

## What the documentation recommends

The paragraphs below summarize official guidance. The later Mapwa recommendations are our interpretation of that guidance and the current code.

### 1. Treat the guidance as design tradeoffs

The introduction presents problem-driven recommendations with alternatives and tradeoffs. It emphasizes focused responsibilities and encapsulation, while acknowledging that Godot permits many project structures. This is guidance for choosing an appropriate solution, rather than a single architecture every game must adopt. [Introduction](https://docs.godotengine.org/en/stable/tutorials/best_practices/introduction_best_practices.html)

### 2. Think of a scene and its root script as a reusable object

Scenes declare node hierarchies, initial properties, and connections; scripts add behavior. A scene can be reused, instantiated, and inherited, so object-oriented principles apply to scene boundaries too. This conceptual model does not mean scenes and scripts are literally native engine classes internally. [Applying object-oriented principles](https://docs.godotengine.org/en/stable/tutorials/best_practices/what_are_godot_classes.html)

### 3. Keep scene dependencies explicit

Prefer scenes that work independently. When outside collaborators are necessary, a parent or owner can provide references, callables, and signal connections. Signals report events; methods or callables initiate behavior. An ancestor can mediate sibling relationships. Choose parenting according to lifetime: deleting a parent should reasonably delete its children. Required setup can be surfaced with editor configuration warnings. The example `Main`/`World`/`GUI` structure is a starting point, not a mandatory tree. [Scene organization](https://docs.godotengine.org/en/stable/tutorials/best_practices/scene_organization.html)

### 4. Use scenes for authored game objects

The chapter strongly favors scenes for game-specific concepts and scripts for reusable tools. It explains that large hierarchies built through script calls cost more to construct than serialized `PackedScene` instances. This is an initialization distinction; it does not establish that moving unchanged gameplay code into a scene improves its per-frame execution. Scripts and scenes normally work together. [Scenes versus scripts](https://docs.godotengine.org/en/stable/tutorials/best_practices/scenes_versus_scripts.html)

### 5. Give autoloads a narrow, justified purpose

Autoloads survive ordinary scene changes and provide global access. They are useful for broad systems that own their information, but global managers can spread state, resource allocation, and debugging responsibilities across the game. Alternatives include ordinary nodes, resources, and static helper functions. Autoloading does not enforce a singleton: additional instances can still exist. [Autoloads versus regular nodes](https://docs.godotengine.org/en/stable/tutorials/best_practices/autoloads_versus_regular_nodes.html)

### 6. Match the object type to its responsibilities

Nodes carry scene-tree capabilities and associated overhead. For data and supporting APIs, `RefCounted` offers reference-managed lifetime, while `Resource` adds serialization and Inspector integration. Plain `Object` is lighter but needs explicit lifetime management and care around invalid references. The chapter offers these as alternatives when node capabilities are unnecessary, not a reason to remove useful nodes indiscriminately. [Node alternatives](https://docs.godotengine.org/en/stable/tutorials/best_practices/node_alternatives.html)

### 7. Make collaborator contracts clear

Cache acquired node references or use exported references instead of repeatedly searching paths. Validate injected dependencies. Types, method checks, groups, and callables provide different forms of interface; group membership alone represents a project convention. Loaded resources are cached and may be shared: independent mutable instances require deliberate creation or duplication. Assertions are absent in release exports, so they cannot provide required release-time validation. [Godot interfaces](https://docs.godotengine.org/en/stable/tutorials/best_practices/godot_interfaces.html)

### 8. Respect lifecycle and update timing

Use physics callbacks for consistent movement updates, frame callbacks for work that needs frame timing, and timers for less frequent checks. Input callbacks avoid unnecessary repeated checks for discrete events. `_init()` handles tree-independent construction; exported scene values arrive afterward. Tree entry runs parent-first, while readiness runs child-first. `_notification()` exposes additional lifecycle events such as parenting and unparenting. [Godot notifications](https://docs.godotengine.org/en/stable/tutorials/best_practices/godot_notifications.html)

### 9. Choose data structures for actual access patterns

The chapter contrasts arrays for indexed/ordered operations, dictionaries for lookup by key, and objects for clearer contracts and behavior. **Caution:** this page explicitly carries an update warning for Godot 4.7 and contains older `Reference`/`NativeScript` terminology. Its blanket complexity and performance explanations should not be treated as current benchmark results. Use its general tradeoff discussion, then verify version-specific APIs and measure meaningful workloads. [Data preferences](https://docs.godotengine.org/en/stable/tutorials/best_practices/data_preferences.html)

### 10. Be deliberate about construction and loading

Set initial properties before adding nodes when feasible; tree-dependent properties are exceptions. `preload()` moves loading earlier but keeps dependencies associated with the script; runtime `load()` offers timing flexibility and can stall sensitive work. Small levels can load statically. Splitting content into reusable scenes does not require streaming: dynamic loading should answer an actual memory or performance need because it adds complexity. [Logic preferences](https://docs.godotengine.org/en/stable/tutorials/best_practices/logic_preferences.html)

### 11. Organize files around the things being authored

Keep related assets close to their scenes. Prefer `snake_case` files/directories and `PascalCase` node names; exact path casing matters in exported projects. Third-party tools generally belong under `addons/`, with reasonable exceptions for character-specific assets. An empty `.gdignore` excludes a folder from Godot importing and resource loading; it is not a pattern file like `.gitignore`. [Project organization](https://docs.godotengine.org/en/stable/tutorials/best_practices/project_organization.html)

### 12. Version source, not generated caches

For Godot 4.1+, ignore `.godot/` and generated `*.translation` files. Editor-generated version-control metadata can enforce LF line endings, avoiding Windows conversion churn. Git LFS can manage large binary assets and is easiest to arrange before adding them. The chapter explicitly distinguishes older Godot versions whose export presets could contain credentials. [Version control systems](https://docs.godotengine.org/en/stable/tutorials/best_practices/version_control_systems.html)

## What this meant for the Godot app at review time

These are project-specific judgments from the inspected files, not additional Godot rules.

### Preserve the useful foundations

- The campus already acts as a composition root: it creates input and student objects and assigns `player.controls` before inserting the student into the tree. Keep that explicit wiring. [campus.gd:20](</C:/Users/My PC/PycharmProjects/mapwa/godot/scripts/campus.gd:20>)
- Camera input uses a focused `camera_dragged` signal; movement runs in `_physics_process()`. Reading the current movement state there is appropriate for this controller. The event-callback guidance does not require moving character simulation into input events. [student.gd:54](</C:/Users/My PC/PycharmProjects/mapwa/godot/scripts/student.gd:54>), [student.gd:72](</C:/Users/My PC/PycharmProjects/mapwa/godot/scripts/student.gd:72>)
- The project remains small, uses GDScript and Compatibility rendering, and has no configured autoloads. Keep it simple while evaluating movement and exploration. [project.godot](</C:/Users/My PC/PycharmProjects/mapwa/godot/project.godot>)
- Existing project instructions require matching desktop/touch controls and checks. Carry that requirement through scene extraction. [exploration_input.gd](</C:/Users/My PC/PycharmProjects/mapwa/godot/scripts/exploration_input.gd>), [test_movement_touch.gd](</C:/Users/My PC/PycharmProjects/mapwa/godot/tests/test_movement_touch.gd>)

### Priorities before expanding campus content

| Priority | Current evidence | Proposed change and practical benefit |
| --- | --- | --- |
| First | The saved campus scene contains only a root and script. The script builds lighting, geometry, props, and HUD at runtime. [campus.tscn:1](</C:/Users/My PC/PycharmProjects/mapwa/godot/scenes/campus.tscn:1>), [campus.gd:14](</C:/Users/My PC/PycharmProjects/mapwa/godot/scripts/campus.gd:14>) | Extract `courtyard.tscn`, `lounge.tscn`, reusable props such as `bench.tscn`, and `exploration_hud.tscn`. This makes placement and layout visible and editable without changing coordinate code. |
| First | The student script constructs its collision, model, and camera hierarchy in `_ready()`. [student.gd:18](</C:/Users/My PC/PycharmProjects/mapwa/godot/scripts/student.gd:18>) | Create `student.tscn` with that authored hierarchy. Keep movement in its script. Expose a few meaningful movement/camera settings for feel tuning; avoid a configuration framework. |
| Next | Input collaborators are declared as generic `Control` despite using custom methods and signals. [student.gd:9](</C:/Users/My PC/PycharmProjects/mapwa/godot/scripts/student.gd:9>), [campus.gd:11](</C:/Users/My PC/PycharmProjects/mapwa/godot/scripts/campus.gd:11>) | Use a named or script-backed input type and validate required setup. This makes the actual contract visible and helps catch incompatible wiring. |
| Next | HUD instructions are refreshed through the control's `draw` signal. [campus.gd:56](</C:/Users/My PC/PycharmProjects/mapwa/godot/scripts/campus.gd:56>) | Emit an explicit `input_mode_changed` signal when the mode changes, and let the HUD update its instructions. Rendering should not be the event that represents a control-mode change. |
| As more spaces are added | Location text depends on hardcoded coordinate comparisons every frame. [campus.gd:177](</C:/Users/My PC/PycharmProjects/mapwa/godot/scripts/campus.gd:177>) | Place editable `Area3D` discovery/location regions and emit enter/exit events. This addresses authoring and map-change correctness; the existing three comparisons are not evidence of a performance problem. |
| Before a second level | Spawn coordinates belong to the reusable student script. [student.gd:7](</C:/Users/My PC/PycharmProjects/mapwa/godot/scripts/student.gd:7>) | Let the level provide a `Marker3D` spawn/respawn location. The same student can then work in another campus area without retaining this map's coordinates. |

One suitable direction is a small `Main` that wires a `World`, `Student`, input control, and HUD. Keep the student outside a replaceable level's lifetime if it must persist during transitions. The camera can remain inside the student while their lifetimes match. This is a proposed structure for Mapwa, not a demand for extra manager classes or a global event bus.

During scene extraction, preserve initialization order: a saved child runs `_ready()` before its parent. Moving input assignment into `Main._ready()` while `Student._ready()` still consumes that input would introduce a missing-dependency failure. Use explicit setup after wiring, or supply dependencies before adding the student to the tree. [Godot notifications](https://docs.godotengine.org/en/stable/tutorials/best_practices/godot_notifications.html)

Extract one scene at a time, preserve behavior, and run `./run-godot.ps1 -Check` after meaningful structural changes. Manually verify movement, camera obstruction, jumping onto the roof, and touch layout when the scene conversion is complete. This report itself does not claim those checks were run.

### Content and repository growth

When there is actual NPC or discovery content to author, consider custom resources for reusable definitions such as names, dialogue references, and discovery descriptions. Keep changing per-playthrough state in an explicitly owned session object. There is no immediate need to replace every small dictionary with a resource or to introduce an autoload solely to share constants.

As files accumulate, group the student scene/script/assets together, group campus sections and props together, and group HUD/input files together. Retain the existing test entry point. Migration should follow real scene extraction rather than a directory-only rewrite.

The root ignore file already excludes the Godot cache, local tools, and generated builds. No `.gitattributes` or `export_presets.cfg` was found in this audit. Add deliberate text-line-ending rules when preparing the Godot delivery workflow, and decide LFS usage before importing large models or textures. The export-preset absence is a deployment-readiness observation, not a best-practices violation. [.gitignore](</C:/Users/My PC/PycharmProjects/mapwa/.gitignore>)

The current CI/CD workflow still invokes the Python/Pygbag check and build scripts; it has no Godot import, test, or export stage. Godot release validation will need to be added as separate delivery work. Existing Python production checks do not establish that a Godot browser build is ready. [ci-cd.yml](</C:/Users/My PC/PycharmProjects/mapwa/.github/workflows/ci-cd.yml>)

## Scope and limits

This section of the documentation primarily addresses maintainable structure. It does not certify Mapwa's web performance, itch.io packaging, camera comfort, animation quality, or whether exploration is fun. Those need their own export checks, measurements, and playtests. The current direction should make those iterations easier: reusable scenes, explicit relationships, and a small static campus before adding more systems.

The `stable` documentation alias can advance independently of the project. The local executable reports `4.7.2.stable.official.ed1daf0bf` via `--version`; the project advertises a `4.4` feature baseline. That baseline does not prove compatibility with every intervening release. Pin the engine and matching export-template version in future CI, and check matching documentation before adopting version-specific APIs. [project.godot](</C:/Users/My PC/PycharmProjects/mapwa/godot/project.godot>)
