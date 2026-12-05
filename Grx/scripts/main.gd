extends Node
## Main controller for Grx — Hybrid 360° Real-World Living City Simulation:
## - WorldViewport (1280x720+ aspect-matched) renders 360° depth-layered panoramas with
##   day/night & weather shaders, pixel-textured 3D traffic, fine rain particles,
##   distinct NPCs, animated street scenery, and exact 0.0341 m/texel pixel-art sprites.
## - HudSubViewport (180p height, integer-scaled to display aspect: 320x180 @ 720p, 404x180 @ 2424x1080)
##   renders crisp integer-aligned UI, minimap, virtual analog joystick, interact prompt, and title screen.

enum TransitionStyle { FLASH, CROSSFADE }
enum MotionCueMode { UNIFORM_SPHERE, DEPTH_LAYERED }

@export_group("Camera Look")
@export_range(40.0, 100.0, 0.5) var camera_fov: float = 75.0:
	set(value):
		camera_fov = value
		_sync_camera_fov()
@export_range(0.1, 10.0, 0.1) var drag_sensitivity: float = 2.2
@export_range(1.0, 89.0, 0.5) var max_pitch_degrees: float = 60.0
@export_range(1.0, 40.0, 0.5) var look_smoothing: float = 14.0
@export_range(-180.0, 180.0, 1.0) var initial_yaw_degrees: float = 0.0
@export_range(-60.0, 60.0, 1.0) var initial_pitch_degrees: float = 0.0
@export var invert_drag_x: bool = false
@export var invert_drag_y: bool = false

@export_group("Pixel Art & Hybrid Shader")
## Optional retro world quantization (false = crisp 360° world with pixel-art characters, vehicles, & HUD).
@export var retro_world_quantize: bool = false:
	set(value):
		retro_world_quantize = value
		_sync_shader_params()
@export_range(2, 32, 1) var palette_levels: int = 5:
	set(value):
		palette_levels = value
		_sync_shader_params()
@export_range(0.0, 1.0, 0.01) var dither_strength: float = 0.45:
	set(value):
		dither_strength = value
		_sync_shader_params()

@export_group("Ground & Input")
@export var ground_y: float = -1.2:
	set(value):
		ground_y = value
		_sync_ground_y()
@export_range(1.0, 64.0, 0.5) var tap_max_distance_px: float = 12.0
@export_range(50, 1000, 10) var tap_max_duration_ms: int = 240
@export_range(30.0, 180.0, 5.0) var key_look_degrees_per_sec: float = 95.0

@export_group("Neighborhood & Transitions")
@export_range(1.0, 30.0, 0.5) var walkable_half_width_m: float = 3.2:
	set(value):
		walkable_half_width_m = value
		_sync_node_half_widths()
@export_range(0.1, 3.0, 0.05) var edge_trigger_margin_m: float = 0.5
@export_range(50.0, 2000.0, 10.0) var transition_total_ms: float = 300.0
@export_range(0.0, 500.0, 5.0) var pre_transition_hold_ms: float = 80.0
@export_range(1, 30, 1) var flash_hold_frames: int = 3
@export var transition_style: TransitionStyle = TransitionStyle.FLASH
@export var corridor_nodes: Array[PanoramaNode] = []
@export var starting_node_index: int = 1
@export var scenery_items: Array[PhotoTarget] = []:
	set(value):
		scenery_items = value
		if is_node_ready():
			_rebuild_scenery_sprites()
			_refresh_scenery_visibility()

@export_group("Depth-Layered Sphere & Follow Camera")
@export var motion_cue_mode: MotionCueMode = MotionCueMode.DEPTH_LAYERED:
	set(value):
		motion_cue_mode = value
		if is_node_ready():
			_apply_motion_cue_mode()
@export_range(0.5, 5.0, 0.1) var camera_height_offset: float = 1.5:
	set(value):
		camera_height_offset = value
		if is_node_ready():
			_update_camera_follow()
@export_range(1.0, 12.0, 0.1) var camera_distance_behind: float = 4.0:
	set(value):
		camera_distance_behind = value
		if is_node_ready():
			_update_camera_follow()
@export_range(5.0, 200.0, 1.0) var panorama_sphere_radius: float = 30.0:
	set(value):
		panorama_sphere_radius = value
		if is_node_ready():
			_sync_layer_radii()
@export_range(2.0, 30.0, 0.5) var near_layer_radius: float = 10.0:
	set(value):
		near_layer_radius = value
		if is_node_ready():
			_sync_layer_radii()
@export_range(5.0, 60.0, 0.5) var mid_layer_radius: float = 22.0:
	set(value):
		mid_layer_radius = value
		if is_node_ready():
			_sync_layer_radii()
@export_range(10.0, 200.0, 1.0) var far_layer_radius: float = 44.0:
	set(value):
		far_layer_radius = value
		if is_node_ready():
			_sync_layer_radii()
@export_range(50.0, 500.0, 5.0) var backstop_layer_radius: float = 100.0:
	set(value):
		backstop_layer_radius = value
		if is_node_ready():
			_sync_layer_radii()
@export_range(0.0, 0.2, 0.005) var depth_range_overlap: float = 0.03:
	set(value):
		depth_range_overlap = value
		if is_node_ready():
			_apply_node_visuals(_get_current_node())
@export var enable_backstop: bool = true:
	set(value):
		enable_backstop = value
		if is_node_ready():
			_apply_node_visuals(_get_current_node())

@export_group("Save & Title")
@export var save_path: String = "user://grx_save.json"
@export var reset_progress_on_start: bool = false
@export var autoload_on_start: bool = true
@export var show_title_on_start: bool = true
@export_range(250.0, 5000.0, 100.0) var node_banner_display_ms: float = 2200.0

@export_group("Detail Animation Polish")
@export_range(0.1, 10.0, 0.1) var target_idle_frame_seconds: float = 1.5
@export_range(0.5, 20.0, 0.5) var neon_flicker_interval_seconds: float = 4.0
@export_range(0.05, 1.0, 0.05) var neon_flicker_duration_seconds: float = 0.15
@export_range(0.1, 10.0, 0.1) var bush_sway_frame_seconds: float = 1.8
@export_range(0.1, 10.0, 0.1) var lamp_flicker_frame_seconds: float = 2.5
@export_range(0.5, 20.0, 0.5) var lamp_flicker_min_seconds: float = 2.0
@export_range(0.5, 20.0, 0.5) var lamp_flicker_max_seconds: float = 6.0
@export_range(0.0, 1.0, 0.05) var lamp_flicker_probability: float = 0.2

@onready var world_simulation: WorldSimulation = $WorldSimulation
@onready var sub_viewport: SubViewport = $SubViewport
@onready var hud_sub_viewport: SubViewport = $HudSubViewport
@onready var world_environment: WorldEnvironment = $SubViewport/WorldEnvironment
@onready var directional_light: DirectionalLight3D = $SubViewport/DirectionalLight3D
@onready var near_layer: MeshInstance3D = $SubViewport/NearLayer
@onready var mid_layer: MeshInstance3D = $SubViewport/MidLayer
@onready var far_layer: MeshInstance3D = $SubViewport/FarLayer
@onready var backstop_layer: MeshInstance3D = $SubViewport/BackstopLayer
@onready var look_camera: Camera3D = $SubViewport/LookCamera
@onready var character_sprite: Sprite3D = $SubViewport/CharacterSprite
@onready var world_scenery_root: Node3D = $SubViewport/WorldScenery
@onready var ambient_props_root: Node3D = $SubViewport/AmbientProps
@onready var exit_markers_root: Node3D = $SubViewport/ExitMarkers
@onready var traffic_manager: TrafficManager = $SubViewport/TrafficManager
@onready var npc_manager: NpcManager = $SubViewport/NpcManager
@onready var weather_particles: GPUParticles3D = $SubViewport/WeatherParticles

@onready var node_hud: Sprite2D = $HudSubViewport/NodeHud
@onready var sim_status_hud: Sprite2D = $HudSubViewport/SimStatusHud
@onready var minimap_hud: Sprite2D = $HudSubViewport/MinimapHud
@onready var move_pad_base: Sprite2D = $HudSubViewport/MovePadBase
@onready var move_pad_knob: Sprite2D = $HudSubViewport/MovePadKnob
@onready var interact_button: Sprite2D = $HudSubViewport/InteractButton
@onready var dialog_banner: Sprite2D = $HudSubViewport/DialogBanner
@onready var transition_rect: ColorRect = $HudSubViewport/TransitionRect
@onready var title_layer: Control = $HudSubViewport/TitleLayer
@onready var title_logo: Sprite2D = $HudSubViewport/TitleLayer/TitleLogo
@onready var title_play_button: Sprite2D = $HudSubViewport/TitleLayer/PlayButton
@onready var title_continue_button: Sprite2D = $HudSubViewport/TitleLayer/ContinueButton
@onready var title_new_game_button: Sprite2D = $HudSubViewport/TitleLayer/NewGameButton
@onready var title_confirm_row: Node2D = $HudSubViewport/TitleLayer/ConfirmRow
@onready var title_confirm_label: Sprite2D = $HudSubViewport/TitleLayer/ConfirmRow/ConfirmLabel
@onready var title_confirm_yes_button: Sprite2D = $HudSubViewport/TitleLayer/ConfirmRow/ConfirmYesButton
@onready var title_confirm_no_button: Sprite2D = $HudSubViewport/TitleLayer/ConfirmRow/ConfirmNoButton
@onready var viewport_display: TextureRect = $DisplayLayer/ViewportDisplay
@onready var hud_display: TextureRect = $DisplayLayer/HudDisplay

var _target_yaw: float = 0.0
var _target_pitch: float = 0.0
var _current_yaw: float = 0.0
var _current_pitch: float = 0.0

var _gesture_active: bool = false
var _gesture_is_drag: bool = false
var _gesture_is_touch: bool = false
var _gesture_touch_index: int = -1
var _gesture_start_pos: Vector2 = Vector2.ZERO
var _gesture_start_ms: int = 0
var _gesture_max_dist: float = 0.0

# Virtual analog joystick + interact input state (multi-touch isolated from camera look).
var _joystick_active: bool = false
var _joystick_is_touch: bool = false
var _joystick_touch_index: int = -1
var _joystick_vec: Vector2 = Vector2.ZERO
var _joystick_origin_hud: Vector2 = Vector2(26.0, 154.0)
const _MOVEPAD_SIZE_PX := 36
const _MOVEPAD_KNOB_SIZE_PX := 12
const _MOVEPAD_RADIUS_PX := 12.0

var _interact_pressed: bool = false
var _interact_touch_index: int = -1
var _active_interactable: Dictionary = {}
var _interact_label_cache: String = ""
var _held_keys: Dictionary = {}

var _nodes: Array[PanoramaNode] = []
var _node_index_by_id: Dictionary = {}
var _current_node_idx: int = 0
var _visited_node_ids: Array[String] = []
var _saved_restore_pos_xz: Vector2 = Vector2.INF
var _saved_restore_yaw_deg: float = NAN

var _transition_active: bool = false
var _transition_elapsed: float = 0.0
var _transition_phase: int = 0
var _transition_dir: int = 1
var _transition_target_node_idx: int = -1
var _transition_pending_exit: NodeExit = null
var _transition_reset_spawn: bool = false
var _transition_force_flash: bool = false
var _transition_frames: int = 0
var _prev_snapshot_tex: ImageTexture
var _title_confirm_active: bool = false
var _title_pressed_button: String = ""

var _scenery_entries: Array[Dictionary] = []
var _ambient_prop_entries: Array[Dictionary] = []
var _exit_marker_entries: Array[Dictionary] = []
var _anim_rng := RandomNumberGenerator.new()
var _node_banner_remaining_s: float = 0.0
var _dialog_remaining_s: float = 0.0
var _node_hud_text_current: String = ""
var _sim_hud_text_current: String = ""
var _sim_hud_refresh_timer: float = 0.0
var _minimap_refresh_timer: float = 0.0
var _quantize_mat_cache: ShaderMaterial


func _ready() -> void:
	sub_viewport.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	sub_viewport.msaa_3d = Viewport.MSAA_DISABLED
	sub_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS

	hud_sub_viewport.transparent_bg = true
	hud_sub_viewport.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	hud_sub_viewport.msaa_3d = Viewport.MSAA_DISABLED
	hud_sub_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS

	_sync_integer_viewports()

	viewport_display.texture = sub_viewport.get_texture()
	viewport_display.stretch_mode = TextureRect.STRETCH_SCALE
	viewport_display.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_quantize_mat_cache = viewport_display.material as ShaderMaterial

	hud_display.texture = hud_sub_viewport.get_texture()
	hud_display.stretch_mode = TextureRect.STRETCH_SCALE
	hud_display.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	look_camera.rotation_order = EULER_ORDER_YXZ
	_sync_camera_fov()
	_sync_ground_y()
	if character_sprite != null and character_sprite.has_method("configure_viewport_context"):
		character_sprite.configure_viewport_context(look_camera, sub_viewport, 180.0)

	var max_pitch_rad := deg_to_rad(max_pitch_degrees)
	_target_yaw = deg_to_rad(initial_yaw_degrees)
	_target_pitch = clampf(deg_to_rad(initial_pitch_degrees), -max_pitch_rad, max_pitch_rad)
	_current_yaw = _target_yaw
	_current_pitch = _target_pitch
	_apply_camera_rotation()
	_sync_shader_params()
	_setup_corridor_nodes()
	_setup_exploration_state()
	_setup_title_screen()
	_apply_motion_cue_mode()
	_set_transition_overlay(0, null)

	if character_sprite != null:
		if character_sprite.has_signal("edge_crossed"):
			character_sprite.edge_crossed.connect(_on_character_edge_crossed)
		if character_sprite.has_signal("exit_triggered"):
			character_sprite.exit_triggered.connect(_on_character_exit_triggered)


func _sync_integer_viewports() -> void:
	var rect_size := Vector2(get_viewport().get_visible_rect().size)
	if viewport_display != null and viewport_display.size.x > 0.0 and viewport_display.size.y > 0.0:
		rect_size = viewport_display.size
	if rect_size.x <= 0.0 or rect_size.y <= 0.0:
		rect_size = Vector2(1280.0, 720.0)

	# Lock virtual HUD height to ~180p and pick an exact integer pixel divisor
	# (e.g. 720p => 4x4 => 320x180; 2424x1080 Android => 6x6 => 404x180 with zero crop).
	var int_scale := maxi(1, roundi(rect_size.y / 180.0))
	var hud_w := maxi(160, roundi(rect_size.x / float(int_scale)))
	var hud_h := maxi(90, roundi(rect_size.y / float(int_scale)))
	if hud_sub_viewport != null and hud_sub_viewport.size != Vector2i(hud_w, hud_h):
		hud_sub_viewport.size = Vector2i(hud_w, hud_h)

	var world_w := clampi(hud_w * 4, 640, 2048)
	var world_h := clampi(hud_h * 4, 360, 1152)
	if sub_viewport != null and sub_viewport.size != Vector2i(world_w, world_h):
		sub_viewport.size = Vector2i(world_w, world_h)
		if character_sprite != null and character_sprite.has_method("configure_viewport_context"):
			character_sprite.configure_viewport_context(look_camera, sub_viewport, float(hud_h))


func _process(delta: float) -> void:
	_process_hud_timers(delta)
	_process_detail_animations(delta)
	if _dialog_remaining_s > 0.0:
		_dialog_remaining_s = maxf(_dialog_remaining_s - delta, 0.0)
		if is_zero_approx(_dialog_remaining_s) and dialog_banner != null:
			dialog_banner.visible = false

	if not is_title_visible():
		_step_world_simulation(delta)

	if _transition_active:
		_process_transition(delta)
		return

	if not is_title_visible():
		_process_movement_and_look_inputs(delta)
		_update_interactable_prompt()

	var target_fov := clampf(camera_fov, 15.0, 100.0)
	if look_camera != null and not is_equal_approx(look_camera.fov, target_fov):
		look_camera.fov = lerpf(look_camera.fov, target_fov, clampf(delta * 12.0, 0.0, 1.0))

	var weight := 1.0 - exp(-look_smoothing * delta)
	_current_yaw = lerpf(_current_yaw, _target_yaw, weight)
	_current_pitch = lerpf(_current_pitch, _target_pitch, weight)
	_apply_camera_rotation()
	_update_camera_follow()


func _is_key_down(code: Key) -> bool:
	return bool(_held_keys.get(code, false)) or Input.is_key_pressed(code)


func _process_movement_and_look_inputs(delta: float) -> void:
	# Optional keyboard look rotation (Q/J left, R/L right) for emulator convenience
	var yaw_dir := 0.0
	if _is_key_down(KEY_Q) or _is_key_down(KEY_J):
		yaw_dir += 1.0
	if _is_key_down(KEY_R) or _is_key_down(KEY_L):
		yaw_dir -= 1.0
	if not is_zero_approx(yaw_dir):
		_target_yaw += deg_to_rad(key_look_degrees_per_sec) * yaw_dir * delta

	# Combine keyboard WASD/Arrows + virtual analog joystick
	var kb := Vector2.ZERO
	if _is_key_down(KEY_A) or _is_key_down(KEY_LEFT):
		kb.x -= 1.0
	if _is_key_down(KEY_D) or _is_key_down(KEY_RIGHT):
		kb.x += 1.0
	if _is_key_down(KEY_W) or _is_key_down(KEY_UP):
		kb.y -= 1.0
	if _is_key_down(KEY_S) or _is_key_down(KEY_DOWN):
		kb.y += 1.0

	var input_vec := _joystick_vec + kb
	if input_vec.length() > 1.0:
		input_vec = input_vec.normalized()

	if character_sprite == null:
		return

	if input_vec.length() > 0.12:
		var fwd := Vector2(0.0, -1.0)
		var right := Vector2(1.0, 0.0)
		if look_camera != null:
			var b := look_camera.global_transform.basis
			var f3 := -b.z
			var r3 := b.x
			var f2 := Vector2(f3.x, f3.z)
			var r2 := Vector2(r3.x, r3.z)
			if f2.length() > 0.01:
				fwd = f2.normalized()
			if r2.length() > 0.01:
				right = r2.normalized()
		var world_dir_xz := right * input_vec.x + fwd * (-input_vec.y)
		var cur_node := _get_current_node()
		if cur_node != null and not cur_node.exits.is_empty():
			var combined_obs := _gather_current_obstacles(cur_node)
			character_sprite.configure_node_navigation(cur_node.walkable_bounds_xz, combined_obs, cur_node.exits)
		var has_fwd := _current_node_idx + 1 < _nodes.size()
		var has_back := _current_node_idx - 1 >= 0
		character_sprite.set_continuous_move_direction(world_dir_xz, ground_y, _get_active_half_width_m(), edge_trigger_margin_m, has_fwd, has_back)
	elif character_sprite.has_method("is_continuous_moving") and character_sprite.is_continuous_moving():
		character_sprite.set_continuous_move_direction(Vector2.ZERO, ground_y)


func _gather_current_obstacles(node: PanoramaNode) -> Array[Rect2]:
	var combined: Array[Rect2] = []
	if node != null:
		for r in node.obstacle_boxes_xz:
			combined.append(r)
	if traffic_manager != null:
		for vb in traffic_manager.get_active_vehicle_boxes_xz():
			combined.append(vb)
	return combined


func _step_world_simulation(delta: float) -> void:
	if world_simulation == null:
		return
	world_simulation.step_simulation(delta)
	var cur_node := _get_current_node()
	var is_indoor := cur_node != null and cur_node.is_indoor
	var is_night := world_simulation.is_night()
	var is_rain := (world_simulation.current_weather == WorldSimulation.Weather.RAIN)

	for layer in [near_layer, mid_layer, far_layer, backstop_layer]:
		world_simulation.apply_to_sphere_material(_layer_material(layer), is_indoor)

	if directional_light != null:
		var sun_angle := (world_simulation.time_of_day_hours - 6.0) / 12.0 * PI
		directional_light.rotation = Vector3(-clampf(sin(sun_angle), 0.15, 1.3), -0.45, 0.0)
		directional_light.light_color = world_simulation.sun_tint
		directional_light.light_energy = 0.85 if is_indoor else clampf(world_simulation.ambient_brightness * 1.15, 0.25, 1.2)

	if world_environment != null and world_environment.environment != null:
		world_environment.environment.ambient_light_color = world_simulation.sun_tint
		world_environment.environment.ambient_light_energy = 0.85 if is_indoor else clampf(world_simulation.ambient_brightness * 0.9, 0.3, 0.95)

	world_simulation.update_weather_particles(weather_particles, look_camera, is_indoor)

	var sprite_mod := world_simulation.get_sprite_ambient_modulate(is_indoor)
	if character_sprite != null:
		character_sprite.modulate = sprite_mod
	for entry in _scenery_entries:
		(entry["sprite"] as Sprite3D).modulate = sprite_mod
	for prop in _ambient_prop_entries:
		(prop["sprite"] as Sprite3D).modulate = sprite_mod

	if traffic_manager != null:
		traffic_manager.step_traffic(delta, character_sprite.position, is_night, is_rain)
		if cur_node != null and character_sprite != null and character_sprite.has_method("update_dynamic_obstacles"):
			character_sprite.update_dynamic_obstacles(_gather_current_obstacles(cur_node))

	if npc_manager != null:
		npc_manager.step_npcs(delta, world_simulation.time_of_day_hours, is_rain, traffic_manager, sprite_mod)

	_sim_hud_refresh_timer += delta
	if _sim_hud_refresh_timer >= 0.4:
		_sim_hud_refresh_timer = 0.0
		_update_sim_status_hud()
		_update_node_hud()
	_minimap_refresh_timer += delta
	if _minimap_refresh_timer >= 0.25:
		_minimap_refresh_timer = 0.0
		_update_minimap_hud()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var kev := event as InputEventKey
		if kev.keycode != KEY_NONE:
			_held_keys[kev.keycode] = kev.pressed
		if is_title_visible():
			if kev.pressed and not kev.echo and (kev.keycode == KEY_ENTER or kev.keycode == KEY_SPACE):
				_on_title_button_activated("play")
			return
		if kev.pressed and not kev.echo and not _transition_active:
			if kev.keycode == KEY_E or kev.keycode == KEY_SPACE or kev.keycode == KEY_ENTER:
				_trigger_active_interactable()
		return

	if is_title_visible():
		_reset_active_inputs()
		_handle_title_input(event)
		return
	if _transition_active or (character_sprite != null and character_sprite.state == character_sprite.State.TRANSITIONING):
		_reset_active_inputs()
		return

	if event is InputEventScreenTouch:
		var te := event as InputEventScreenTouch
		if te.pressed:
			if not _joystick_active and _is_point_in_movepad_capture(te.position):
				_begin_joystick(te.position, true, te.index)
			elif _interact_touch_index == -1 and get_interact_hit_rect_screen().has_point(te.position):
				_interact_pressed = true
				_interact_touch_index = te.index
			elif not _gesture_active:
				_begin_gesture(te.position, true, te.index)
		else:
			if _joystick_active and _joystick_is_touch and te.index == _joystick_touch_index:
				_end_joystick()
			elif _interact_pressed and te.index == _interact_touch_index:
				var inside := get_interact_hit_rect_screen().has_point(te.position)
				_interact_pressed = false
				_interact_touch_index = -1
				if inside:
					_trigger_active_interactable()
			elif _gesture_active and _gesture_is_touch and te.index == _gesture_touch_index:
				_end_gesture(te.position)
	elif event is InputEventScreenDrag:
		var de := event as InputEventScreenDrag
		if _joystick_active and _joystick_is_touch and de.index == _joystick_touch_index:
			_update_joystick(de.position)
		elif not _gesture_active and not _joystick_active and not _is_point_in_movepad_capture(de.position):
			_begin_gesture(de.position, true, de.index)
		elif _gesture_active and _gesture_is_touch and de.index == _gesture_touch_index:
			_update_gesture_motion(de.position, de.relative)
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.device != InputEvent.DEVICE_ID_EMULATION and mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				if not _joystick_active and _is_point_in_movepad_capture(mb.position):
					_begin_joystick(mb.position, false, -1)
				elif not _interact_pressed and get_interact_hit_rect_screen().has_point(mb.position):
					_interact_pressed = true
					_interact_touch_index = -2
				elif not _gesture_active:
					_begin_gesture(mb.position, false, -1)
			else:
				if _joystick_active and not _joystick_is_touch:
					_end_joystick()
				elif _interact_pressed and _interact_touch_index == -2:
					var inside_m := get_interact_hit_rect_screen().has_point(mb.position)
					_interact_pressed = false
					_interact_touch_index = -1
					if inside_m:
						_trigger_active_interactable()
				elif _gesture_active and not _gesture_is_touch:
					_end_gesture(mb.position)
	elif event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if mm.device != InputEvent.DEVICE_ID_EMULATION and (mm.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
			if _joystick_active and not _joystick_is_touch:
				_update_joystick(mm.position)
			elif _gesture_active and not _gesture_is_touch:
				_update_gesture_motion(mm.position, mm.relative)


func _reset_active_inputs() -> void:
	_gesture_active = false
	_gesture_is_drag = false
	_gesture_touch_index = -1
	_interact_pressed = false
	_interact_touch_index = -1
	_end_joystick()


func _get_effective_tap_max_dist_px() -> float:
	var h := get_viewport().get_visible_rect().size.y if get_viewport() != null else 720.0
	return maxf(tap_max_distance_px, h * 0.022)


func _is_point_in_movepad_capture(screen_pos: Vector2) -> bool:
	return get_movepad_hit_rect_screen().has_point(screen_pos)


func _begin_joystick(screen_pos: Vector2, is_touch: bool, touch_idx: int) -> void:
	_joystick_active = true
	_joystick_is_touch = is_touch
	_joystick_touch_index = touch_idx
	_update_joystick(screen_pos)


func _update_joystick(screen_pos: Vector2) -> void:
	var hud_pos := _screen_to_hud_pos(screen_pos)
	var center := _joystick_origin_hud
	var delta_v := hud_pos - center
	var len_v := delta_v.length()
	if len_v > _MOVEPAD_RADIUS_PX and len_v > 0.001:
		delta_v = (delta_v / len_v) * _MOVEPAD_RADIUS_PX
	_joystick_vec = delta_v / _MOVEPAD_RADIUS_PX
	_sync_movepad_knob_position()


func _end_joystick() -> void:
	_joystick_active = false
	_joystick_touch_index = -1
	_joystick_vec = Vector2.ZERO
	_sync_movepad_knob_position()


func _sync_movepad_knob_position() -> void:
	if move_pad_knob == null:
		return
	var offset_px := _joystick_vec * _MOVEPAD_RADIUS_PX
	var half_k := float(_MOVEPAD_KNOB_SIZE_PX) * 0.5
	move_pad_knob.position = Vector2(
		floorf(_joystick_origin_hud.x + offset_px.x - half_k),
		floorf(_joystick_origin_hud.y + offset_px.y - half_k)
	)


func _begin_gesture(pos: Vector2, is_touch: bool, touch_index: int) -> void:
	_gesture_active = true
	_gesture_is_drag = false
	_gesture_is_touch = is_touch
	_gesture_touch_index = touch_index
	_gesture_start_pos = pos
	_gesture_start_ms = Time.get_ticks_msec()
	_gesture_max_dist = 0.0


func _update_gesture_motion(pos: Vector2, relative_px: Vector2) -> void:
	_gesture_max_dist = maxf(_gesture_max_dist, pos.distance_to(_gesture_start_pos))
	if not _gesture_is_drag:
		var elapsed_ms := Time.get_ticks_msec() - _gesture_start_ms
		if _gesture_max_dist > _get_effective_tap_max_dist_px() or elapsed_ms > tap_max_duration_ms:
			_gesture_is_drag = true
	if _gesture_is_drag:
		_apply_look_drag(relative_px)


func _end_gesture(pos: Vector2) -> void:
	_gesture_max_dist = maxf(_gesture_max_dist, pos.distance_to(_gesture_start_pos))
	var elapsed_ms := Time.get_ticks_msec() - _gesture_start_ms
	var was_tap := (
		not _gesture_is_drag
		and elapsed_ms <= tap_max_duration_ms
		and _gesture_max_dist <= _get_effective_tap_max_dist_px()
	)
	_gesture_active = false
	_gesture_is_drag = false
	_gesture_touch_index = -1
	if was_tap:
		_handle_world_tap_at_screen_pos(pos)


func _handle_world_tap_at_screen_pos(screen_pos: Vector2) -> void:
	var sv_pos := _screen_to_subviewport_pos(screen_pos)
	var ray_origin := look_camera.project_ray_origin(sv_pos)
	var ray_dir := look_camera.project_ray_normal(sv_pos)

	if npc_manager != null:
		var speech := npc_manager.try_interact_at_world_ray(ray_origin, ray_dir)
		if not speech.is_empty():
			_show_dialog_banner(speech, 3.5)
			return

	for em in _exit_marker_entries:
		var sp: Sprite3D = em["sprite"]
		var ex: NodeExit = em["exit"]
		if not sp.visible:
			continue
		var center := sp.global_position
		var to_c := center - ray_origin
		var proj := to_c.dot(ray_dir)
		if proj > 0.2 and proj < 14.0:
			var perp := (ray_origin + ray_dir * proj - center).length()
			if perp < 0.85:
				_try_command_walk_world_point(ex.trigger_position_local)
				return

	_try_command_walk_at_screen_pos(screen_pos)


func _try_command_walk_at_screen_pos(screen_pos: Vector2) -> bool:
	if _transition_active or character_sprite.state == character_sprite.State.TRANSITIONING:
		return false
	var sv_pos := _screen_to_subviewport_pos(screen_pos)
	var ray_origin := look_camera.project_ray_origin(sv_pos)
	var ray_dir := look_camera.project_ray_normal(sv_pos)
	if ray_dir.y >= -0.001:
		return false
	var ground_plane := Plane(Vector3.UP, ground_y)
	var hit: Variant = ground_plane.intersects_ray(ray_origin, ray_dir)
	if hit == null:
		return false
	return _try_command_walk_world_point(hit as Vector3)


func _try_command_walk_world_point(target_point: Vector3) -> bool:
	var cur_node := _get_current_node()
	if cur_node != null and not cur_node.exits.is_empty():
		var combined_obs := _gather_current_obstacles(cur_node)
		character_sprite.configure_node_navigation(cur_node.walkable_bounds_xz, combined_obs, cur_node.exits)
		character_sprite.set_walk_target(target_point, ground_y, _get_active_half_width_m(), edge_trigger_margin_m, true, true)
		return true

	target_point.z = character_sprite.position.z
	var half_w := _get_active_half_width_m()
	var has_fwd := _current_node_idx + 1 < _nodes.size()
	var has_back := _current_node_idx - 1 >= 0
	character_sprite.set_walk_target(target_point, ground_y, half_w, edge_trigger_margin_m, has_fwd, has_back)
	return true


func _screen_to_hud_pos(screen_pos: Vector2) -> Vector2:
	var m := _get_viewport_screen_metrics()
	var scale_vec: Vector2 = m["scale_vec"]
	return (screen_pos - Vector2(m["origin"]) + Vector2(m["crop"])) / scale_vec


func _screen_to_subviewport_pos(screen_pos: Vector2) -> Vector2:
	if viewport_display == null or sub_viewport == null:
		return Vector2.ZERO
	var rect_size := viewport_display.size
	var vp_size := Vector2(sub_viewport.size)
	if rect_size.x <= 0.0 or rect_size.y <= 0.0:
		return vp_size * 0.5
	if viewport_display.stretch_mode == TextureRect.STRETCH_SCALE:
		return (screen_pos - viewport_display.global_position) * (vp_size / rect_size)
	var scale_factor := maxf(rect_size.x / vp_size.x, rect_size.y / vp_size.y)
	var crop_offset := (vp_size * scale_factor - rect_size) * 0.5
	return (screen_pos - viewport_display.global_position + crop_offset) / scale_factor


func _apply_look_drag(relative_px: Vector2) -> void:
	var vp_height := maxf(get_viewport().get_visible_rect().size.y, 1.0)
	var norm_delta := relative_px / vp_height
	var sign_x := -1.0 if invert_drag_x else 1.0
	var sign_y := -1.0 if invert_drag_y else 1.0

	_target_yaw += norm_delta.x * drag_sensitivity * sign_x
	var max_pitch_rad := deg_to_rad(max_pitch_degrees)
	_target_pitch = clampf(
		_target_pitch + norm_delta.y * drag_sensitivity * sign_y,
		-max_pitch_rad,
		max_pitch_rad
	)


func _apply_camera_rotation() -> void:
	look_camera.rotation = Vector3(_current_pitch, _current_yaw, 0.0)


func _sync_camera_fov() -> void:
	if not is_node_ready():
		return
	look_camera.fov = camera_fov
	if character_sprite != null and character_sprite.has_method("refresh_bob_scale"):
		character_sprite.refresh_bob_scale()


func _sync_ground_y() -> void:
	if not is_node_ready() or character_sprite == null:
		return
	character_sprite.position.y = ground_y
	_update_camera_follow()


func _get_active_half_width_m() -> float:
	var cur_node := _get_current_node()
	if cur_node != null:
		return cur_node.walkable_half_width_m
	return walkable_half_width_m


func _sync_node_half_widths() -> void:
	for n in _nodes:
		n.walkable_half_width_m = walkable_half_width_m


static func compute_yaw_offset_degrees(from_node: PanoramaNode, to_node: PanoramaNode) -> float:
	if from_node == null or to_node == null:
		return 0.0
	return wrapf(to_node.capture_heading_degrees - from_node.capture_heading_degrees, -180.0, 180.0)


func _setup_corridor_nodes() -> void:
	_nodes.clear()
	_node_index_by_id.clear()
	for node in corridor_nodes:
		if node != null:
			_nodes.append(node)

	for i in range(_nodes.size()):
		var n := _nodes[i]
		if n.node_id.is_empty():
			n.node_id = "node_%03d" % i
		if n.display_name.is_empty():
			n.display_name = n.node_id
		_node_index_by_id[n.node_id] = i
		n.exit_back_texture = _nodes[i - 1].panorama_texture if i > 0 else null
		n.exit_forward_texture = _nodes[i + 1].panorama_texture if i + 1 < _nodes.size() else null

	if _nodes.is_empty():
		_current_node_idx = 0
		return

	_current_node_idx = clampi(starting_node_index, 0, _nodes.size() - 1)
	var start_node := _get_current_node()
	if start_node != null:
		_mark_node_visited(start_node.node_id)
		_apply_node_visuals(start_node)


func _mark_node_visited(node_id: String) -> void:
	if not node_id.is_empty() and node_id not in _visited_node_ids:
		_visited_node_ids.append(node_id)


func _get_current_node() -> PanoramaNode:
	if _current_node_idx >= 0 and _current_node_idx < _nodes.size():
		return _nodes[_current_node_idx]
	return null


func _layer_material(layer: MeshInstance3D) -> ShaderMaterial:
	if layer == null:
		return null
	var mat := layer.material_override as ShaderMaterial
	if mat == null:
		mat = layer.get_surface_override_material(0) as ShaderMaterial
	if mat == null and layer.mesh != null:
		mat = layer.mesh.surface_get_material(0) as ShaderMaterial
	return mat


func _apply_node_visuals(node: PanoramaNode) -> void:
	if node == null or not is_node_ready():
		return
	var use_depth := (motion_cue_mode == MotionCueMode.DEPTH_LAYERED) and (node.depth_map != null)
	var use_emissive := (node.emissive_mask != null)

	for layer in [near_layer, mid_layer, far_layer, backstop_layer]:
		var mat := _layer_material(layer)
		if mat != null:
			mat.set_shader_parameter("panorama_tex", node.panorama_texture)
			mat.set_shader_parameter("depth_map", node.depth_map)
			mat.set_shader_parameter("emissive_mask", node.emissive_mask)
			mat.set_shader_parameter("use_emissive", use_emissive)

	if use_depth:
		var overlap := maxf(depth_range_overlap, 0.0)
		var near_top := clampf(node.near_max_depth + overlap, 0.0, 1.0)
		var mid_bot := clampf(node.near_max_depth - overlap, 0.0, 1.0)
		var mid_top := clampf(node.mid_max_depth + overlap, 0.0, 1.0)
		var far_bot := clampf(node.mid_max_depth - overlap, 0.0, 1.0)

		if near_layer != null:
			near_layer.visible = true
			var m_near := _layer_material(near_layer)
			if m_near != null:
				m_near.set_shader_parameter("use_depth", true)
				m_near.set_shader_parameter("depth_min", 0.0)
				m_near.set_shader_parameter("depth_max", near_top)
				m_near.set_shader_parameter("inclusive_max", false)
		if mid_layer != null:
			mid_layer.visible = true
			var m_mid := _layer_material(mid_layer)
			if m_mid != null:
				m_mid.set_shader_parameter("use_depth", true)
				m_mid.set_shader_parameter("depth_min", mid_bot)
				m_mid.set_shader_parameter("depth_max", mid_top)
				m_mid.set_shader_parameter("inclusive_max", false)
		if far_layer != null:
			far_layer.visible = true
			var m_far := _layer_material(far_layer)
			if m_far != null:
				m_far.set_shader_parameter("use_depth", true)
				m_far.set_shader_parameter("depth_min", far_bot)
				m_far.set_shader_parameter("depth_max", 2.0)
				m_far.set_shader_parameter("inclusive_max", true)
		if backstop_layer != null:
			backstop_layer.visible = enable_backstop
			var m_back := _layer_material(backstop_layer)
			if m_back != null:
				m_back.render_priority = -1
				m_back.set_shader_parameter("use_depth", false)
	else:
		if near_layer != null:
			near_layer.visible = false
		if mid_layer != null:
			mid_layer.visible = false
		if backstop_layer != null:
			backstop_layer.visible = false
		if far_layer != null:
			far_layer.visible = true
			var m_fallback := _layer_material(far_layer)
			if m_fallback != null:
				m_fallback.set_shader_parameter("use_depth", false)

	if traffic_manager != null:
		traffic_manager.set_active_node(node)
	if character_sprite != null and not node.exits.is_empty():
		character_sprite.configure_node_navigation(node.walkable_bounds_xz, _gather_current_obstacles(node), node.exits)
	if npc_manager != null and world_simulation != null:
		npc_manager.set_active_node(node, world_simulation.get_sprite_ambient_modulate(node.is_indoor))
	if world_simulation != null and weather_particles != null:
		world_simulation.update_weather_particles(weather_particles, look_camera, node.is_indoor)

	_sync_layer_radii()
	_rebuild_exit_markers()
	_refresh_scenery_visibility()
	_refresh_ambient_props_visibility()
	_update_node_hud()
	_update_sim_status_hud()
	_update_minimap_hud()


func _on_character_edge_crossed(direction: int) -> void:
	if _transition_active:
		return
	var next_idx := _current_node_idx + direction
	if next_idx < 0 or next_idx >= _nodes.size():
		return
	_begin_node_transition(next_idx, direction, null)


func _on_character_exit_triggered(exit_res: NodeExit) -> void:
	if _transition_active or exit_res == null:
		return
	if not _node_index_by_id.has(exit_res.target_node_id):
		return
	var target_idx := int(_node_index_by_id[exit_res.target_node_id])
	if exit_res.requires_walk_signal and traffic_manager != null and not traffic_manager.is_pedestrian_walk_green(exit_res.exit_type):
		_show_dialog_banner("Crosswalk Caution: Wait for WALK!", 2.2)
	_begin_node_transition(target_idx, 1, exit_res)


func _begin_node_transition(target_idx: int, direction: int, exit_res: NodeExit) -> void:
	_transition_active = true
	_transition_elapsed = 0.0
	_transition_phase = 0
	_transition_dir = direction
	_transition_target_node_idx = target_idx
	_transition_pending_exit = exit_res
	_transition_reset_spawn = false
	_transition_force_flash = false
	_transition_frames = 0
	_prev_snapshot_tex = null
	_reset_active_inputs()
	character_sprite.visible = true
	_set_transition_overlay(0, null)


func _process_transition(delta: float) -> void:
	_transition_elapsed += delta
	var total_s := maxf(transition_total_ms, 50.0) / 1000.0
	var pre_hold_s := clampf(pre_transition_hold_ms / 1000.0, 0.0, total_s * 0.8)

	if _transition_force_flash or transition_style == TransitionStyle.FLASH:
		if _transition_phase == 0:
			if _transition_elapsed >= pre_hold_s:
				_transition_phase = 1
				_transition_frames = 0
				character_sprite.visible = false
				_set_transition_overlay(1, null)
				_perform_node_swap()
				character_sprite.prepare_idle_pose_hidden()
		elif _transition_phase == 1:
			_transition_frames += 1
			if _transition_frames >= maxi(flash_hold_frames, 1):
				_transition_phase = 2
				_set_transition_overlay(0, null)
				character_sprite.visible = true
		if _transition_phase == 2 and _transition_elapsed >= total_s:
			_finish_transition()
	else:
		var rem_s := maxf(total_s - pre_hold_s, 0.02)
		var step_s := rem_s * 0.5
		if _transition_phase == 0:
			if _transition_elapsed >= pre_hold_s:
				if DisplayServer.get_name() != "headless":
					var vp_img := sub_viewport.get_texture().get_image()
					if vp_img != null and not vp_img.is_empty():
						_prev_snapshot_tex = ImageTexture.create_from_image(vp_img)
				_transition_phase = 1
				_perform_node_swap()
				character_sprite.prepare_idle_pose_hidden()
				if _prev_snapshot_tex != null:
					_set_transition_overlay(2, _prev_snapshot_tex)
				else:
					_set_transition_overlay(1, null)
		elif _transition_phase == 1:
			if _transition_elapsed >= pre_hold_s + step_s:
				_transition_phase = 2
				_set_transition_overlay(0, null)
		if _transition_phase == 2 and _transition_elapsed >= total_s:
			_finish_transition()


func _perform_node_swap() -> void:
	var prev_node := _get_current_node()
	if _transition_target_node_idx >= 0:
		_current_node_idx = clampi(_transition_target_node_idx, 0, _nodes.size() - 1)
		_transition_target_node_idx = -1
	else:
		_current_node_idx = clampi(_current_node_idx + _transition_dir, 0, _nodes.size() - 1)
	var next_node := _get_current_node()
	if next_node == null:
		return

	_mark_node_visited(next_node.node_id)
	var did_reset_spawn := _transition_reset_spawn
	var pending_exit := _transition_pending_exit
	_transition_reset_spawn = false
	_transition_pending_exit = null

	_apply_node_visuals(next_node)
	if dialog_banner != null:
		dialog_banner.visible = false
	_dialog_remaining_s = 0.0
	_trigger_node_entry_banner()

	var new_pos: Vector3
	if did_reset_spawn:
		var sp := next_node.default_spawn_xz
		new_pos = Vector3(sp.x, ground_y, sp.y)
	elif pending_exit != null:
		new_pos = Vector3(pending_exit.spawn_position_local.x, ground_y, pending_exit.spawn_position_local.z)
	else:
		var entry_x := -float(_transition_dir) * (next_node.walkable_half_width_m - edge_trigger_margin_m)
		new_pos = Vector3(entry_x, ground_y, character_sprite.position.z)

	character_sprite.position = new_pos
	_update_camera_follow()

	if did_reset_spawn:
		var max_pitch_rad := deg_to_rad(max_pitch_degrees)
		_target_yaw = deg_to_rad(initial_yaw_degrees)
		_target_pitch = clampf(deg_to_rad(initial_pitch_degrees), -max_pitch_rad, max_pitch_rad)
		_current_yaw = _target_yaw
		_current_pitch = _target_pitch
		_apply_camera_rotation()
	elif pending_exit != null and not is_zero_approx(pending_exit.yaw_offset_degrees):
		var yaw_delta := deg_to_rad(pending_exit.yaw_offset_degrees)
		_target_yaw += yaw_delta
		_current_yaw = _target_yaw
		_apply_camera_rotation()
	else:
		var yaw_offset_deg := compute_yaw_offset_degrees(prev_node, next_node)
		if not is_zero_approx(yaw_offset_deg):
			var yaw_delta := deg_to_rad(yaw_offset_deg)
			_target_yaw += yaw_delta
			_current_yaw = _target_yaw
			_apply_camera_rotation()


func _finish_transition() -> void:
	_transition_active = false
	_transition_force_flash = false
	_transition_reset_spawn = false
	_transition_target_node_idx = -1
	_transition_pending_exit = null
	_set_transition_overlay(0, null)
	_prev_snapshot_tex = null
	character_sprite.finish_transition_at(character_sprite.position)
	save_progress()


func _set_transition_overlay(overlay_mode: int, prev_tex: Texture2D) -> void:
	if transition_rect == null:
		return
	transition_rect.visible = (overlay_mode != 0)
	var mat := transition_rect.material as ShaderMaterial
	if mat == null:
		return
	mat.set_shader_parameter("mode", overlay_mode)
	mat.set_shader_parameter("virtual_resolution", Vector2(hud_sub_viewport.size if hud_sub_viewport != null else Vector2i(320, 180)))
	if prev_tex != null:
		mat.set_shader_parameter("prev_frame", prev_tex)


func _update_camera_follow() -> void:
	if not is_node_ready() or look_camera == null or character_sprite == null:
		return
	look_camera.position = character_sprite.position + Vector3(0.0, camera_height_offset, camera_distance_behind)


func _sync_layer_radii() -> void:
	if not is_node_ready():
		return
	var cur_node := _get_current_node()
	var use_depth := (motion_cue_mode == MotionCueMode.DEPTH_LAYERED) and (cur_node != null) and (cur_node.depth_map != null)
	if near_layer != null:
		near_layer.scale = Vector3.ONE * near_layer_radius
	if mid_layer != null:
		mid_layer.scale = Vector3.ONE * mid_layer_radius
	if far_layer != null:
		var r := far_layer_radius if use_depth else panorama_sphere_radius
		far_layer.scale = Vector3.ONE * r
	if backstop_layer != null:
		backstop_layer.scale = Vector3.ONE * backstop_layer_radius


func _apply_motion_cue_mode() -> void:
	if not is_node_ready():
		return
	if world_environment != null and world_environment.environment != null:
		world_environment.environment.background_mode = Environment.BG_COLOR
		world_environment.environment.background_color = Color.BLACK
	var cur_node := _get_current_node()
	if cur_node != null:
		_apply_node_visuals(cur_node)
	else:
		_sync_layer_radii()
	_refresh_scenery_visibility()
	_update_node_hud()
	_update_camera_follow()
	if character_sprite != null and character_sprite.has_method("refresh_bob_scale"):
		character_sprite.refresh_bob_scale()


func _sync_shader_params() -> void:
	if not is_node_ready() or viewport_display == null:
		return
	if retro_world_quantize and _quantize_mat_cache != null:
		viewport_display.material = _quantize_mat_cache
		_quantize_mat_cache.set_shader_parameter("palette_levels", palette_levels)
		_quantize_mat_cache.set_shader_parameter("dither_strength", dither_strength)
		viewport_display.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	else:
		viewport_display.material = null
		viewport_display.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR


const _HUD_GLYPHS_3X5: Dictionary = {
	"A": ["010", "101", "111", "101", "101"], "B": ["110", "101", "110", "101", "110"],
	"C": ["111", "100", "100", "100", "111"], "D": ["110", "101", "101", "101", "110"],
	"E": ["111", "100", "110", "100", "111"], "F": ["111", "100", "110", "100", "100"],
	"G": ["111", "100", "101", "101", "111"], "H": ["101", "101", "111", "101", "101"],
	"I": ["111", "010", "010", "010", "111"], "J": ["001", "001", "001", "101", "111"],
	"K": ["101", "101", "110", "101", "101"], "L": ["100", "100", "100", "100", "111"],
	"M": ["101", "111", "111", "101", "101"], "N": ["101", "111", "111", "101", "101"],
	"O": ["111", "101", "101", "101", "111"], "P": ["111", "101", "111", "100", "100"],
	"Q": ["111", "101", "101", "111", "001"], "R": ["110", "101", "110", "101", "101"],
	"S": ["111", "100", "111", "001", "111"], "T": ["111", "010", "010", "010", "010"],
	"U": ["101", "101", "101", "101", "111"], "V": ["101", "101", "101", "101", "010"],
	"W": ["101", "101", "111", "111", "101"], "X": ["101", "101", "010", "101", "101"],
	"Y": ["101", "101", "010", "010", "010"], "Z": ["111", "001", "010", "100", "111"],
	"a": ["000", "111", "011", "101", "111"], "b": ["100", "100", "111", "101", "111"],
	"c": ["000", "111", "100", "100", "111"], "d": ["001", "001", "111", "101", "111"],
	"e": ["000", "111", "110", "100", "111"], "f": ["011", "010", "111", "010", "010"],
	"g": ["000", "111", "101", "011", "110"], "h": ["100", "100", "111", "101", "101"],
	"i": ["010", "000", "010", "010", "010"], "j": ["001", "000", "001", "101", "111"],
	"k": ["100", "101", "110", "101", "101"], "l": ["110", "010", "010", "010", "111"],
	"m": ["000", "111", "111", "101", "101"], "n": ["000", "111", "101", "101", "101"],
	"o": ["000", "111", "101", "101", "111"], "p": ["000", "111", "101", "111", "100"],
	"q": ["000", "111", "101", "111", "001"], "r": ["000", "011", "100", "100", "100"],
	"s": ["000", "011", "110", "011", "110"], "t": ["010", "111", "010", "010", "011"],
	"u": ["000", "101", "101", "101", "111"], "v": ["000", "101", "101", "101", "010"],
	"w": ["000", "101", "101", "111", "101"], "x": ["000", "101", "010", "010", "101"],
	"y": ["000", "101", "101", "011", "110"], "z": ["000", "111", "001", "100", "111"],
	"0": ["111", "101", "101", "101", "111"], "1": ["010", "110", "010", "010", "111"],
	"2": ["111", "001", "111", "100", "111"], "3": ["111", "001", "111", "001", "111"],
	"4": ["101", "101", "111", "001", "001"], "5": ["111", "100", "111", "001", "111"],
	"6": ["111", "100", "111", "101", "111"], "7": ["111", "001", "001", "010", "010"],
	"8": ["111", "101", "111", "101", "111"], "9": ["111", "101", "111", "001", "111"],
	":": ["000", "010", "000", "010", "000"], "/": ["001", "001", "010", "100", "100"],
	"-": ["000", "000", "111", "000", "000"], "+": ["000", "010", "111", "010", "000"],
	".": ["000", "000", "000", "000", "010"], ",": ["000", "000", "000", "010", "100"],
	"&": ["010", "101", "010", "101", "011"], "(": ["001", "010", "010", "010", "001"],
	")": ["100", "010", "010", "010", "100"], "[": ["110", "100", "100", "100", "110"],
	"]": ["011", "001", "001", "001", "011"], "|": ["010", "010", "010", "010", "010"],
	"?": ["111", "001", "010", "000", "010"], "!": ["010", "010", "010", "000", "010"],
	" ": ["000", "000", "000", "000", "000"],
}


func _setup_exploration_state() -> void:
	if reset_progress_on_start:
		_visited_node_ids.clear()
		_saved_restore_pos_xz = Vector2.INF
		_saved_restore_yaw_deg = NAN
	elif autoload_on_start:
		_load_save()

	_anim_rng.randomize()

	if node_hud != null:
		node_hud.centered = false
	if sim_status_hud != null:
		sim_status_hud.centered = false
	if minimap_hud != null:
		minimap_hud.centered = false
	if dialog_banner != null:
		dialog_banner.centered = false
		dialog_banner.visible = false
	if move_pad_base != null:
		move_pad_base.centered = false
		move_pad_base.texture = _build_movepad_base_texture()
	if move_pad_knob != null:
		move_pad_knob.centered = false
		move_pad_knob.texture = _build_movepad_knob_texture()
	if interact_button != null:
		interact_button.centered = false
		interact_button.visible = false

	_rebuild_scenery_sprites()
	_setup_ambient_prop_animations()
	_rebuild_exit_markers()
	_refresh_scenery_visibility()
	_refresh_ambient_props_visibility()
	_update_sim_status_hud()
	_update_minimap_hud()

	var cur_node := _get_current_node()
	if cur_node != null and character_sprite != null:
		var sp := cur_node.default_spawn_xz
		character_sprite.position = Vector3(sp.x, ground_y, sp.y)
		_update_camera_follow()

	if not show_title_on_start:
		_trigger_node_entry_banner()
	else:
		_update_node_hud()

	_sync_ui_safe_positions()
	if hud_display != null and not hud_display.resized.is_connected(_on_display_resized):
		hud_display.resized.connect(_on_display_resized)


func _on_display_resized() -> void:
	_sync_integer_viewports()
	_sync_ui_safe_positions()
	_layout_title_elements()


func _sync_ui_safe_positions() -> void:
	if hud_display == null or hud_sub_viewport == null:
		return
	var m := _get_viewport_screen_metrics()
	var vp_size := Vector2(hud_sub_viewport.size)
	var scale_vec: Vector2 = m["scale_vec"]
	var crop_offset: Vector2 = m["crop"]
	if scale_vec.x <= 0.0 or scale_vec.y <= 0.0:
		return

	var vis_left := clampf(crop_offset.x / scale_vec.x, 0.0, vp_size.x * 0.45)
	var vis_top := clampf(crop_offset.y / scale_vec.y, 0.0, vp_size.y * 0.45)
	var vis_right := vp_size.x - vis_left
	var vis_bottom := vp_size.y - vis_top

	if node_hud != null:
		node_hud.position = Vector2(ceilf(vis_left + 6.0), ceilf(vis_top + 6.0))
	if sim_status_hud != null:
		var sim_w := float(sim_status_hud.texture.get_width()) if sim_status_hud.texture != null else 108.0
		sim_status_hud.position = Vector2(floorf(vis_right - sim_w - 6.0), ceilf(vis_top + 6.0))
	if minimap_hud != null:
		var mm_w := float(minimap_hud.texture.get_width()) if minimap_hud.texture != null else 48.0
		minimap_hud.position = Vector2(floorf(vis_right - mm_w - 6.0), ceilf(vis_top + 16.0))

	if move_pad_base != null:
		var pad_x := ceilf(vis_left + 8.0)
		var pad_y := floorf(vis_bottom - float(_MOVEPAD_SIZE_PX) - 8.0)
		move_pad_base.position = Vector2(pad_x, pad_y)
		_joystick_origin_hud = Vector2(pad_x + float(_MOVEPAD_SIZE_PX) * 0.5, pad_y + float(_MOVEPAD_SIZE_PX) * 0.5)
		_sync_movepad_knob_position()

	if interact_button != null:
		var iw := float(interact_button.texture.get_width()) if interact_button.texture != null else 38.0
		var ih := float(interact_button.texture.get_height()) if interact_button.texture != null else 12.0
		interact_button.position = Vector2(floorf(vis_right - iw - 8.0), floorf(vis_bottom - ih - 12.0))

	if dialog_banner != null:
		var dw := float(dialog_banner.texture.get_width()) if dialog_banner.texture != null else 64.0
		var dh := float(dialog_banner.texture.get_height()) if dialog_banner.texture != null else 7.0
		dialog_banner.position = Vector2(floorf((vp_size.x - dw) * 0.5), floorf(vis_bottom - dh - 28.0))


func _build_movepad_base_texture() -> ImageTexture:
	var s := _MOVEPAD_SIZE_PX
	var img := Image.create(s, s, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var c := Vector2(float(s - 1) * 0.5, float(s - 1) * 0.5)
	var border := Color8(22, 18, 34, 235)
	var ring := Color8(168, 210, 236, 175)
	var bg := Color8(18, 22, 34, 130)
	var pip := Color8(230, 244, 255, 225)
	for y in range(s):
		for x in range(s):
			var d := Vector2(float(x), float(y)).distance_to(c)
			if d <= 16.5 and d >= 15.2:
				img.set_pixel(x, y, border)
			elif d < 15.2 and d >= 13.8:
				img.set_pixel(x, y, ring)
			elif d < 13.8:
				img.set_pixel(x, y, bg)
	# Crisp N/S/E/W chevron pips (pure integer pixels)
	var mid := s / 2
	for dx in [-1, 0]:
		img.set_pixel(mid + dx, 4, pip)
		img.set_pixel(mid + dx, 5, pip)
		img.set_pixel(mid + dx, s - 5, pip)
		img.set_pixel(mid + dx, s - 6, pip)
	for dy in [-1, 0]:
		img.set_pixel(4, mid + dy, pip)
		img.set_pixel(5, mid + dy, pip)
		img.set_pixel(s - 5, mid + dy, pip)
		img.set_pixel(s - 6, mid + dy, pip)
	return ImageTexture.create_from_image(img)


func _build_movepad_knob_texture() -> ImageTexture:
	var s := _MOVEPAD_KNOB_SIZE_PX
	var img := Image.create(s, s, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var c := Vector2(float(s - 1) * 0.5, float(s - 1) * 0.5)
	var border := Color8(22, 18, 34, 255)
	var fill := Color8(102, 238, 222, 240)
	var hi := Color8(224, 255, 250, 255)
	for y in range(s):
		for x in range(s):
			var d := Vector2(float(x), float(y)).distance_to(c)
			if d <= 5.5 and d >= 4.2:
				img.set_pixel(x, y, border)
			elif d < 4.2:
				img.set_pixel(x, y, hi if (x <= 4 and y <= 4) else fill)
	return ImageTexture.create_from_image(img)


func _get_nearest_exit(player_pos: Vector3, max_dist: float = 2.0) -> NodeExit:
	var cur := _get_current_node()
	if cur == null or cur.exits.is_empty():
		return null
	var p2 := Vector2(player_pos.x, player_pos.z)
	var best_d := max_dist
	var best_ex: NodeExit = null
	for ex in cur.exits:
		if ex == null:
			continue
		var d := p2.distance_to(Vector2(ex.trigger_position_local.x, ex.trigger_position_local.z))
		if d <= best_d:
			best_d = d
			best_ex = ex
	return best_ex


func _update_interactable_prompt() -> void:
	if interact_button == null or character_sprite == null:
		return
	var next_act: Dictionary = {}
	if npc_manager != null and npc_manager.has_method("get_nearest_interactable"):
		next_act = npc_manager.get_nearest_interactable(character_sprite.position, 2.6)
	if next_act.is_empty():
		var near_ex := _get_nearest_exit(character_sprite.position, 1.15)
		if near_ex != null:
			var is_door := (near_ex.exit_type == NodeExit.ExitType.DOOR_PORTAL)
			next_act = {"kind": "exit", "exit": near_ex, "label": "ENTER" if is_door else "GO"}
		else:
			next_act = {}
	else:
		next_act["label"] = "TALK"

	_active_interactable = next_act
	if next_act.is_empty():
		interact_button.visible = false
		_interact_label_cache = ""
		return

	var lbl := "[E] " + str(next_act.get("label", "USE"))
	var col := Color8(255, 218, 96, 255) if next_act.get("kind", "") == "npc" else Color8(104, 245, 228, 255)
	if lbl != _interact_label_cache or interact_button.texture == null:
		_interact_label_cache = lbl
		interact_button.texture = _build_bitmap_text_texture(lbl, col)
		_sync_ui_safe_positions()
	interact_button.visible = true


func _trigger_active_interactable() -> void:
	if _active_interactable.is_empty():
		return
	var kind := str(_active_interactable.get("kind", ""))
	if kind == "npc":
		_show_dialog_banner(str(_active_interactable.get("speech", "")), 3.5)
	elif kind == "exit":
		var ex: NodeExit = _active_interactable.get("exit", null)
		if ex != null:
			_on_character_exit_triggered(ex)


func _rebuild_scenery_sprites() -> void:
	_scenery_entries.clear()
	if world_scenery_root == null:
		return
	for child in world_scenery_root.get_children():
		world_scenery_root.remove_child(child)
		child.queue_free()
	for target in scenery_items:
		if target == null:
			continue
		var sprite := Sprite3D.new()
		sprite.name = "Scenery_%s" % target.target_id
		sprite.texture = target.texture
		var is_two_frame := (target.texture != null and target.texture.resource_path.begins_with("res://assets/sprites/target_"))
		sprite.hframes = 2 if is_two_frame else 1
		sprite.frame = 0
		sprite.position = target.world_position
		sprite.centered = true
		sprite.pixel_size = 0.0341
		sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		sprite.shaded = false
		sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		world_scenery_root.add_child(sprite)
		_scenery_entries.append({
			"target": target,
			"sprite": sprite,
			"timer": 0.0,
			"is_neon": (target.target_id == "neon_sign"),
			"flicker_active": false,
		})


func _rebuild_exit_markers() -> void:
	_exit_marker_entries.clear()
	if exit_markers_root == null:
		return
	for child in exit_markers_root.get_children():
		exit_markers_root.remove_child(child)
		child.queue_free()
	var cur_node := _get_current_node()
	if cur_node == null or cur_node.exits.is_empty():
		return

	for ex in cur_node.exits:
		if ex == null:
			continue
		var sp := Sprite3D.new()
		var is_door := (ex.exit_type == NodeExit.ExitType.DOOR_PORTAL)
		sp.texture = _build_exit_chevron_texture(is_door)
		sp.pixel_size = 0.0341
		sp.position = Vector3(ex.trigger_position_local.x, ground_y + 0.34, ex.trigger_position_local.z)
		sp.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		sp.shaded = false
		sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		sp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		exit_markers_root.add_child(sp)
		_exit_marker_entries.append({"sprite": sp, "exit": ex, "base_y": ground_y + 0.34, "t": randf() * TAU})


func _build_exit_chevron_texture(is_door: bool) -> ImageTexture:
	var img := Image.create(12, 12, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var border := Color8(22, 18, 34, 255)
	var fill := Color8(255, 206, 82, 255) if is_door else Color8(88, 240, 224, 255)
	for y in range(1, 11):
		for x in range(1, 11):
			var d := absi(x - 5) + absi(y - 5)
			if d <= 3:
				img.set_pixel(x, y, fill)
			elif d == 4:
				img.set_pixel(x, y, border)
	return ImageTexture.create_from_image(img)


func _refresh_scenery_visibility() -> void:
	var cur_node := _get_current_node()
	var active_node_id := cur_node.node_id if cur_node != null else ""
	for entry in _scenery_entries:
		var target: PhotoTarget = entry["target"]
		var sprite: Sprite3D = entry["sprite"]
		sprite.visible = (active_node_id != "") and (target.node_id == active_node_id)


func _refresh_ambient_props_visibility() -> void:
	if ambient_props_root == null:
		return
	var cur_node := _get_current_node()
	var active_node_id := cur_node.node_id if cur_node != null else ""
	for child in ambient_props_root.get_children():
		if child is Node3D:
			var prop_node_id := str(child.get_meta("node_id", ""))
			child.visible = (active_node_id != "") and (prop_node_id == active_node_id)


func _get_viewport_screen_metrics() -> Dictionary:
	var target_disp := hud_display if hud_display != null else viewport_display
	var target_vp := hud_sub_viewport if hud_sub_viewport != null else sub_viewport
	if target_disp == null or target_vp == null:
		return {"scale_vec": Vector2.ONE, "scale": 1.0, "crop": Vector2.ZERO, "origin": Vector2.ZERO}
	var rect_size := target_disp.size
	var vp_size := Vector2(target_vp.size)
	if rect_size.x <= 0.0 or rect_size.y <= 0.0 or vp_size.x <= 0.0 or vp_size.y <= 0.0:
		return {"scale_vec": Vector2.ONE, "scale": 1.0, "crop": Vector2.ZERO, "origin": target_disp.global_position}
	if target_disp.stretch_mode == TextureRect.STRETCH_SCALE:
		var svec := rect_size / vp_size
		return {"scale_vec": svec, "scale": minf(svec.x, svec.y), "crop": Vector2.ZERO, "origin": target_disp.global_position}
	var scale_factor := maxf(rect_size.x / vp_size.x, rect_size.y / vp_size.y)
	var crop_offset := (vp_size * scale_factor - rect_size) * 0.5
	return {"scale_vec": Vector2(scale_factor, scale_factor), "scale": scale_factor, "crop": crop_offset, "origin": target_disp.global_position}


func _subviewport_pos_to_screen(sv_pos: Vector2) -> Vector2:
	var m := _get_viewport_screen_metrics()
	return Vector2(m["origin"]) + sv_pos * Vector2(m["scale_vec"]) - Vector2(m["crop"])


func get_movepad_hit_rect_screen() -> Rect2:
	if move_pad_base == null or not move_pad_base.is_visible_in_tree():
		return Rect2()
	var m := _get_viewport_screen_metrics()
	var svec: Vector2 = m["scale_vec"]
	var top_left := _subviewport_pos_to_screen(move_pad_base.position - Vector2(6.0, 6.0))
	var hit_sz := Vector2(float(_MOVEPAD_SIZE_PX + 12) * svec.x, float(_MOVEPAD_SIZE_PX + 12) * svec.y)
	return Rect2(top_left, hit_sz)


func get_interact_hit_rect_screen() -> Rect2:
	if interact_button == null or not interact_button.visible:
		return Rect2()
	var m := _get_viewport_screen_metrics()
	var svec: Vector2 = m["scale_vec"]
	var tex_sz := Vector2(interact_button.texture.get_width(), interact_button.texture.get_height()) if interact_button.texture != null else Vector2(36.0, 12.0)
	var top_left := _subviewport_pos_to_screen(interact_button.position - Vector2(6.0, 6.0))
	var hit_sz := Vector2((tex_sz.x + 12.0) * svec.x, (tex_sz.y + 12.0) * svec.y)
	return Rect2(top_left, hit_sz)


func _trigger_node_entry_banner() -> void:
	_node_banner_remaining_s = node_banner_display_ms / 1000.0
	_update_node_hud()


func _show_dialog_banner(text: String, duration_s: float) -> void:
	if dialog_banner == null:
		return
	dialog_banner.texture = _build_bitmap_text_texture(text, Color8(255, 246, 200, 255))
	dialog_banner.visible = true
	_dialog_remaining_s = duration_s
	_sync_ui_safe_positions()


func _process_hud_timers(delta: float) -> void:
	if _node_banner_remaining_s > 0.0:
		_node_banner_remaining_s = maxf(_node_banner_remaining_s - delta, 0.0)
		if is_zero_approx(_node_banner_remaining_s):
			_update_node_hud()


func _setup_ambient_prop_animations() -> void:
	_ambient_prop_entries.clear()
	if ambient_props_root == null:
		return
	var lo := minf(lamp_flicker_min_seconds, lamp_flicker_max_seconds)
	var hi := maxf(lamp_flicker_min_seconds, lamp_flicker_max_seconds)
	for child in ambient_props_root.get_children():
		if not (child is Sprite3D):
			continue
		var sp := child as Sprite3D
		var tex_path := sp.texture.resource_path if sp.texture != null else ""
		var kind := "marker"
		if tex_path.ends_with("prop_bush.png") or sp.name.contains("Bush"):
			kind = "bush"
			sp.hframes = 2
			sp.frame = 0
		elif tex_path.ends_with("prop_lamp.png") or sp.name.contains("Lamp"):
			kind = "lamp"
			sp.hframes = 2
			sp.frame = 0
		else:
			sp.hframes = 1
			sp.frame = 0
		_ambient_prop_entries.append({
			"sprite": sp,
			"kind": kind,
			"timer": 0.0,
			"cooldown": _anim_rng.randf_range(maxf(lo, 0.1), maxf(hi, 0.1)),
			"flickering": false,
		})


func _process_detail_animations(delta: float) -> void:
	if is_title_visible():
		return

	for em in _exit_marker_entries:
		var sp: Sprite3D = em["sprite"]
		if sp.visible:
			var t := float(em["t"]) + delta * 3.0
			em["t"] = t
			sp.position.y = float(em["base_y"]) + sin(t) * 0.05

	if _transition_active:
		return

	var cur_node := _get_current_node()
	var wind_mult := world_simulation.wind_strength if (world_simulation != null and not (cur_node != null and cur_node.is_indoor)) else 1.0
	var target_dur := maxf(target_idle_frame_seconds / wind_mult, 0.2)
	var neon_int := maxf(neon_flicker_interval_seconds, 0.1)
	var neon_dur := maxf(neon_flicker_duration_seconds, 0.02)
	for entry in _scenery_entries:
		var sprite: Sprite3D = entry["sprite"]
		if not sprite.visible or sprite.hframes < 2:
			continue
		var t := float(entry["timer"]) + delta
		if bool(entry["is_neon"]):
			if bool(entry["flicker_active"]):
				if t >= neon_dur:
					entry["flicker_active"] = false
					entry["timer"] = 0.0
					sprite.frame = 0
				else:
					entry["timer"] = t
			else:
				if t >= neon_int:
					entry["flicker_active"] = true
					entry["timer"] = 0.0
					sprite.frame = 1
				else:
					entry["timer"] = t
		else:
			if t >= target_dur:
				t = fmod(t, target_dur)
				sprite.frame = (sprite.frame + 1) % sprite.hframes
			entry["timer"] = t

	var bush_dur := maxf(bush_sway_frame_seconds / wind_mult, 0.25)
	var lamp_dur := maxf(lamp_flicker_frame_seconds, 0.05)
	var lo := minf(lamp_flicker_min_seconds, lamp_flicker_max_seconds)
	var hi := maxf(lamp_flicker_min_seconds, lamp_flicker_max_seconds)
	for prop in _ambient_prop_entries:
		var sp: Sprite3D = prop["sprite"]
		if not sp.visible or sp.hframes < 2:
			continue
		var kind: String = prop["kind"]
		if kind == "bush":
			var pt := float(prop["timer"]) + delta
			if pt >= bush_dur:
				pt = fmod(pt, bush_dur)
				sp.frame = (sp.frame + 1) % sp.hframes
			prop["timer"] = pt
		elif kind == "lamp":
			if bool(prop["flickering"]):
				var lt := float(prop["timer"]) + delta
				if lt >= lamp_dur:
					prop["flickering"] = false
					prop["timer"] = 0.0
					sp.frame = 0
					prop["cooldown"] = _anim_rng.randf_range(maxf(lo, 0.1), maxf(hi, 0.1))
				else:
					prop["timer"] = lt
			else:
				var cd := float(prop["cooldown"]) - delta
				if cd <= 0.0:
					if _anim_rng.randf() < lamp_flicker_probability:
						prop["flickering"] = true
						prop["timer"] = 0.0
						sp.frame = 1
					else:
						prop["cooldown"] = _anim_rng.randf_range(maxf(lo, 0.1), maxf(hi, 0.1))
				else:
					prop["cooldown"] = cd


func get_node_hud_text() -> String:
	return _node_hud_text_current


func _update_node_hud() -> void:
	if node_hud == null:
		return
	var cur_node := _get_current_node()
	if cur_node == null:
		node_hud.visible = false
		return

	var suffix := ""
	if cur_node.is_indoor:
		suffix = " [Indoor]"
	elif cur_node.environment_type == PanoramaNode.EnvironmentType.INTERSECTION and traffic_manager != null:
		var walk_ok := traffic_manager.is_pedestrian_walk_green(2) or traffic_manager.is_pedestrian_walk_green(0)
		suffix = " [WALK]" if walk_ok else " [WAIT]"
	var ntext := "%s%s" % [cur_node.display_name, suffix]
	if ntext != _node_hud_text_current or node_hud.texture == null:
		_node_hud_text_current = ntext
		node_hud.texture = _build_bitmap_text_texture(ntext, Color8(232, 242, 255, 255))
		_sync_ui_safe_positions()
	node_hud.visible = true


func _update_sim_status_hud() -> void:
	if sim_status_hud == null or world_simulation == null:
		return
	var cur := _get_current_node()
	var loc := cur.street_name if (cur != null and not cur.street_name.is_empty()) else (cur.display_name if cur != null else "City")
	var txt := "%s | %s | %s" % [world_simulation.formatted_time(), world_simulation.weather_name(), loc]
	if txt != _sim_hud_text_current or sim_status_hud.texture == null:
		_sim_hud_text_current = txt
		sim_status_hud.texture = _build_bitmap_text_texture(txt, Color8(255, 248, 222, 255))
		_sync_ui_safe_positions()


func _update_minimap_hud() -> void:
	if minimap_hud == null or _nodes.is_empty():
		return
	var w := 48
	var h := 44
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color8(14, 16, 24, 195))
	var border_col := Color8(78, 90, 118, 255)
	for x in range(w):
		img.set_pixel(x, 0, border_col)
		img.set_pixel(x, h - 1, border_col)
	for y in range(h):
		img.set_pixel(0, y, border_col)
		img.set_pixel(w - 1, y, border_col)

	var to_px := func(wp: Vector3) -> Vector2i:
		var mx := clampi(int(round(remap(wp.x, -16.0, 28.0, 6.0, float(w - 7)))), 4, w - 5)
		var my := clampi(int(round(remap(wp.z, -16.0, 28.0, 6.0, float(h - 7)))), 4, h - 5)
		return Vector2i(mx, my)

	# Draw street connections cleanly with orthogonal L-bends on diagonal edges
	var road_col := Color8(72, 84, 108, 255)
	for n in _nodes:
		var p0: Vector2i = to_px.call(n.capture_position_world_m)
		for ex in n.exits:
			if ex == null or not _node_index_by_id.has(ex.target_node_id):
				continue
			var dst := _nodes[int(_node_index_by_id[ex.target_node_id])]
			var p1: Vector2i = to_px.call(dst.capture_position_world_m)
			for x in range(mini(p0.x, p1.x), maxi(p0.x, p1.x) + 1):
				img.set_pixel(x, p0.y, road_col)
			for y in range(mini(p0.y, p1.y), maxi(p0.y, p1.y) + 1):
				img.set_pixel(p1.x, y, road_col)

	var cur := _get_current_node()
	for n in _nodes:
		var pt: Vector2i = to_px.call(n.capture_position_world_m)
		var is_cur := (cur != null and n.node_id == cur.node_id)
		var is_vis := (n.node_id in _visited_node_ids)
		var col := Color8(120, 134, 162, 255)
		if is_cur:
			col = Color8(96, 250, 228, 255)
		elif n.is_indoor:
			col = Color8(232, 168, 92, 255)
		elif is_vis:
			col = Color8(116, 224, 148, 255)
		for dy in range(-1, 2):
			for dx in range(-1, 2):
				img.set_pixel(pt.x + dx, pt.y + dy, col)
		if is_cur:
			# Crisp camera/player look direction pip around active node
			var fwd := Vector2(-sin(_current_yaw), -cos(_current_yaw))
			var pip_x := clampi(pt.x + int(round(fwd.x * 3.0)), 1, w - 2)
			var pip_y := clampi(pt.y + int(round(fwd.y * 3.0)), 1, h - 2)
			img.set_pixel(pip_x, pip_y, Color8(255, 240, 120, 255))

	minimap_hud.texture = ImageTexture.create_from_image(img)
	_sync_ui_safe_positions()


func _build_bitmap_text_texture(text: String, fg_color: Color, pixel_scale: int = 1) -> ImageTexture:
	if text.is_empty():
		return null
	var ps := maxi(pixel_scale, 1)
	var norm := text.replace("—", "-").replace("–", "-")
	var char_count := norm.length()
	var advance := 4
	var inner_w := (char_count - 1) * advance + 3
	var w := inner_w * ps + 2
	var h := 5 * ps + 2
	var fg_mask := Image.create(w, h, false, Image.FORMAT_RGBA8)
	fg_mask.fill(Color(0, 0, 0, 0))
	var outline_col := Color8(22, 18, 34, 255)

	for i in range(char_count):
		var ch := norm.substr(i, 1)
		var rows: Array = _HUD_GLYPHS_3X5.get(ch, _HUD_GLYPHS_3X5[" "])
		var x0 := i * advance
		for ry in range(5):
			var row_str: String = rows[ry]
			for rx in range(3):
				if row_str.substr(rx, 1) == "1":
					for sy in range(ps):
						for sx in range(ps):
							fg_mask.set_pixel(1 + (x0 + rx) * ps + sx, 1 + ry * ps + sy, fg_color)

	var out := Image.create(w, h, false, Image.FORMAT_RGBA8)
	out.fill(Color(0, 0, 0, 0))
	for y in range(h):
		for x in range(w):
			var c := fg_mask.get_pixel(x, y)
			if c.a > 0.5:
				out.set_pixel(x, y, c)
			else:
				var touches := (
					(x > 0 and fg_mask.get_pixel(x - 1, y).a > 0.5)
					or (x < w - 1 and fg_mask.get_pixel(x + 1, y).a > 0.5)
					or (y > 0 and fg_mask.get_pixel(x, y - 1).a > 0.5)
					or (y < h - 1 and fg_mask.get_pixel(x, y + 1).a > 0.5)
				)
				if touches:
					out.set_pixel(x, y, outline_col)
	return ImageTexture.create_from_image(out)


func save_progress() -> bool:
	if save_path.is_empty():
		push_error("Save failed: save_path is empty.")
		return false
	var cur := _get_current_node()
	var payload := {
		"version": 3,
		"current_node_id": cur.node_id if cur != null else "",
		"player_pos_x": character_sprite.position.x if character_sprite != null else 0.0,
		"player_pos_z": character_sprite.position.z if character_sprite != null else -4.0,
		"yaw_deg": rad_to_deg(_target_yaw),
		"time_hours": world_simulation.time_of_day_hours if world_simulation != null else 10.5,
		"weather": int(world_simulation.current_weather) if world_simulation != null else 0,
		"visited_nodes": _visited_node_ids,
	}
	var file := FileAccess.open(save_path, FileAccess.WRITE)
	if file == null:
		push_error("Failed to open save file for writing (%s): %s" % [save_path, error_string(FileAccess.get_open_error())])
		return false
	file.store_string(JSON.stringify(payload))
	file.flush()
	file.close()
	return true


func _delete_save_file() -> void:
	if save_path.is_empty() or not FileAccess.file_exists(save_path):
		return
	var abs_path := ProjectSettings.globalize_path(save_path)
	var err := DirAccess.remove_absolute(abs_path)
	if err != OK:
		push_error("Failed deleting save file %s: %s" % [save_path, error_string(err)])


func _try_parse_save_dict() -> Dictionary:
	if save_path.is_empty() or not FileAccess.file_exists(save_path):
		return {}
	var file := FileAccess.open(save_path, FileAccess.READ)
	if file == null:
		_delete_save_file()
		return {}
	var text := file.get_as_text()
	file.close()
	var json := JSON.new()
	if json.parse(text) != OK or not (json.data is Dictionary):
		_delete_save_file()
		return {}
	var data: Dictionary = json.data
	var ver_val = data.get("version", null)
	if not ((ver_val is int or ver_val is float) and int(ver_val) >= 1 and int(ver_val) <= 3):
		_delete_save_file()
		return {}
	var visited: Array[String] = []
	var vis_val = data.get("visited_nodes", [])
	if vis_val is Array:
		for item in vis_val:
			visited.append(str(item))
	return {
		"version": int(ver_val),
		"current_node_id": str(data.get("current_node_id", "")),
		"player_pos_x": float(data.get("player_pos_x", NAN)) if data.has("player_pos_x") else NAN,
		"player_pos_z": float(data.get("player_pos_z", NAN)) if data.has("player_pos_z") else NAN,
		"yaw_deg": float(data.get("yaw_deg", NAN)) if data.has("yaw_deg") else NAN,
		"time_hours": float(data.get("time_hours", 10.5)),
		"weather": int(data.get("weather", 0)),
		"visited_nodes": visited,
	}


func has_valid_save() -> bool:
	return not _try_parse_save_dict().is_empty()


func _load_save() -> bool:
	var parsed := _try_parse_save_dict()
	if parsed.is_empty():
		_visited_node_ids.clear()
		_saved_restore_pos_xz = Vector2.INF
		_saved_restore_yaw_deg = NAN
		return false
	_visited_node_ids = parsed["visited_nodes"]
	if world_simulation != null and int(parsed["version"]) >= 2:
		world_simulation.set_time_hours(float(parsed["time_hours"]))
		world_simulation.set_weather(clampi(int(parsed["weather"]), 0, 3) as WorldSimulation.Weather, true)
	var px := float(parsed["player_pos_x"])
	var pz := float(parsed["player_pos_z"])
	_saved_restore_pos_xz = Vector2(px, pz) if (not is_nan(px) and not is_nan(pz)) else Vector2.INF
	_saved_restore_yaw_deg = float(parsed["yaw_deg"])
	return true


func _get_resume_node_index() -> int:
	if _nodes.is_empty():
		return 0
	var parsed := _try_parse_save_dict()
	var saved_nid := str(parsed.get("current_node_id", ""))
	if not saved_nid.is_empty() and _node_index_by_id.has(saved_nid):
		return int(_node_index_by_id[saved_nid])
	return clampi(starting_node_index, 0, _nodes.size() - 1)


func reset_progress() -> void:
	_visited_node_ids.clear()
	_saved_restore_pos_xz = Vector2.INF
	_saved_restore_yaw_deg = NAN
	_delete_save_file()
	if world_simulation != null:
		world_simulation.set_time_hours(world_simulation.start_hour)
		world_simulation.set_weather(WorldSimulation.Weather.CLEAR, true)
	if _nodes.is_empty():
		_update_node_hud()
		return

	var target_idx := clampi(starting_node_index, 0, _nodes.size() - 1)
	_mark_node_visited(_nodes[target_idx].node_id)
	_transition_active = true
	_transition_elapsed = 0.0
	_transition_phase = 0
	_transition_dir = -1
	_transition_target_node_idx = target_idx
	_transition_reset_spawn = true
	_transition_force_flash = true
	_transition_frames = 0
	_prev_snapshot_tex = null
	_reset_active_inputs()
	if character_sprite != null:
		character_sprite.state = character_sprite.State.TRANSITIONING
		character_sprite.visible = true
	_set_transition_overlay(0, null)


func is_title_visible() -> bool:
	return title_layer != null and title_layer.visible


func _setup_title_screen() -> void:
	if title_logo != null and title_logo.texture == null:
		title_logo.texture = _build_bitmap_text_texture("GRX CITY", Color8(255, 252, 238, 255), 3)
	if title_confirm_label != null and title_confirm_label.texture == null:
		title_confirm_label.texture = _build_bitmap_text_texture("Erase save?", Color8(255, 252, 238, 255), 1)
	_title_confirm_active = false
	_title_pressed_button = ""
	if title_layer != null:
		title_layer.visible = show_title_on_start
	_layout_title_elements()
	_refresh_title_buttons()


func _layout_title_elements() -> void:
	var vp_size := Vector2(hud_sub_viewport.size) if hud_sub_viewport != null else Vector2(320.0, 180.0)
	var cx := vp_size.x * 0.5
	var center_sprite := func(sp: Sprite2D, y_center: float, x_center: float = cx) -> void:
		if sp == null:
			return
		sp.centered = false
		var w := float(sp.texture.get_width()) if sp.texture != null else 48.0
		var h := float(sp.texture.get_height()) if sp.texture != null else 16.0
		sp.position = Vector2(floorf(x_center - w * 0.5), floorf(y_center - h * 0.5))

	center_sprite.call(title_logo, 48.0)
	center_sprite.call(title_play_button, 82.0)
	center_sprite.call(title_continue_button, 106.0)
	center_sprite.call(title_new_game_button, 130.0)
	center_sprite.call(title_confirm_label, 90.0)
	center_sprite.call(title_confirm_yes_button, 118.0, cx - 32.0)
	center_sprite.call(title_confirm_no_button, 118.0, cx + 32.0)


func _refresh_title_buttons() -> void:
	if title_layer == null or not title_layer.visible:
		return
	var save_exists := has_valid_save()
	if _title_confirm_active:
		if title_play_button != null: title_play_button.visible = false
		if title_continue_button != null: title_continue_button.visible = false
		if title_new_game_button != null: title_new_game_button.visible = false
		if title_confirm_row != null: title_confirm_row.visible = true
	else:
		if title_confirm_row != null: title_confirm_row.visible = false
		if title_play_button != null: title_play_button.visible = true
		if title_continue_button != null: title_continue_button.visible = save_exists
		if title_new_game_button != null: title_new_game_button.visible = save_exists


func _dismiss_title_screen() -> void:
	_title_confirm_active = false
	_title_pressed_button = ""
	if title_layer != null:
		title_layer.visible = false
	_trigger_node_entry_banner()
	_sync_ui_safe_positions()


func _enter_game_at_node(node_idx: int, use_saved_pos: bool = false) -> void:
	if not _nodes.is_empty():
		_current_node_idx = clampi(node_idx, 0, _nodes.size() - 1)
		if dialog_banner != null:
			dialog_banner.visible = false
		_dialog_remaining_s = 0.0
		var node := _get_current_node()
		if node != null:
			_mark_node_visited(node.node_id)
			_apply_node_visuals(node)
			if character_sprite != null:
				var sp := node.default_spawn_xz
				if use_saved_pos and _saved_restore_pos_xz != Vector2.INF:
					sp = Vector2(
						clampf(_saved_restore_pos_xz.x, node.walkable_bounds_xz.position.x, node.walkable_bounds_xz.position.x + node.walkable_bounds_xz.size.x),
						clampf(_saved_restore_pos_xz.y, node.walkable_bounds_xz.position.y, node.walkable_bounds_xz.position.y + node.walkable_bounds_xz.size.y)
					)
				character_sprite.position = Vector3(sp.x, ground_y, sp.y)
				if use_saved_pos and not is_nan(_saved_restore_yaw_deg):
					_target_yaw = deg_to_rad(_saved_restore_yaw_deg)
					_current_yaw = _target_yaw
					_apply_camera_rotation()
				_update_camera_follow()
	_dismiss_title_screen()


func _on_title_button_activated(button_name: String) -> void:
	match button_name:
		"play":
			if has_valid_save() and _load_save():
				_enter_game_at_node(_get_resume_node_index(), true)
			else:
				_visited_node_ids.clear()
				_enter_game_at_node(starting_node_index, false)
		"continue":
			if _load_save():
				_enter_game_at_node(_get_resume_node_index(), true)
			else:
				_refresh_title_buttons()
		"new_game":
			_title_confirm_active = true
			_refresh_title_buttons()
		"confirm_yes":
			reset_progress()
			_dismiss_title_screen()
		"confirm_no":
			_title_confirm_active = false
			_refresh_title_buttons()


func _title_button_sprite_for_name(button_name: String) -> Sprite2D:
	match button_name:
		"play": return title_play_button
		"continue": return title_continue_button
		"new_game": return title_new_game_button
		"confirm_yes": return title_confirm_yes_button
		"confirm_no": return title_confirm_no_button
	return null


func get_title_button_hit_rect_screen(button_name: String) -> Rect2:
	var btn := _title_button_sprite_for_name(button_name)
	if btn == null or not is_title_visible() or not btn.is_visible_in_tree():
		return Rect2()
	var m := _get_viewport_screen_metrics()
	var svec: Vector2 = m["scale_vec"]
	var tex_sz := Vector2(btn.texture.get_width(), btn.texture.get_height()) if btn.texture != null else Vector2(48.0, 16.0)
	var center_screen := _subviewport_pos_to_screen(btn.position + tex_sz * 0.5)
	var hit_size := Vector2(maxf(tex_sz.x + 8.0, 48.0) * svec.x, maxf(tex_sz.y + 8.0, 22.0) * svec.y)
	return Rect2(center_screen - hit_size * 0.5, hit_size)


func _hit_test_title_button(screen_pos: Vector2) -> String:
	var candidates := ["confirm_yes", "confirm_no"] if _title_confirm_active else ["play", "continue", "new_game"]
	for btn_name in candidates:
		if get_title_button_hit_rect_screen(btn_name).has_point(screen_pos):
			return btn_name
	return ""


func _handle_title_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch_event := event as InputEventScreenTouch
		if touch_event.pressed:
			_title_pressed_button = _hit_test_title_button(touch_event.position)
		elif not _title_pressed_button.is_empty():
			var released := _hit_test_title_button(touch_event.position)
			var target_btn := _title_pressed_button
			_title_pressed_button = ""
			if released == target_btn:
				_on_title_button_activated(target_btn)
	elif event is InputEventMouseButton:
		var mouse_btn := event as InputEventMouseButton
		if mouse_btn.device != InputEvent.DEVICE_ID_EMULATION and mouse_btn.button_index == MOUSE_BUTTON_LEFT:
			if mouse_btn.pressed:
				_title_pressed_button = _hit_test_title_button(mouse_btn.position)
			elif not _title_pressed_button.is_empty():
				var released := _hit_test_title_button(mouse_btn.position)
				var target_btn := _title_pressed_button
				_title_pressed_button = ""
				if released == target_btn:
					_on_title_button_activated(target_btn)
