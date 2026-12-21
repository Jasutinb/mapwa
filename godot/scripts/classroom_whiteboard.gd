extends Node3D
## Reusable 3D classroom whiteboard prop with live SubViewport question rendering and focus camera.

const BOARD_WIDTH := 7.4
const BOARD_HEIGHT := 3.0
const DISPLAY_CENTER_Y := 0.12
const DISPLAY_Z := 0.045
const BOARD_CAMERA_FOV := 60.0
const CAMERA_GLIDE_SECONDS := 0.25

@export var default_heading := "CLASS WHITEBOARD"
@export var default_prompt := "Answer a question on the whiteboard."
@export var default_status := ""

@onready var board_display: MeshInstance3D = $BoardDisplay
@onready var board_viewport: SubViewport = $BoardViewport
@onready var surface: Control = $BoardViewport/WhiteboardSurface
@onready var board_camera: Camera3D = $BoardCamera

var _target_camera_transform := Transform3D.IDENTITY
var _camera_tween: Tween
var _focused := false
var _last_summary: Dictionary = {}

func _ready() -> void:
	_target_camera_transform = board_camera.transform
	board_camera.fov = BOARD_CAMERA_FOV
	var mat := StandardMaterial3D.new()
	var tex := board_viewport.get_texture()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.97, 0.97, 0.97, 1.0)
	mat.albedo_texture = tex
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	board_display.material_override = mat
	if surface.has_signal("surface_changed"):
		surface.surface_changed.connect(refresh_board_texture)
	apply_summary({
		"problem_prompt": default_prompt,
		"solved": false,
	})
	call_deferred("refresh_board_texture")

func refresh_board_texture() -> void:
	if not is_instance_valid(board_viewport):
		return
	if _focused:
		board_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	else:
		board_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE

func apply_summary(summary: Dictionary) -> void:
	if summary.is_empty():
		return
	_last_summary = summary.duplicate(true)
	var prompt_text := String(summary.get("problem_prompt", summary.get("prompt", default_prompt)))
	var solved := bool(summary.get("solved", false))
	if is_instance_valid(surface):
		surface.set_ambient(prompt_text, solved)
	refresh_board_texture()

func ambient_prompt_text() -> String:
	if is_instance_valid(surface):
		return surface.ambient_question.text
	return default_prompt

func is_ambient_solved() -> bool:
	return bool(_last_summary.get("solved", false))

func set_focused(is_focused: bool) -> void:
	_focused = is_focused
	if is_instance_valid(surface):
		surface.set_focused(is_focused)
	refresh_board_texture()

func focus_camera(from_camera: Camera3D, instant := false) -> void:
	if _camera_tween != null:
		_camera_tween.kill()
		_camera_tween = null
	var skip_glide := instant or from_camera == null or DisplayServer.get_name() == "headless"
	if skip_glide:
		board_camera.transform = _target_camera_transform
		board_camera.fov = BOARD_CAMERA_FOV
		board_camera.current = true
		return
	board_camera.global_transform = from_camera.global_transform
	board_camera.fov = from_camera.fov
	board_camera.current = true
	_camera_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_camera_tween.tween_property(board_camera, "transform", _target_camera_transform, CAMERA_GLIDE_SECONDS)
	_camera_tween.tween_property(board_camera, "fov", BOARD_CAMERA_FOV, CAMERA_GLIDE_SECONDS)

func release_camera(restore_camera: Camera3D) -> void:
	if _camera_tween != null:
		_camera_tween.kill()
		_camera_tween = null
	board_camera.transform = _target_camera_transform
	board_camera.fov = BOARD_CAMERA_FOV
	board_camera.current = false
	if is_instance_valid(restore_camera):
		restore_camera.current = true

func screen_point_to_surface(screen_pos: Vector2) -> Vector2:
	if not is_instance_valid(board_camera) or not is_instance_valid(board_viewport):
		return Vector2(-1.0, -1.0)
	var ray_origin := board_camera.project_ray_origin(screen_pos)
	var ray_dir := board_camera.project_ray_normal(screen_pos)
	var local_origin := to_local(ray_origin)
	var local_dir := global_transform.basis.inverse() * ray_dir
	if absf(local_dir.z) < 0.0001:
		return Vector2(-1.0, -1.0)
	var t := (DISPLAY_Z - local_origin.z) / local_dir.z
	if t <= 0.0:
		return Vector2(-1.0, -1.0)
	var hit := local_origin + local_dir * t
	var u := (hit.x + BOARD_WIDTH * 0.5) / BOARD_WIDTH
	var v := ((DISPLAY_CENTER_Y + BOARD_HEIGHT * 0.5) - hit.y) / BOARD_HEIGHT
	if u < 0.0 or u > 1.0 or v < 0.0 or v > 1.0:
		return Vector2(-1.0, -1.0)
	return Vector2(u * float(board_viewport.size.x), v * float(board_viewport.size.y))

func surface_point_to_screen(board_pos: Vector2) -> Vector2:
	if not is_instance_valid(board_camera) or not is_instance_valid(board_viewport):
		return Vector2(-1.0, -1.0)
	var u := board_pos.x / float(board_viewport.size.x)
	var v := board_pos.y / float(board_viewport.size.y)
	var local_x := u * BOARD_WIDTH - BOARD_WIDTH * 0.5
	var local_y := (DISPLAY_CENTER_Y + BOARD_HEIGHT * 0.5) - v * BOARD_HEIGHT
	return board_camera.unproject_position(to_global(Vector3(local_x, local_y, DISPLAY_Z)))

func choice_screen_center(index: int) -> Vector2:
	if not is_instance_valid(surface):
		return Vector2(-1.0, -1.0)
	var board_center: Vector2 = surface.choice_center(index)
	if board_center.x < 0.0:
		return Vector2(-1.0, -1.0)
	return surface_point_to_screen(board_center)
