extends Node3D

const SAVE_PATH := "user://scrap_empire_save.json"
const MATERIAL_PRICES := {
	"Steel": 2,
	"Mixed metal": 5,
	"Copper": 8,
	"Aluminium": 4
}
const MODULES: Array[Dictionary] = [
	{"id": "cover", "label": "Steel outer casing", "material": "Steel", "amount": 18, "hidden_bonus": 3, "condition": "外壳内侧夹层仍有可回收钢材", "position": Vector3(0, 1.25, 0.78), "size": Vector3(1.55, 0.9, 0.18), "color": Color(0.34, 0.42, 0.45)},
	{"id": "engine", "label": "Diesel engine block", "material": "Mixed metal", "amount": 12, "hidden_bonus": 4, "condition": "发动机内部合金部件保存状况良好", "position": Vector3(0, 0.88, -0.05), "size": Vector3(1.05, 0.75, 0.82), "color": Color(0.25, 0.29, 0.30)},
	{"id": "alternator", "label": "Copper alternator", "material": "Copper", "amount": 8, "hidden_bonus": 5, "condition": "绕组中仍含有高纯度铜材", "position": Vector3(-0.82, 0.9, -0.12), "size": Vector3(0.42, 0.48, 0.48), "color": Color(0.68, 0.36, 0.18)},
	{"id": "radiator", "label": "Cooling radiator", "material": "Aluminium", "amount": 10, "hidden_bonus": 3, "condition": "散热片完整，可额外回收铝材", "position": Vector3(0.82, 0.9, -0.12), "size": Vector3(0.48, 0.65, 0.22), "color": Color(0.58, 0.66, 0.68)}
]

var inventory: Dictionary = {}
var removed_modules: Array[String] = []
var inspected_modules: Array[String] = []
var parts_inventory: Dictionary = {}
var module_integrity: Dictionary = {}
var transaction_history: Array[String] = []
var tool_level: int = 0
var generator_sold: bool = false
var generator_purchase_cost: int = 180
var asset_cost_booked: bool = false
var realized_profit: int = 0
var whole_sale_button: Button
var part_sale_button: Button
var material_recovery_button: Button
var upgrade_tool_button: Button
var transaction_label: Label
var cash: int = 250
var player: CharacterBody3D
var camera: Camera3D
var interaction_ray: RayCast3D
var target_module: StaticBody3D
var prompt_label: Label
var cash_label: Label
var inventory_label: Label
var status_label: Label
var dismantle_button: Button
var inspect_button: Button
var move_forward := false
var move_backward := false
var move_left := false
var move_right := false
var manual_target_id := ""
var chinese_font: Font
var camera_zoom := 6.8
var camera_dragging := false
var camera_target_height := 1.9
var animation_clock := 0.0
var action_animation_time := 0.0
var left_arm_pivot: Node3D
var right_arm_pivot: Node3D
var left_leg_pivot: Node3D
var right_leg_pivot: Node3D
var torso_visual: Node3D
var tool_visual: Node3D
var art_style_label: Label
var art_style_buttons: Dictionary = {}
var current_art_style := "A"
var style_environment_nodes: Dictionary = {}

func _ready() -> void:
	_load_chinese_font()
	_build_environment()
	_build_generator()
	_build_player()
	_build_yard_staff()
	_load_game()
	_build_interface()
	_refresh_interface()
	_apply_art_style("A")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_save_game()

func _build_environment() -> void:
	var floor_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(30.0, 30.0)
	floor_mesh.mesh = plane
	floor_mesh.name = "ConcreteYardSurface"
	floor_mesh.material_override = _make_concrete_ground_material()
	add_child(floor_mesh)
	var floor_body := StaticBody3D.new()
	var floor_collision := CollisionShape3D.new()
	var floor_shape := BoxShape3D.new()
	floor_shape.size = Vector3(30.0, 0.2, 30.0)
	floor_collision.shape = floor_shape
	floor_collision.position.y = -0.1
	floor_body.add_child(floor_collision)
	add_child(floor_body)
	# Invisible boundary colliders keep the playable yard contained without hiding the authored perimeter/building meshes.
	_add_boundary_collision(Vector3(-7.0, 1.0, 0.0), Vector3(0.22, 2.0, 14.0))
	_add_boundary_collision(Vector3(7.0, 1.0, 0.0), Vector3(0.22, 2.0, 14.0))
	_add_boundary_collision(Vector3(0.0, 1.0, -6.72), Vector3(14.0, 2.0, 0.22))
	# Expand the yard into a readable industrial worksite with storage and sorting zones.
	_add_yard_sign(Vector3(0.0, 3.55, -5.82))
	# Stage 3 authored environment assets replace the earlier primitive-heavy art pass.
	_build_environment_style_variants()

	var sunlight := DirectionalLight3D.new()
	sunlight.rotation_degrees = Vector3(-48.0, -32.0, 0.0)
	sunlight.light_energy = 1.35
	sunlight.shadow_enabled = true
	add_child(sunlight)
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.22, 0.36, 0.49)
	sky_material.sky_horizon_color = Color(0.72, 0.77, 0.72)
	sky_material.ground_bottom_color = Color(0.18, 0.21, 0.20)
	sky_material.ground_horizon_color = Color(0.48, 0.52, 0.48)
	environment.sky.sky_material = sky_material
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.68, 0.72, 0.70)
	environment.ambient_light_energy = 0.85
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world.environment = environment
	add_child(world)


func _make_concrete_ground_material() -> ShaderMaterial:
	# Procedural concrete: fine aggregate, broad wear variation and restrained oil staining.
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform int surface_style = 0;
varying vec3 world_position;
float hash21(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}
float noise21(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x),
		mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), f.x), f.y);
}
void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec2 p = world_position.xz;
	float broad = noise21(p * 0.22);
	float medium = noise21(p * 1.8);
	float grain = noise21(p * 18.0);
	float aggregate = noise21(p * 42.0);
	float stain = smoothstep(0.66, 0.88, noise21(p * 0.42 + vec2(17.0, 4.0)));
	float value = 0.78 + broad * 0.12 + medium * 0.08 + grain * 0.035 + aggregate * 0.018;
	vec3 base_color = vec3(0.34, 0.355, 0.335);
	float stain_amount = 0.30;
	if (surface_style == 1) {
		base_color = vec3(0.38, 0.42, 0.44);
		stain_amount = 0.16;
	} else if (surface_style == 2) {
		base_color = vec3(0.29, 0.285, 0.255);
		stain_amount = 0.42;
	}
	vec3 concrete = base_color * value;
	concrete = mix(concrete, vec3(0.105, 0.12, 0.115), stain * stain_amount);
	ALBEDO = concrete;
	ROUGHNESS = surface_style == 1 ? mix(0.94, 0.84, stain * 0.35) : mix(0.96, 0.76, stain * 0.65);
	METALLIC = 0.025;
}
"""
	var material := ShaderMaterial.new()
	material.shader = shader
	return material

func _add_detail_box(box_position: Vector3, box_size: Vector3, tint: Color, metallic: float = 0.25, roughness: float = 0.72) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = box_size
	instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.metallic = metallic
	material.roughness = roughness
	instance.material_override = material
	instance.position = box_position
	add_child(instance)
	return instance

func _add_warehouse_facade() -> void:
	# Compact corrugated-steel workshop facade; placed behind the rear work lane.
	var base := Vector3(0.0, 0.0, -7.15)
	var wall := Color(0.22, 0.34, 0.39)
	var dark := Color(0.105, 0.14, 0.15)
	var steel := Color(0.48, 0.53, 0.52)
	_add_detail_box(base + Vector3(0.0, 1.72, -0.42), Vector3(8.7, 3.45, 1.05), wall, 0.32, 0.78)
	# Heavy corner columns and roof beams.
	for x in [-4.28, -2.95, 2.95, 4.28]:
		_add_detail_box(base + Vector3(x, 1.78, 0.13), Vector3(0.16, 3.55, 0.18), dark, 0.72, 0.52)
	_add_detail_box(base + Vector3(0.0, 3.48, -0.28), Vector3(9.05, 0.18, 1.65), dark, 0.78, 0.48)
	_add_detail_box(base + Vector3(0.0, 3.58, -0.35), Vector3(9.35, 0.10, 1.85), steel, 0.72, 0.55)
	# Corrugation ribs on both sides of the central loading bay.
	for x in range(-4, 5):
		var px := float(x) * 0.42
		if absf(px) > 1.35:
			_add_detail_box(base + Vector3(px, 1.78, 0.125), Vector3(0.055, 3.15, 0.055), Color(0.42, 0.49, 0.50), 0.58, 0.66)
	# Roller shutter and dark loading-bay recess.
	_add_detail_box(base + Vector3(0.0, 1.30, 0.155), Vector3(2.55, 2.55, 0.10), Color(0.075, 0.095, 0.10), 0.18, 0.9)
	for y in range(13):
		_add_detail_box(base + Vector3(0.0, 0.12 + float(y) * 0.19, 0.225), Vector3(2.42, 0.035, 0.045), Color(0.39, 0.45, 0.45), 0.68, 0.58)
	# Side service door, windows and safety trim.
	_add_detail_box(base + Vector3(-3.48, 1.08, 0.16), Vector3(0.82, 1.95, 0.10), Color(0.14, 0.22, 0.24), 0.45, 0.68)
	_add_detail_box(base + Vector3(3.42, 2.45, 0.17), Vector3(1.12, 0.58, 0.08), Color(0.14, 0.24, 0.28), 0.22, 0.3)
	_add_detail_box(base + Vector3(0.0, 0.12, 0.30), Vector3(3.05, 0.12, 0.20), Color(0.78, 0.55, 0.16), 0.28, 0.68)
	# Bolts and weathered lower kick plates.
	for x in [-4.05, -3.0, 3.0, 4.05]:
		for y in [0.38, 1.0, 2.8]:
			_add_detail_box(base + Vector3(x, y, 0.245), Vector3(0.07, 0.07, 0.025), Color(0.72, 0.73, 0.67), 0.86, 0.36)
	_add_detail_box(base + Vector3(0.0, 0.22, 0.20), Vector3(8.45, 0.28, 0.08), Color(0.28, 0.24, 0.19), 0.55, 0.84)
	var sign := Label3D.new()
	if chinese_font != null:
		sign.font = chinese_font
	sign.text = "SCRAP EMPIRE  /  回收车间"
	sign.font_size = 27
	sign.position = base + Vector3(0.0, 3.0, 0.245)
	sign.modulate = Color(0.94, 0.79, 0.48)
	sign.outline_size = 6
	add_child(sign)

func _add_fence_mesh_panels() -> void:
	# Fill the formerly open rails with readable industrial mesh and lower impact plates.
	for side in [-1.0, 1.0]:
		var x: float = float(side) * 6.82
		for section in range(6):
			var z := -5.8 + float(section) * 2.0
			_add_detail_box(Vector3(x, 0.48, z), Vector3(0.055, 0.78, 1.82), Color(0.25, 0.30, 0.30), 0.62, 0.78)
			for y in [0.95, 1.35, 1.75]:
				_add_detail_box(Vector3(x - side * 0.045, y, z), Vector3(0.045, 0.035, 1.88), Color(0.52, 0.57, 0.55), 0.78, 0.48)
			for j in range(8):
				var rz := z - 0.82 + float(j) * 0.235
				_add_detail_box(Vector3(x - side * 0.055, 1.30, rz), Vector3(0.035, 0.82, 0.025), Color(0.43, 0.49, 0.48), 0.78, 0.52)
			# Diagonal braces give each bay a load-bearing industrial frame.
			var brace := _add_detail_box(Vector3(x - side * 0.085, 1.02, z), Vector3(0.055, 1.42, 0.075), Color(0.32, 0.39, 0.39), 0.76, 0.56)
			brace.rotation.x = deg_to_rad(0.0)
			brace.rotation.z = deg_to_rad(27.0 if section % 2 == 0 else -27.0)

func _add_scrap_detail_clusters() -> void:
	# Replace the visual language of simple blocks with layered sheet-metal and pipe silhouettes.
	var sheet_colors := [Color(0.30, 0.36, 0.38), Color(0.46, 0.29, 0.20), Color(0.55, 0.56, 0.51), Color(0.20, 0.27, 0.29)]
	for cluster in [
		Vector3(-4.55, 0.0, -1.95),
		Vector3(4.45, 0.0, -2.10),
		Vector3(-4.55, 0.0, 3.15)
	]:
		for i in range(7):
			var size := Vector3(0.72 + float(i % 3) * 0.18, 0.10 + float(i % 2) * 0.08, 0.48 + float(i % 2) * 0.20)
			var sheet := _add_detail_box(cluster + Vector3(float(i % 3) * 0.28 - 0.28, 0.18 + float(i / 3) * 0.20, float(i % 2) * 0.22 - 0.12), size, sheet_colors[i % sheet_colors.size()], 0.62, 0.72)
			sheet.rotation_degrees = Vector3(float(i * 7), float(i * 31), float((i % 3) * 9 - 9))
		# Short pipes and a discarded wheel hub create recognizable silhouettes.
		for i in range(3):
			var pipe := MeshInstance3D.new()
			var pipe_mesh := CylinderMesh.new()
			pipe_mesh.top_radius = 0.075
			pipe_mesh.bottom_radius = 0.075
			pipe_mesh.height = 0.92
			pipe_mesh.radial_segments = 10
			pipe.mesh = pipe_mesh
			var pipe_mat := StandardMaterial3D.new()
			pipe_mat.albedo_color = Color(0.31, 0.37, 0.38)
			pipe_mat.metallic = 0.78
			pipe_mat.roughness = 0.52
			pipe.material_override = pipe_mat
			pipe.position = cluster + Vector3(-0.45 + float(i) * 0.17, 0.34, 0.46)
			pipe.rotation_degrees.z = 90.0
			add_child(pipe)

func _add_static_excavator(base: Vector3) -> void:
	# Background excavator silhouette: tracks, rotating deck, glazed cab, boom and bucket.
	var track_mat := Color(0.12, 0.15, 0.16)
	var yellow := Color(0.78, 0.48, 0.12)
	var glass := Color(0.12, 0.24, 0.29)
	for side in [-1.0, 1.0]:
		var track := _add_detail_box(base + Vector3(side * 0.46, 0.28, 0.0), Vector3(0.30, 0.48, 1.72), track_mat, 0.22, 0.96)
		for z in [-0.62, -0.30, 0.02, 0.34, 0.66]:
			var roller := MeshInstance3D.new()
			var roller_mesh := CylinderMesh.new()
			roller_mesh.top_radius = 0.15
			roller_mesh.bottom_radius = 0.15
			roller_mesh.height = 0.34
			roller_mesh.radial_segments = 12
			roller.mesh = roller_mesh
			var roller_mat := StandardMaterial3D.new()
			roller_mat.albedo_color = Color(0.36, 0.39, 0.38)
			roller_mat.metallic = 0.72
			roller_mat.roughness = 0.6
			roller.material_override = roller_mat
			roller.position = base + Vector3(side * 0.46, 0.29, z)
			roller.rotation_degrees.x = 90.0
			add_child(roller)
	_add_detail_box(base + Vector3(0.0, 0.72, 0.0), Vector3(1.34, 0.36, 1.35), Color(0.19, 0.23, 0.23), 0.72, 0.58)
	_add_detail_box(base + Vector3(0.0, 1.08, -0.28), Vector3(0.92, 0.38, 0.92), yellow, 0.32, 0.7)
	_add_detail_box(base + Vector3(0.30, 1.68, -0.34), Vector3(0.76, 1.02, 0.74), yellow, 0.28, 0.66)
	_add_detail_box(base + Vector3(0.30, 1.72, 0.045), Vector3(0.60, 0.76, 0.045), glass, 0.18, 0.24)
	_add_detail_box(base + Vector3(0.30, 1.72, -0.73), Vector3(0.60, 0.76, 0.045), glass, 0.18, 0.24)
	_add_detail_box(base + Vector3(0.0, 1.18, 0.68), Vector3(0.50, 0.24, 0.26), Color(0.15, 0.19, 0.20), 0.72, 0.54)
	var boom_a := _add_detail_box(base + Vector3(-0.42, 2.05, -0.72), Vector3(0.30, 2.10, 0.38), yellow, 0.35, 0.62)
	boom_a.rotation.z = deg_to_rad(-34.0)
	var boom_b := _add_detail_box(base + Vector3(-1.12, 2.52, -1.55), Vector3(0.22, 1.48, 0.28), Color(0.72, 0.43, 0.11), 0.38, 0.64)
	boom_b.rotation.z = deg_to_rad(42.0)
	_add_detail_box(base + Vector3(-1.63, 1.94, -2.02), Vector3(0.54, 0.18, 0.48), Color(0.16, 0.19, 0.19), 0.72, 0.68)
	# Hydraulic cylinders and hoses.
	for offset in [Vector3(-0.34, 1.82, -0.68), Vector3(-0.88, 2.26, -1.30)]:
		var ram := _add_detail_box(base + offset, Vector3(0.075, 0.88, 0.075), Color(0.67, 0.70, 0.66), 0.86, 0.34)
		ram.rotation.z = deg_to_rad(-28.0)
	_add_detail_box(base + Vector3(-0.08, 1.46, -0.78), Vector3(0.10, 0.48, 0.10), Color(0.14, 0.18, 0.18), 0.15, 0.9)


func _add_scrap_pile(center: Vector3, scale_factor: float) -> void:
	# Mixed salvage silhouettes: cast fragments, cut pipe, hubs and crushed sheet forms.
	var colors := [Color(0.38, 0.43, 0.43), Color(0.55, 0.34, 0.22), Color(0.24, 0.31, 0.32), Color(0.62, 0.57, 0.39)]
	for i in range(5):
		var fragment := MeshInstance3D.new()
		var fragment_mesh := PrismMesh.new()
		fragment_mesh.size = Vector3(0.72 + float(i % 2) * 0.24, 0.34 + float(i % 3) * 0.08, 0.62) * scale_factor
		fragment.mesh = fragment_mesh
		var fragment_mat := StandardMaterial3D.new()
		fragment_mat.albedo_color = colors[i % colors.size()]
		fragment_mat.metallic = 0.58
		fragment_mat.roughness = 0.82
		fragment.material_override = fragment_mat
		fragment.position = center + Vector3(float((i % 3) - 1) * 0.38, 0.22 + float(i / 3) * 0.28, float((i % 2) * 0.34 - 0.16)) * scale_factor
		fragment.rotation_degrees = Vector3(float(i * 13), float(i * 37), float((i % 3) * 17 - 16))
		add_child(fragment)
	for i in range(4):
		var pipe := MeshInstance3D.new()
		var pipe_mesh := CylinderMesh.new()
		pipe_mesh.top_radius = 0.075 * scale_factor
		pipe_mesh.bottom_radius = 0.075 * scale_factor
		pipe_mesh.height = (1.25 + float(i % 2) * 0.42) * scale_factor
		pipe_mesh.radial_segments = 12
		pipe.mesh = pipe_mesh
		var pipe_mat := StandardMaterial3D.new()
		pipe_mat.albedo_color = colors[(i + 1) % colors.size()]
		pipe_mat.metallic = 0.78
		pipe_mat.roughness = 0.48
		pipe.material_override = pipe_mat
		pipe.position = center + Vector3(-0.46 + float(i % 2) * 0.34, 0.38 + float(i / 2) * 0.12, 0.42)
		pipe.rotation_degrees = Vector3(90.0, 0.0, float(i * 11 - 16))
		add_child(pipe)
	var hub := MeshInstance3D.new()
	var hub_mesh := TorusMesh.new()
	hub_mesh.inner_radius = 0.16 * scale_factor
	hub_mesh.outer_radius = 0.28 * scale_factor
	hub_mesh.rings = 12
	hub_mesh.ring_segments = 12
	hub.mesh = hub_mesh
	var hub_mat := StandardMaterial3D.new()
	hub_mat.albedo_color = Color(0.25, 0.29, 0.29)
	hub_mat.metallic = 0.82
	hub_mat.roughness = 0.52
	hub.material_override = hub_mat
	hub.position = center + Vector3(0.52, 0.28, -0.22)
	hub.rotation_degrees.x = 90.0
	add_child(hub)


func _add_storage_container(base: Vector3, tint: Color) -> void:
	# A framed ribbed shipping container, not a single solid box.
	var dark := tint.darkened(0.42)
	var bright := tint.lightened(0.20)
	for x in [-1.28, 1.28]:
		for z in [-0.66, 0.66]:
			_add_visual_box(base + Vector3(x, 0.76, z), Vector3(0.11, 1.52, 0.11), bright)
	for y in [0.08, 1.43]:
		_add_visual_box(base + Vector3(0.0, y, -0.66), Vector3(2.58, 0.10, 0.10), dark)
		_add_visual_box(base + Vector3(0.0, y, 0.66), Vector3(2.58, 0.10, 0.10), dark)
		_add_visual_box(base + Vector3(-1.28, y, 0.0), Vector3(0.10, 0.10, 1.30), dark)
		_add_visual_box(base + Vector3(1.28, y, 0.0), Vector3(0.10, 0.10, 1.30), dark)
	# Narrow corrugations give the long sides a recognizable sheet-metal profile.
	for i in range(17):
		var x := -1.16 + float(i) * 0.145
		_add_visual_box(base + Vector3(x, 0.76, 0.715), Vector3(0.055, 1.22, 0.045), bright if i % 2 == 0 else tint)
		_add_visual_box(base + Vector3(x, 0.76, -0.715), Vector3(0.055, 1.22, 0.045), tint.darkened(0.12))
	# End doors, locking bars and corner castings.
	for x in [-0.54, 0.54]:
		_add_visual_box(base + Vector3(x, 0.76, 0.735), Vector3(1.02, 1.20, 0.035), tint.darkened(0.12))
		_add_visual_box(base + Vector3(x, 0.76, 0.765), Vector3(0.035, 1.08, 0.025), bright)
	for x in [-0.96, 0.96]:
		_add_visual_box(base + Vector3(x, 0.76, 0.79), Vector3(0.045, 1.16, 0.035), dark)
	_add_visual_box(base + Vector3(0.0, 1.56, 0.0), Vector3(2.72, 0.08, 1.48), dark)
	_add_visual_box(base + Vector3(0.0, 0.08, 0.0), Vector3(2.72, 0.12, 1.48), dark)

func _add_yard_barrel(base: Vector3, tint: Color) -> void:
	var barrel := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.28
	mesh.bottom_radius = 0.28
	mesh.height = 0.82
	mesh.radial_segments = 12
	barrel.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.metallic = 0.42
	material.roughness = 0.58
	barrel.material_override = material
	barrel.position = base + Vector3(0.0, 0.41, 0.0)
	add_child(barrel)
	for y in [0.20, 0.62]:
		_add_visual_box(base + Vector3(0.0, y, 0.285), Vector3(0.50, 0.035, 0.025), tint.darkened(0.3))

func _add_pallet_stack(base: Vector3) -> void:
	for y in [0.10, 0.22]:
		for z in [-0.28, 0.0, 0.28]:
			_add_visual_box(base + Vector3(0.0, y, z), Vector3(1.25, 0.08, 0.12), Color(0.48, 0.31, 0.18))
	for x in [-0.48, 0.0, 0.48]:
		_add_visual_box(base + Vector3(x, 0.16, 0.0), Vector3(0.12, 0.18, 0.78), Color(0.34, 0.23, 0.15))


func _add_fence_details() -> void:
	# Modular perimeter bays with load-bearing posts, mesh wires and diagonal braces.
	for z_value in [-6.5, -4.5, -2.5, -0.5, 1.5, 3.5, 5.5]:
		var fence_z: float = float(z_value)
		for x in [-6.88, 6.88]:
			_add_visual_box(Vector3(x, 1.05, fence_z), Vector3(0.16, 2.1, 0.16), Color(0.18, 0.23, 0.23))
			for y in [0.18, 1.92]:
				_add_visual_box(Vector3(x, y, fence_z), Vector3(0.22, 0.09, 0.22), Color(0.48, 0.52, 0.49))
		_add_visual_box(Vector3(0.0, 1.92, fence_z), Vector3(13.8, 0.09, 0.09), Color(0.32, 0.38, 0.37))
		_add_visual_box(Vector3(-6.88, 0.40, fence_z), Vector3(0.09, 0.08, 1.88), Color(0.32, 0.38, 0.37))
		_add_visual_box(Vector3(6.88, 0.40, fence_z), Vector3(0.09, 0.08, 1.88), Color(0.32, 0.38, 0.37))
		for side in [-1.0, 1.0]:
			for j in range(9):
				var wire_z: float = fence_z - 0.84 + float(j) * 0.21
				_add_visual_box(Vector3(side * 6.79, 1.02, wire_z), Vector3(0.035, 1.72, 0.018), Color(0.42, 0.48, 0.47))
			var brace: MeshInstance3D = _add_visual_box(Vector3(side * 6.78, 1.02, fence_z), Vector3(0.06, 1.50, 0.07), Color(0.28, 0.35, 0.35))
			brace.rotation.z = deg_to_rad(25.0 if int((fence_z + 6.5) / 2.0) % 2 == 0 else -25.0)
	_add_visual_box(Vector3(-6.88, 1.34, 0.0), Vector3(0.08, 0.08, 13.5), Color(0.32, 0.38, 0.37))
	_add_visual_box(Vector3(6.88, 1.34, 0.0), Vector3(0.08, 0.08, 13.5), Color(0.32, 0.38, 0.37))

func _add_yard_sign(sign_position: Vector3) -> void:
	var sign := Label3D.new()
	if chinese_font != null:
		sign.font = chinese_font
	sign.text = "废品帝国  ·  分类回收区"
	sign.position = sign_position
	sign.font_size = 34
	sign.modulate = Color(1.0, 0.82, 0.48)
	sign.outline_size = 8
	add_child(sign)



func _add_sorting_station(base: Vector3) -> void:
	# Three open-rim receiving hoppers with distinct material labels.
	var bin_colors := [Color(0.28, 0.42, 0.48), Color(0.66, 0.43, 0.20), Color(0.30, 0.48, 0.34)]
	var bin_labels := ["钢材", "有色金属", "待检零件"]
	for i in range(3):
		var x := base.x + float(i) * 0.92
		var hopper := MeshInstance3D.new()
		var hopper_mesh := CylinderMesh.new()
		hopper_mesh.top_radius = 0.42
		hopper_mesh.bottom_radius = 0.29
		hopper_mesh.height = 0.88
		hopper_mesh.radial_segments = 8
		hopper.mesh = hopper_mesh
		var hopper_mat := StandardMaterial3D.new()
		hopper_mat.albedo_color = bin_colors[i]
		hopper_mat.metallic = 0.32
		hopper_mat.roughness = 0.78
		hopper.material_override = hopper_mat
		hopper.position = Vector3(x, 0.49, base.z)
		add_child(hopper)
		for angle in [0.0, 90.0, 180.0, 270.0]:
			var rim: MeshInstance3D = _add_visual_box(Vector3(x, 0.96, base.z), Vector3(0.82, 0.055, 0.07), bin_colors[i].lightened(0.24))
			rim.rotation_degrees.y = angle
		_add_visual_box(Vector3(x, 0.50, base.z + 0.39), Vector3(0.54, 0.23, 0.035), Color(0.12, 0.17, 0.18))
		var label := Label3D.new()
		if chinese_font != null:
			label.font = chinese_font
		label.text = bin_labels[i]
		label.position = Vector3(x, 0.52, base.z + 0.43)
		label.font_size = 20
		label.modulate = Color(1.0, 0.88, 0.62)
		add_child(label)
	_add_visual_box(base + Vector3(0.92, 0.06, 0.0), Vector3(3.05, 0.12, 0.92), Color(0.22, 0.25, 0.24))


func _add_workbench(base: Vector3) -> void:
	# Steel fabrication bench with lower braces, tool rail, vise and grinder.
	var frame := Color(0.20, 0.25, 0.26)
	var timber := Color(0.39, 0.29, 0.19)
	_add_visual_box(base + Vector3(0.0, 0.86, 0.0), Vector3(2.0, 0.16, 0.96), timber)
	for x in [-0.86, 0.86]:
		for z in [-0.36, 0.36]:
			_add_visual_box(base + Vector3(x, 0.42, z), Vector3(0.12, 0.78, 0.12), frame)
		_add_visual_box(base + Vector3(x, 0.22, 0.0), Vector3(0.12, 0.10, 0.82), Color(0.34, 0.39, 0.39))
	for z in [-0.36, 0.36]:
		_add_visual_box(base + Vector3(0.0, 0.28, z), Vector3(1.72, 0.09, 0.09), frame)
	_add_visual_box(base + Vector3(0.0, 1.02, -0.54), Vector3(2.05, 0.12, 0.10), frame)
	# Pegboard with a row of hanging hand tools.
	_add_visual_box(base + Vector3(0.0, 1.38, -0.49), Vector3(1.82, 0.62, 0.08), Color(0.25, 0.31, 0.31))
	for i in range(7):
		var tool_x := -0.72 + float(i) * 0.24
		_add_visual_box(base + Vector3(tool_x, 1.35, -0.425), Vector3(0.035, 0.34, 0.035), Color(0.68, 0.72, 0.70))
		_add_visual_box(base + Vector3(tool_x, 1.52, -0.425), Vector3(0.13, 0.045, 0.045), Color(0.80, 0.48, 0.18))
	# Bench vise and grinding wheel.
	_add_visual_box(base + Vector3(-0.58, 1.00, 0.02), Vector3(0.34, 0.16, 0.30), Color(0.22, 0.30, 0.32))
	var wheel := MeshInstance3D.new()
	var wheel_mesh := CylinderMesh.new()
	wheel_mesh.top_radius = 0.22
	wheel_mesh.bottom_radius = 0.22
	wheel_mesh.height = 0.12
	wheel_mesh.radial_segments = 20
	wheel.mesh = wheel_mesh
	var wheel_mat := StandardMaterial3D.new()
	wheel_mat.albedo_color = Color(0.42, 0.46, 0.46)
	wheel_mat.metallic = 0.65
	wheel_mat.roughness = 0.62
	wheel.material_override = wheel_mat
	wheel.position = base + Vector3(0.62, 1.12, 0.12)
	wheel.rotation_degrees.z = 90.0
	add_child(wheel)

func _add_tire_stack(base: Vector3) -> void:
	for i in range(3):
		var tire := MeshInstance3D.new()
		var mesh := TorusMesh.new()
		mesh.inner_radius = 0.24
		mesh.outer_radius = 0.43
		mesh.rings = 12
		mesh.ring_segments = 10
		tire.mesh = mesh
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.10, 0.12, 0.13)
		material.roughness = 0.96
		tire.material_override = material
		tire.position = base + Vector3(0.0, 0.43 + float(i) * 0.28, 0.0)
		tire.rotation_degrees.x = 90.0
		add_child(tire)
	_add_visual_box(base + Vector3(0.0, 0.08, 0.0), Vector3(1.05, 0.16, 0.95), Color(0.38, 0.28, 0.19))


func _add_yard_lamp(base: Vector3) -> void:
	var pole := MeshInstance3D.new()
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.045
	pole_mesh.bottom_radius = 0.085
	pole_mesh.height = 3.5
	pole_mesh.radial_segments = 12
	pole.mesh = pole_mesh
	var pole_mat := StandardMaterial3D.new()
	pole_mat.albedo_color = Color(0.20, 0.24, 0.24)
	pole_mat.metallic = 0.72
	pole_mat.roughness = 0.56
	pole.material_override = pole_mat
	pole.position = base + Vector3(0.0, 1.75, 0.0)
	add_child(pole)
	var arm := MeshInstance3D.new()
	var arm_mesh := CylinderMesh.new()
	arm_mesh.top_radius = 0.035
	arm_mesh.bottom_radius = 0.035
	arm_mesh.height = 0.72
	arm_mesh.radial_segments = 10
	arm.mesh = arm_mesh
	arm.material_override = pole_mat
	arm.position = base + Vector3(0.25, 3.38, 0.0)
	arm.rotation_degrees.z = 90.0
	add_child(arm)
	var hood := MeshInstance3D.new()
	var hood_mesh := CylinderMesh.new()
	hood_mesh.top_radius = 0.12
	hood_mesh.bottom_radius = 0.34
	hood_mesh.height = 0.22
	hood_mesh.radial_segments = 12
	hood.mesh = hood_mesh
	var hood_mat := StandardMaterial3D.new()
	hood_mat.albedo_color = Color(0.88, 0.72, 0.36)
	hood_mat.metallic = 0.48
	hood_mat.roughness = 0.42
	hood.material_override = hood_mat
	hood.position = base + Vector3(0.52, 3.34, 0.0)
	add_child(hood)

func _build_generator() -> void:
	_add_static_box(Vector3(0.0, 0.18, 0.0), Vector3(2.2, 0.3, 1.65), Color(0.12, 0.15, 0.16))
	for module_data in MODULES:
		var module_body := StaticBody3D.new()
		module_body.name = str(module_data["id"])
		module_body.set_meta("module_id", str(module_data["id"]))
		module_body.set_meta("module_label", str(module_data["label"]))
		module_body.set_meta("material_name", str(module_data["material"]))
		module_body.set_meta("amount", int(module_data["amount"]))
		module_body.set_meta("hidden_bonus", int(module_data["hidden_bonus"]))
		module_body.set_meta("condition", str(module_data["condition"]))
		module_body.set_meta("base_condition", int({"cover": 72, "engine": 58, "alternator": 86, "radiator": 68}.get(str(module_data["id"]), 65)))
		module_body.set_meta("inspected", false)

		var mesh_instance := MeshInstance3D.new()
		var box_mesh := BoxMesh.new()
		box_mesh.size = module_data["size"]
		mesh_instance.mesh = box_mesh
		var material := StandardMaterial3D.new()
		material.albedo_color = module_data["color"]
		# Stage 3 art baseline: each recoverable module uses a distinct PBR response.
		match str(module_data["id"]):
			"cover":
				material.metallic = 0.28
				material.roughness = 0.72
			"engine":
				material.metallic = 0.68
				material.roughness = 0.62
			"alternator":
				material.metallic = 0.82
				material.roughness = 0.42
			"radiator":
				material.metallic = 0.74
				material.roughness = 0.48
			_:
				material.metallic = 0.35
				material.roughness = 0.68
		mesh_instance.material_override = material
		module_body.add_child(mesh_instance)
		_add_module_details(module_body, str(module_data["id"]), module_data["size"])

		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = module_data["size"]
		collision.shape = shape
		module_body.add_child(collision)
		module_body.position = module_data["position"]
		add_child(module_body)

	_add_generator_frame()
	_add_generator_art_pass()
	_add_generator_mechanical_details()
	var machine_sign := Label3D.new()
	if chinese_font != null:
		machine_sign.font = chinese_font
	machine_sign.text = "旧柴油发电机"
	machine_sign.position = Vector3(0.0, 2.15, 0.0)
	machine_sign.font_size = 42
	machine_sign.modulate = Color(1.0, 0.82, 0.48)
	add_child(machine_sign)

func _add_static_box(box_position: Vector3, box_size: Vector3, box_color: Color) -> void:
	var body := StaticBody3D.new()
	body.position = box_position
	var mesh_instance := MeshInstance3D.new()
	var box_mesh := BoxMesh.new()
	box_mesh.size = box_size
	mesh_instance.mesh = box_mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = box_color
	mesh_instance.material_override = material
	body.add_child(mesh_instance)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = box_size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)



func _add_boundary_collision(boundary_position: Vector3, boundary_size: Vector3) -> void:
	var body := StaticBody3D.new()
	body.position = boundary_position
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = boundary_size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)

func _build_yard_staff() -> void:
	# Two NPC roles complement the player-owned recycling yard.
	_build_staff_character("拆解技师", Vector3(3.15, 0.0, 0.95), "technician")
	_build_staff_character("仓库管理员", Vector3(-4.05, 0.0, 2.35), "warehouse")

func _build_staff_character(role_name: String, world_position: Vector3, role: String) -> void:
	var root := Node3D.new()
	root.name = role
	root.position = world_position
	add_child(root)
	var skin := Color(0.72, 0.53, 0.40)
	var dark := Color(0.12, 0.15, 0.17)
	var torso_color := Color(0.25, 0.29, 0.31)
	var leg_color := Color(0.16, 0.19, 0.20)
	var accent := Color(0.86, 0.39, 0.16)
	var helmet_color := Color(0.88, 0.59, 0.15)
	if role == "warehouse":
		torso_color = Color(0.27, 0.39, 0.29)
		leg_color = Color(0.24, 0.29, 0.28)
		accent = Color(0.75, 0.78, 0.67)
		helmet_color = Color(0.82, 0.84, 0.76)
	_add_character_capsule(root, "左裤腿", Vector3(-0.13, 0.43, 0.0), 0.115, 0.70, leg_color)
	_add_character_capsule(root, "右裤腿", Vector3(0.13, 0.43, 0.0), 0.115, 0.70, leg_color)
	_add_character_box(root, Vector3(-0.13, 0.10, 0.075), Vector3(0.23, 0.18, 0.37), dark)
	_add_character_box(root, Vector3(0.13, 0.10, 0.075), Vector3(0.23, 0.18, 0.37), dark)
	_add_character_capsule(root, "工装上衣", Vector3(0.0, 1.13, 0.0), 0.29, 0.78, torso_color)
	_add_character_sphere(root, "面部", Vector3(0.0, 1.72, 0.0), 0.18, skin)
	var arm_angle := -0.20 if role == "technician" else 0.12
	_add_character_capsule(root, "左袖", Vector3(-0.34, 1.30, 0.02), 0.09, 0.58, torso_color, Vector3(0.0, 0.0, -0.18))
	_add_character_capsule(root, "右袖", Vector3(0.34, 1.30, 0.02), 0.09, 0.58, torso_color, Vector3(0.0, 0.0, arm_angle))
	var glove_color := Color(0.20, 0.22, 0.22) if role == "technician" else Color(0.28, 0.31, 0.28)
	_add_character_sphere(root, "左手套", Vector3(-0.39, 1.02, 0.12), 0.095, glove_color)
	_add_character_sphere(root, "右手套", Vector3(0.39, 1.04, 0.15), 0.095, glove_color)
	if role == "technician":
		_add_character_box(root, Vector3(0.0, 1.17, 0.265), Vector3(0.48, 0.25, 0.045), Color(0.31, 0.34, 0.34))
		_add_character_box(root, Vector3(0.0, 0.83, 0.02), Vector3(0.58, 0.10, 0.34), dark)
		_add_character_box(root, Vector3(-0.29, 0.82, 0.17), Vector3(0.16, 0.22, 0.15), accent)
		_add_character_box(root, Vector3(0.29, 0.82, 0.17), Vector3(0.16, 0.22, 0.15), accent)
		_add_character_box(root, Vector3(-0.13, 0.40, 0.11), Vector3(0.22, 0.16, 0.06), Color(0.35, 0.37, 0.36))
		_add_character_box(root, Vector3(0.13, 0.40, 0.11), Vector3(0.22, 0.16, 0.06), Color(0.35, 0.37, 0.36))
		_add_character_box(root, Vector3(0.0, 1.91, 0.02), Vector3(0.43, 0.12, 0.34), helmet_color)
		_add_character_box(root, Vector3(0.0, 1.84, 0.15), Vector3(0.49, 0.045, 0.38), Color(0.72, 0.43, 0.12))
		_add_character_box(root, Vector3(0.0, 1.69, 0.17), Vector3(0.34, 0.075, 0.035), Color(0.12, 0.16, 0.17))
		_add_character_box(root, Vector3(0.43, 0.80, 0.20), Vector3(0.055, 0.34, 0.055), Color(0.68, 0.70, 0.67))
		_add_character_box(root, Vector3(0.43, 0.96, 0.20), Vector3(0.16, 0.055, 0.055), Color(0.68, 0.70, 0.67))
	else:
		_add_character_box(root, Vector3(-0.15, 1.16, 0.265), Vector3(0.16, 0.46, 0.055), accent)
		_add_character_box(root, Vector3(0.15, 1.16, 0.265), Vector3(0.16, 0.46, 0.055), accent)
		_add_character_box(root, Vector3(0.0, 0.85, 0.02), Vector3(0.54, 0.08, 0.30), dark)
		_add_character_box(root, Vector3(-0.28, 0.88, 0.18), Vector3(0.13, 0.19, 0.13), Color(0.18, 0.24, 0.22))
		_add_character_box(root, Vector3(0.0, 1.26, 0.30), Vector3(0.15, 0.18, 0.035), Color(0.84, 0.86, 0.77))
		_add_character_box(root, Vector3(0.0, 1.28, 0.325), Vector3(0.10, 0.025, 0.012), Color(0.18, 0.25, 0.21))
		_add_character_box(root, Vector3(0.40, 1.06, 0.18), Vector3(0.16, 0.23, 0.045), Color(0.16, 0.22, 0.20))
		_add_character_box(root, Vector3(0.0, 1.91, 0.02), Vector3(0.40, 0.10, 0.32), helmet_color)
		_add_character_box(root, Vector3(0.0, 1.85, 0.14), Vector3(0.46, 0.035, 0.35), Color(0.66, 0.70, 0.61))
		_add_character_box(root, Vector3(0.36, 1.12, 0.25), Vector3(0.25, 0.32, 0.055), Color(0.13, 0.20, 0.22))
		_add_character_box(root, Vector3(0.36, 1.14, 0.285), Vector3(0.19, 0.24, 0.018), Color(0.76, 0.80, 0.72))
	_add_character_box(root, Vector3(-0.20, 1.02, 0.26), Vector3(0.055, 0.30, 0.025), accent.lightened(0.18))
	_add_character_box(root, Vector3(0.20, 1.02, 0.26), Vector3(0.055, 0.30, 0.025), accent.lightened(0.18))
	var nameplate := Label3D.new()
	if chinese_font != null:
		nameplate.font = chinese_font
	nameplate.text = role_name
	nameplate.font_size = 24
	nameplate.modulate = Color(1.0, 0.88, 0.66)
	nameplate.outline_size = 5
	nameplate.position = Vector3(0.0, 2.20, 0.0)
	root.add_child(nameplate)

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.position = Vector3(0.0, 0.9, 4.8)
	add_child(player)

	var capsule_collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.34
	capsule.height = 1.8
	capsule_collision.shape = capsule
	player.add_child(capsule_collision)

	_build_player_visual()

	camera = Camera3D.new()
	camera.position = Vector3(0.0, camera_target_height, camera_zoom)
	camera.rotation.x = deg_to_rad(-18.0)
	camera.current = true
	player.add_child(camera)

	interaction_ray = RayCast3D.new()
	interaction_ray.target_position = Vector3(0.0, 0.0, -8.0)
	interaction_ray.enabled = true
	camera.add_child(interaction_ray)


func _add_module_detail_box(parent: Node3D, local_position: Vector3, box_size: Vector3, box_color: Color) -> void:
	var detail := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = box_size
	detail.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = box_color
	material.metallic = 0.45
	detail.material_override = material
	detail.position = local_position
	parent.add_child(detail)

func _add_module_details(parent: Node3D, module_id: String, module_size: Vector3) -> void:
	var dark := Color(0.12, 0.15, 0.16)
	var steel := Color(0.68, 0.72, 0.70)
	match module_id:
		"cover":
			# Pressed service-panel ribs, rolled edges and visible fasteners.
			for i in range(5):
				_add_module_detail_box(parent, Vector3(0.0, -0.28 + i * 0.13, module_size.z * 0.5 + 0.012), Vector3(0.92, 0.035, 0.025), dark)
			_add_module_detail_box(parent, Vector3(-0.62, 0.0, module_size.z * 0.5 + 0.02), Vector3(0.08, 0.62, 0.035), steel)
			for x in [-0.68, 0.68]:
				for y in [-0.34, 0.34]:
					_add_module_detail_cylinder(parent, Vector3(x, y, module_size.z * 0.5 + 0.045), 0.035, 0.025, steel, 12, 90.0)
		"engine":
			# Three recognizable cylinder-head caps rise above the cast block.
			for x in [-0.30, 0.0, 0.30]:
				_add_module_detail_cylinder(parent, Vector3(x, module_size.y * 0.5 + 0.035, -0.02), 0.115, 0.12, Color(0.42, 0.46, 0.46), 16, 0.0)
				for fin in range(3):
					_add_module_detail_cylinder(parent, Vector3(x, module_size.y * 0.5 + 0.09 + float(fin) * 0.035, -0.02), 0.13, 0.018, steel, 16, 0.0)
			# Deep cast-metal cooling ribs on both visible sides.
			for side in [-1.0, 1.0]:
				for fin in range(5):
					_add_module_detail_box(parent, Vector3(side * (module_size.x * 0.5 + 0.018), -0.20 + float(fin) * 0.095, 0.0), Vector3(0.045, 0.045, 0.60), dark)
			_add_module_detail_box(parent, Vector3(0.0, -module_size.y * 0.5 - 0.04, 0.0), Vector3(0.72, 0.08, 0.56), dark)
			_add_module_detail_cylinder(parent, Vector3(0.0, 0.02, module_size.z * 0.5 + 0.055), 0.16, 0.10, Color(0.25, 0.30, 0.31), 20, 90.0)
		"alternator":
			# Rounded alternator casing, end bell, shaft and exposed copper winding bands.
			_add_module_detail_cylinder(parent, Vector3.ZERO, 0.205, 0.50, Color(0.25, 0.30, 0.32), 20, 90.0)
			_add_module_detail_cylinder(parent, Vector3(0.0, 0.0, module_size.z * 0.5 + 0.045), 0.16, 0.10, steel, 20, 90.0)
			_add_module_detail_cylinder(parent, Vector3(0.0, 0.0, module_size.z * 0.5 + 0.105), 0.075, 0.12, Color(0.72, 0.48, 0.24), 16, 90.0)
			for ring in range(4):
				_add_module_detail_cylinder(parent, Vector3(0.0, 0.0, -0.16 + float(ring) * 0.105), 0.218, 0.025, Color(0.70, 0.34, 0.16), 20, 90.0)
		"radiator":
			# Dense aluminium cooling fins with top/bottom tanks and side rails.
			for i in range(13):
				var fin_x := -module_size.x * 0.43 + float(i) * module_size.x * 0.071
				_add_module_detail_box(parent, Vector3(fin_x, 0.0, module_size.z * 0.5 + 0.018), Vector3(0.018, 0.53, 0.035), dark)
			_add_module_detail_box(parent, Vector3(0.0, module_size.y * 0.5 - 0.045, module_size.z * 0.5 + 0.035), Vector3(module_size.x * 0.92, 0.07, 0.07), Color(0.70, 0.76, 0.76))
			_add_module_detail_box(parent, Vector3(0.0, -module_size.y * 0.5 + 0.045, module_size.z * 0.5 + 0.035), Vector3(module_size.x * 0.92, 0.07, 0.07), Color(0.70, 0.76, 0.76))
			for x in [-module_size.x * 0.48, module_size.x * 0.48]:
				_add_module_detail_box(parent, Vector3(x, 0.0, module_size.z * 0.5 + 0.045), Vector3(0.045, module_size.y * 0.94, 0.075), steel)

func _add_module_detail_cylinder(parent: Node3D, local_position: Vector3, radius: float, depth: float, tint: Color, segments: int = 16, rotation_x: float = 0.0) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = depth
	mesh.radial_segments = segments
	instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.metallic = 0.72
	material.roughness = 0.48
	instance.material_override = material
	instance.position = local_position
	instance.rotation_degrees.x = rotation_x
	parent.add_child(instance)
	return instance


func _add_visual_box(box_position: Vector3, box_size: Vector3, box_color: Color) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	var box_mesh := BoxMesh.new()
	box_mesh.size = box_size
	mesh_instance.mesh = box_mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = box_color
	material.metallic = 0.35
	mesh_instance.material_override = material
	mesh_instance.position = box_position
	add_child(mesh_instance)
	return mesh_instance

func _add_generator_frame() -> void:
	var frame_color := Color(0.17, 0.20, 0.20)
	for x in [-1.05, 1.05]:
		_add_visual_box(Vector3(x, 0.58, 0.0), Vector3(0.10, 0.82, 1.72), frame_color)
		_add_visual_box(Vector3(x, 0.22, 0.0), Vector3(0.22, 0.10, 1.92), Color(0.48, 0.38, 0.20))
	_add_visual_box(Vector3(0.0, 0.35, 0.82), Vector3(1.85, 0.12, 0.10), frame_color)
	_add_visual_box(Vector3(0.0, 0.35, -0.82), Vector3(1.85, 0.12, 0.10), frame_color)
	_add_visual_box(Vector3(0.0, 1.78, -0.30), Vector3(0.12, 0.72, 0.12), Color(0.30, 0.33, 0.33))
	_add_visual_box(Vector3(0.0, 2.16, -0.30), Vector3(0.22, 0.12, 0.22), Color(0.45, 0.48, 0.46))

func _build_player_visual() -> void:
	var body_root := Node3D.new()
	body_root.name = "VisualBody"
	body_root.position.y = -0.9
	player.add_child(body_root)
	torso_visual = Node3D.new()
	torso_visual.name = "TorsoAnimated"
	torso_visual.position = Vector3(0.0, 1.02, 0.0)
	body_root.add_child(torso_visual)
	_add_character_capsule(torso_visual, "工作服", Vector3.ZERO, 0.28, 0.78, Color(0.16, 0.30, 0.38))
	_add_character_sphere(body_root, "头部", Vector3(0.0, 1.62, 0.0), 0.19, Color(0.78, 0.61, 0.46))
	left_arm_pivot = _add_animated_limb(body_root, "左臂", Vector3(-0.34, 1.32, 0.0), 0.095, 0.58, Color(0.18, 0.34, 0.42), true)
	right_arm_pivot = _add_animated_limb(body_root, "右臂", Vector3(0.34, 1.32, 0.0), 0.095, 0.58, Color(0.18, 0.34, 0.42), true)
	tool_visual = Node3D.new()
	tool_visual.name = "活动扳手"
	tool_visual.position = Vector3(0.0, -0.49, 0.11)
	right_arm_pivot.add_child(tool_visual)
	_add_character_box(tool_visual, Vector3(0.0, -0.06, 0.0), Vector3(0.075, 0.40, 0.075), Color(0.68, 0.40, 0.16))
	_add_character_box(tool_visual, Vector3(0.0, 0.16, 0.0), Vector3(0.24, 0.075, 0.075), Color(0.72, 0.76, 0.73))
	_add_character_box(tool_visual, Vector3(-0.085, 0.205, 0.0), Vector3(0.07, 0.12, 0.075), Color(0.72, 0.76, 0.73))
	left_leg_pivot = _add_animated_limb(body_root, "左腿", Vector3(-0.13, 0.78, 0.0), 0.12, 0.72, Color(0.12, 0.16, 0.19), false)
	right_leg_pivot = _add_animated_limb(body_root, "右腿", Vector3(0.13, 0.78, 0.0), 0.12, 0.72, Color(0.12, 0.16, 0.19), false)
	_add_character_box(body_root, Vector3(0.0, 1.34, 0.23), Vector3(0.30, 0.10, 0.035), Color(0.86, 0.66, 0.20))
	_add_character_sphere(body_root, "安全帽", Vector3(0.0, 1.77, 0.0), 0.22, Color(0.94, 0.66, 0.12))
	var helmet_brim := MeshInstance3D.new()
	var brim_mesh := CylinderMesh.new()
	brim_mesh.top_radius = 0.22
	brim_mesh.bottom_radius = 0.25
	brim_mesh.height = 0.045
	helmet_brim.mesh = brim_mesh
	var brim_material := StandardMaterial3D.new()
	brim_material.albedo_color = Color(0.98, 0.72, 0.16)
	helmet_brim.material_override = brim_material
	helmet_brim.position = Vector3(0.0, 1.68, 0.0)
	body_root.add_child(helmet_brim)
	# Workwear upgrades: reflective safety bands, stitched panels, gloves, boots and tool gear.
	_add_character_box(body_root, Vector3(0.0, 1.12, 0.285), Vector3(0.48, 0.075, 0.035), Color(0.94, 0.72, 0.18))
	_add_character_box(body_root, Vector3(0.0, 0.88, 0.285), Vector3(0.48, 0.065, 0.035), Color(0.94, 0.72, 0.18))
	_add_character_box(body_root, Vector3(-0.19, 1.22, 0.245), Vector3(0.055, 0.25, 0.025), Color(0.86, 0.89, 0.78))
	_add_character_box(body_root, Vector3(0.19, 1.22, 0.245), Vector3(0.055, 0.25, 0.025), Color(0.86, 0.89, 0.78))
	_add_character_box(body_root, Vector3(0.0, 1.02, 0.30), Vector3(0.12, 0.22, 0.035), Color(0.12, 0.20, 0.24))
	_add_character_box(body_root, Vector3(-0.22, 0.92, 0.18), Vector3(0.16, 0.22, 0.12), Color(0.12, 0.18, 0.20))
	_add_character_box(body_root, Vector3(0.22, 0.92, 0.18), Vector3(0.16, 0.22, 0.12), Color(0.12, 0.18, 0.20))
	_add_character_box(body_root, Vector3(-0.22, 0.88, 0.245), Vector3(0.12, 0.14, 0.035), Color(0.64, 0.39, 0.18))
	_add_character_box(body_root, Vector3(0.22, 0.88, 0.245), Vector3(0.12, 0.14, 0.035), Color(0.64, 0.39, 0.18))

	# Tailored jacket: collar, zipper, chest pockets, reinforced seams and company patch.
	_add_character_box(body_root, Vector3(-0.105, 1.385, 0.245), Vector3(0.16, 0.10, 0.055), Color(0.10, 0.20, 0.25))
	_add_character_box(body_root, Vector3(0.105, 1.385, 0.245), Vector3(0.16, 0.10, 0.055), Color(0.10, 0.20, 0.25))
	_add_character_box(body_root, Vector3(0.0, 1.17, 0.305), Vector3(0.018, 0.34, 0.018), Color(0.72, 0.78, 0.75))
	_add_character_box(body_root, Vector3(-0.16, 1.27, 0.294), Vector3(0.13, 0.13, 0.035), Color(0.12, 0.23, 0.28))
	_add_character_box(body_root, Vector3(0.16, 1.27, 0.294), Vector3(0.13, 0.13, 0.035), Color(0.12, 0.23, 0.28))
	_add_character_box(body_root, Vector3(-0.16, 1.30, 0.316), Vector3(0.11, 0.018, 0.012), Color(0.88, 0.69, 0.22))
	_add_character_box(body_root, Vector3(0.16, 1.30, 0.316), Vector3(0.11, 0.018, 0.012), Color(0.88, 0.69, 0.22))
	_add_character_box(body_root, Vector3(-0.255, 1.18, 0.08), Vector3(0.09, 0.22, 0.20), Color(0.12, 0.23, 0.28))
	_add_character_box(body_root, Vector3(0.255, 1.18, 0.08), Vector3(0.09, 0.22, 0.20), Color(0.12, 0.23, 0.28))
	# Work belt, radio, buckle and clipped utility pouch.
	_add_character_box(body_root, Vector3(0.0, 0.78, 0.02), Vector3(0.54, 0.09, 0.34), Color(0.08, 0.11, 0.12))
	_add_character_box(body_root, Vector3(0.0, 0.78, 0.205), Vector3(0.13, 0.085, 0.035), Color(0.72, 0.57, 0.25))
	_add_character_box(body_root, Vector3(-0.29, 1.23, 0.12), Vector3(0.11, 0.20, 0.12), Color(0.10, 0.15, 0.17))
	_add_character_box(body_root, Vector3(-0.29, 1.34, 0.12), Vector3(0.08, 0.035, 0.09), Color(0.78, 0.58, 0.20))
	_add_character_box(body_root, Vector3(0.29, 0.80, 0.13), Vector3(0.14, 0.22, 0.16), Color(0.48, 0.29, 0.16))
	_add_character_box(body_root, Vector3(0.29, 0.80, 0.22), Vector3(0.12, 0.035, 0.025), Color(0.78, 0.62, 0.30))
	# Helmet details and hearing protection make the safety equipment read clearly.
	_add_character_box(body_root, Vector3(0.0, 1.79, 0.205), Vector3(0.16, 0.055, 0.035), Color(0.98, 0.80, 0.28))
	_add_character_box(body_root, Vector3(-0.205, 1.66, 0.0), Vector3(0.055, 0.17, 0.13), Color(0.88, 0.60, 0.12))
	_add_character_box(body_root, Vector3(0.205, 1.66, 0.0), Vector3(0.055, 0.17, 0.13), Color(0.88, 0.60, 0.12))
	_add_character_box(body_root, Vector3(0.0, 1.58, 0.175), Vector3(0.10, 0.045, 0.035), Color(0.36, 0.20, 0.16))
	# Face definition: nose, ears and a subtle mouth line.
	_add_character_sphere(body_root, "鼻梁", Vector3(0.0, 1.61, 0.195), 0.035, Color(0.72, 0.52, 0.40))
	_add_character_sphere(body_root, "左耳", Vector3(-0.19, 1.62, 0.0), 0.045, Color(0.72, 0.52, 0.40))
	_add_character_sphere(body_root, "右耳", Vector3(0.19, 1.62, 0.0), 0.045, Color(0.72, 0.52, 0.40))
	_add_character_box(body_root, Vector3(0.0, 1.55, 0.178), Vector3(0.075, 0.012, 0.018), Color(0.36, 0.20, 0.17))
	# Reinforced knee guards and boot soles are attached to the animated legs.
	_add_character_box(left_leg_pivot, Vector3(0.0, -0.27, 0.105), Vector3(0.22, 0.18, 0.055), Color(0.25, 0.31, 0.32))
	_add_character_box(right_leg_pivot, Vector3(0.0, -0.27, 0.105), Vector3(0.22, 0.18, 0.055), Color(0.25, 0.31, 0.32))
	_add_character_box(left_leg_pivot, Vector3(0.0, -0.41, 0.19), Vector3(0.20, 0.035, 0.045), Color(0.68, 0.55, 0.30))
	_add_character_box(right_leg_pivot, Vector3(0.0, -0.41, 0.19), Vector3(0.20, 0.035, 0.045), Color(0.68, 0.55, 0.30))
	_add_character_box(body_root, Vector3(0.0, 1.88, 0.02), Vector3(0.12, 0.08, 0.10), Color(0.96, 0.78, 0.28))
	_add_character_box(body_root, Vector3(0.0, 1.68, 0.18), Vector3(0.035, 0.16, 0.025), Color(0.28, 0.30, 0.28))
	_add_character_sphere(body_root, "左眼", Vector3(-0.07, 1.64, 0.17), 0.022, Color(0.12, 0.13, 0.13))
	_add_character_sphere(body_root, "右眼", Vector3(0.07, 1.64, 0.17), 0.022, Color(0.12, 0.13, 0.13))


func _add_animated_limb(parent: Node3D, part_name: String, pivot_position: Vector3, radius: float, height: float, tint: Color, is_arm: bool) -> Node3D:
	var pivot := Node3D.new()
	pivot.name = part_name + "动画轴"
	pivot.position = pivot_position
	parent.add_child(pivot)
	var part := MeshInstance3D.new()
	part.name = part_name
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	part.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.roughness = 0.82
	part.material_override = material
	part.position.y = -height * 0.34
	pivot.add_child(part)
	if is_arm:
		var glove := MeshInstance3D.new()
		var glove_mesh := SphereMesh.new()
		glove_mesh.radius = 0.105
		glove_mesh.height = 0.21
		glove.mesh = glove_mesh
		var glove_material := StandardMaterial3D.new()
		glove_material.albedo_color = Color(0.72, 0.48, 0.20)
		glove.material_override = glove_material
		glove.position.y = -height * 0.78
		pivot.add_child(glove)
		var cuff := MeshInstance3D.new()
		var cuff_mesh := CylinderMesh.new()
		cuff_mesh.top_radius = radius * 1.08
		cuff_mesh.bottom_radius = radius * 1.08
		cuff_mesh.height = 0.075
		cuff.mesh = cuff_mesh
		var cuff_material := StandardMaterial3D.new()
		cuff_material.albedo_color = Color(0.91, 0.70, 0.20)
		cuff.material_override = cuff_material
		cuff.position.y = -height * 0.66
		pivot.add_child(cuff)
		var sleeve_band := MeshInstance3D.new()
		var band_mesh := BoxMesh.new()
		band_mesh.size = Vector3(radius * 2.15, 0.065, 0.07)
		sleeve_band.mesh = band_mesh
		sleeve_band.position = Vector3(0.0, -height * 0.20, radius * 0.78)
		var band_material := StandardMaterial3D.new()
		band_material.albedo_color = Color(0.94, 0.73, 0.20)
		sleeve_band.material_override = band_material
		pivot.add_child(sleeve_band)
	else:
		var boot := MeshInstance3D.new()
		var boot_mesh := BoxMesh.new()
		boot_mesh.size = Vector3(0.25, 0.22, 0.38)
		boot.mesh = boot_mesh
		var boot_material := StandardMaterial3D.new()
		boot_material.albedo_color = Color(0.10, 0.13, 0.15)
		boot.material_override = boot_material
		boot.position = Vector3(0.0, -height * 0.90, 0.07)
		pivot.add_child(boot)
	return pivot

func _add_character_capsule(parent: Node3D, part_name: String, part_position: Vector3, radius: float, height: float, tint: Color, rotation_degrees: Vector3 = Vector3.ZERO) -> void:
	var part := MeshInstance3D.new()
	part.name = part_name
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	part.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.roughness = 0.82
	part.material_override = material
	part.position = part_position
	part.rotation_degrees = rotation_degrees
	parent.add_child(part)

func _process(delta: float) -> void:
	if not is_instance_valid(player):
		return
	animation_clock += delta
	action_animation_time = maxf(0.0, action_animation_time - delta)
	var planar_speed := Vector2(player.velocity.x, player.velocity.z).length()
	var walk_amount := clampf(planar_speed / 4.2, 0.0, 1.0)
	var walk_phase := animation_clock * 9.5
	var leg_swing := sin(walk_phase) * 0.62 * walk_amount
	var arm_swing := sin(walk_phase + PI) * 0.48 * walk_amount
	var action_blend := 1.0 if action_animation_time > 0.0 else 0.0
	if is_instance_valid(left_leg_pivot):
		left_leg_pivot.rotation.x = lerpf(left_leg_pivot.rotation.x, leg_swing, minf(1.0, delta * 12.0))
	if is_instance_valid(right_leg_pivot):
		right_leg_pivot.rotation.x = lerpf(right_leg_pivot.rotation.x, -leg_swing, minf(1.0, delta * 12.0))
	if is_instance_valid(left_arm_pivot):
		left_arm_pivot.rotation.x = lerpf(left_arm_pivot.rotation.x, arm_swing - action_blend * 0.85, minf(1.0, delta * 10.0))
	if is_instance_valid(right_arm_pivot):
		right_arm_pivot.rotation.x = lerpf(right_arm_pivot.rotation.x, -arm_swing - action_blend * 0.85, minf(1.0, delta * 10.0))
	if is_instance_valid(torso_visual):
		var breathing := sin(animation_clock * 2.2) * 0.012
		torso_visual.position.y = lerpf(torso_visual.position.y, 1.02 + breathing - action_blend * 0.07, minf(1.0, delta * 8.0))
	if is_instance_valid(tool_visual):
		tool_visual.visible = action_blend > 0.05
		tool_visual.rotation.z = lerpf(tool_visual.rotation.z, -0.55 if action_blend > 0.05 else 0.0, minf(1.0, delta * 12.0))

func _add_character_sphere(parent: Node3D, part_name: String, part_position: Vector3, radius: float, tint: Color) -> void:
	var part := MeshInstance3D.new()
	part.name = part_name
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	part.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	part.material_override = material
	part.position = part_position
	parent.add_child(part)

func _add_character_box(parent: Node3D, part_position: Vector3, box_size: Vector3, tint: Color) -> void:
	var part := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = box_size
	part.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	part.material_override = material
	part.position = part_position
	parent.add_child(part)

func _build_interface() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var ui_root := Control.new()
	ui_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if chinese_font != null:
		var ui_theme := Theme.new()
		ui_theme.default_font = chinese_font
		ui_root.theme = ui_theme
	layer.add_child(ui_root)

	var panel := PanelContainer.new()
	panel.anchor_left = 0.0
	panel.anchor_top = 0.0
	panel.anchor_right = 0.0
	panel.anchor_bottom = 0.0
	panel.offset_left = 18.0
	panel.offset_top = 18.0
	panel.offset_right = 358.0
	panel.offset_bottom = minf(620.0, get_viewport().get_visible_rect().size.y * 0.70)
	ui_root.add_child(panel)

	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)

	var layout := VBoxContainer.new()
	layout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(layout)

	var heading := Label.new()
	heading.text = "废品帝国  |  原型 01"
	heading.add_theme_font_size_override("font_size", 22)
	layout.add_child(heading)

	art_style_label = Label.new()
	art_style_label.text = "美术对比：A 真实工业风"
	art_style_label.add_theme_font_size_override("font_size", 16)
	layout.add_child(art_style_label)
	var style_row := HBoxContainer.new()
	style_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.add_child(style_row)
	for style_data in [
		{"id": "A", "caption": "A 真实工业"},
		{"id": "B", "caption": "B 明亮现代"},
		{"id": "C", "caption": "C 废旧粗犷"}
	]:
		var style_button := Button.new()
		style_button.text = str(style_data["caption"])
		style_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		style_button.pressed.connect(_apply_art_style.bind(str(style_data["id"])))
		style_row.add_child(style_button)
		art_style_buttons[str(style_data["id"])] = style_button

	cash_label = Label.new()
	layout.add_child(cash_label)
	inventory_label = Label.new()
	layout.add_child(inventory_label)
	transaction_label = Label.new()
	transaction_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(transaction_label)
	status_label = Label.new()
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(status_label)

	dismantle_button = Button.new()
	dismantle_button.text = "完整拆解为二手零件"
	dismantle_button.disabled = true
	dismantle_button.pressed.connect(_dismantle_target)
	layout.add_child(dismantle_button)
	material_recovery_button = Button.new()
	material_recovery_button.text = "破坏性拆解为材料"
	material_recovery_button.disabled = true
	material_recovery_button.pressed.connect(_recover_material_target)
	layout.add_child(material_recovery_button)

	inspect_button = Button.new()
	inspect_button.text = "检测隐藏价值"
	inspect_button.disabled = true
	inspect_button.pressed.connect(_inspect_target)
	layout.add_child(inspect_button)

	var next_part_button := Button.new()
	next_part_button.text = "切换下一个部件"
	next_part_button.pressed.connect(_select_next_part)
	layout.add_child(next_part_button)

	whole_sale_button = Button.new()
	whole_sale_button.text = "整机出售（预计 $300）"
	whole_sale_button.pressed.connect(_sell_generator_whole)
	layout.add_child(whole_sale_button)
	part_sale_button = Button.new()
	part_sale_button.text = "出售全部二手零件"
	part_sale_button.pressed.connect(_sell_all_parts)
	layout.add_child(part_sale_button)
	var sell_button := Button.new()
	sell_button.text = "出售全部回收材料"
	sell_button.pressed.connect(_sell_all_salvage)
	layout.add_child(sell_button)
	upgrade_tool_button = Button.new()
	upgrade_tool_button.text = "升级拆解工具"
	upgrade_tool_button.pressed.connect(_upgrade_tool)
	layout.add_child(upgrade_tool_button)

	var save_button := Button.new()
	save_button.text = "保存游戏"
	save_button.pressed.connect(_save_game)
	layout.add_child(save_button)

	var movement_panel := VBoxContainer.new()
	movement_panel.anchor_left = 0.0
	movement_panel.anchor_top = 1.0
	movement_panel.anchor_right = 0.0
	movement_panel.anchor_bottom = 1.0
	movement_panel.offset_left = 18.0
	movement_panel.offset_top = -190.0
	movement_panel.offset_right = 178.0
	movement_panel.offset_bottom = -16.0
	ui_root.add_child(movement_panel)
	var forward_button := Button.new()
	forward_button.text = "▲  前进"
	forward_button.custom_minimum_size = Vector2(150.0, 42.0)
	forward_button.button_down.connect(_set_move_input.bind("forward", true))
	forward_button.button_up.connect(_set_move_input.bind("forward", false))
	movement_panel.add_child(forward_button)
	var horizontal_buttons := HBoxContainer.new()
	movement_panel.add_child(horizontal_buttons)
	var left_button := Button.new()
	left_button.text = "◀ 左移"
	left_button.custom_minimum_size = Vector2(72.0, 42.0)
	left_button.button_down.connect(_set_move_input.bind("left", true))
	left_button.button_up.connect(_set_move_input.bind("left", false))
	horizontal_buttons.add_child(left_button)
	var right_button := Button.new()
	right_button.text = "右移 ▶"
	right_button.custom_minimum_size = Vector2(78.0, 42.0)
	right_button.button_down.connect(_set_move_input.bind("right", true))
	right_button.button_up.connect(_set_move_input.bind("right", false))
	horizontal_buttons.add_child(right_button)
	var backward_button := Button.new()
	backward_button.text = "▼  后退"
	backward_button.custom_minimum_size = Vector2(150.0, 42.0)
	backward_button.button_down.connect(_set_move_input.bind("backward", true))
	backward_button.button_up.connect(_set_move_input.bind("backward", false))
	movement_panel.add_child(backward_button)

	prompt_label = Label.new()
	prompt_label.anchor_left = 0.5
	prompt_label.anchor_top = 1.0
	prompt_label.anchor_right = 0.5
	prompt_label.anchor_bottom = 1.0
	prompt_label.offset_left = -minf(340.0, get_viewport().get_visible_rect().size.x * 0.42)
	prompt_label.offset_top = -76.0
	prompt_label.offset_right = minf(340.0, get_viewport().get_visible_rect().size.x * 0.42)
	prompt_label.offset_bottom = -22.0
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_label.add_theme_font_size_override("font_size", 21)
	ui_root.add_child(prompt_label)

func _input(event: InputEvent) -> void:
	# Handle camera input before UI controls so web builds do not lose drag events.
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_MIDDLE:
			camera_dragging = event.pressed
			get_viewport().set_input_as_handled()
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
			camera_zoom = maxf(4.0, camera_zoom - 0.55)
			camera.position.z = camera_zoom
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			camera_zoom = minf(10.0, camera_zoom + 0.55)
			camera.position.z = camera_zoom
	elif event is InputEventMouseMotion and camera_dragging:
		_rotate_camera(event.relative)
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag:
		# Touch gestures over UI controls must not rotate the world camera.
		if get_viewport().gui_get_hovered_control() == null:
			_rotate_camera(event.relative)
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_E:
			_dismantle_target()
		elif event.keycode == KEY_ESCAPE:
			camera_dragging = false
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _rotate_camera(relative_motion: Vector2) -> void:
	player.rotate_y(-relative_motion.x * 0.0032)
	camera.rotation.x = clampf(camera.rotation.x - relative_motion.y * 0.0025, deg_to_rad(-58.0), deg_to_rad(-7.0))

func _physics_process(delta: float) -> void:
	var input_vector := Vector2.ZERO
	input_vector.x = Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
	input_vector.y = Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
	if move_left:
		input_vector.x -= 1.0
	if move_right:
		input_vector.x += 1.0
	if move_forward:
		input_vector.y -= 1.0
	if move_backward:
		input_vector.y += 1.0
	if Input.is_key_pressed(KEY_W):
		input_vector.y -= 1.0
	if Input.is_key_pressed(KEY_S):
		input_vector.y += 1.0
	if Input.is_key_pressed(KEY_A):
		input_vector.x -= 1.0
	if Input.is_key_pressed(KEY_D):
		input_vector.x += 1.0
	input_vector = input_vector.normalized()

	var move_direction := player.global_transform.basis * Vector3(input_vector.x, 0.0, input_vector.y)
	move_direction.y = 0.0
	move_direction = move_direction.normalized()
	player.velocity.x = move_direction.x * 4.2
	player.velocity.z = move_direction.z * 4.2
	if not player.is_on_floor():
		player.velocity.y -= 20.0 * delta
	else:
		player.velocity.y = 0.0
	player.move_and_slide()
	var moving := input_vector.length() > 0.05
	var visual_body := player.get_node_or_null("VisualBody") as Node3D
	if visual_body != null:
		var target_lean := -input_vector.x * 0.06 if moving else 0.0
		visual_body.rotation.z = lerpf(visual_body.rotation.z, target_lean, minf(1.0, delta * 7.0))

	interaction_ray.force_raycast_update()
	target_module = null
	if not manual_target_id.is_empty():
		var selected_node := get_node_or_null(NodePath(manual_target_id))
		if selected_node is StaticBody3D and not removed_modules.has(manual_target_id):
			target_module = selected_node as StaticBody3D
	if not is_instance_valid(target_module) and interaction_ray.is_colliding():
		var collider := interaction_ray.get_collider()
		if collider is StaticBody3D and collider.has_meta("module_id"):
			target_module = collider as StaticBody3D

	if is_instance_valid(target_module):
		prompt_label.text = "当前目标：" + _display_module(str(target_module.get_meta("module_label"))) + "  |  按住鼠标中键拖动旋转 / 触屏拖动旋转 / 滚轮缩放 / 点击检测或拆解"
		dismantle_button.disabled = generator_sold
		material_recovery_button.disabled = generator_sold
		inspect_button.disabled = inspected_modules.has(str(target_module.get_meta("module_id"))) or generator_sold
	else:
		prompt_label.text = "按住鼠标中键拖动：旋转视角 | 触屏拖动：旋转视角 | 滚轮：缩放镜头 | 点击方向键移动 | 切换下一个部件"
		dismantle_button.disabled = true
		material_recovery_button.disabled = true
		inspect_button.disabled = true

func _dismantle_target() -> void:
	if not is_instance_valid(target_module) or generator_sold:
		return
	var module_id := str(target_module.get_meta("module_id"))
	if removed_modules.has(module_id):
		return
	var sequence_penalty := 0
	if module_id != "cover" and not removed_modules.has("cover"):
		sequence_penalty = 18
	var health := int(target_module.get_meta("base_condition"))
	var integrity := clampi(health + tool_level * 5 - sequence_penalty, 25, 100)
	var material_name := str(target_module.get_meta("material_name"))
	var base_value := int(target_module.get_meta("amount")) * int(MATERIAL_PRICES.get(material_name, 0))
	var bonus := int(target_module.get_meta("hidden_bonus")) if inspected_modules.has(module_id) else 0
	var part_value := int(round(float(base_value + bonus * int(MATERIAL_PRICES.get(material_name, 0))) * (0.75 + float(integrity) * 0.005)))
	parts_inventory[module_id] = {"label": str(target_module.get_meta("module_label")), "material": material_name, "integrity": integrity, "value": part_value}
	module_integrity[module_id] = integrity
	removed_modules.append(module_id)
	action_animation_time = maxf(0.25, 0.72 - float(tool_level) * 0.12)
	var label := str(target_module.get_meta("module_label"))
	var detached_part := target_module
	target_module = null
	var detach_tween := create_tween()
	detach_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	detach_tween.tween_property(detached_part, "position", detached_part.position + Vector3(0.0, 0.38, 0.0), 0.38)
	detach_tween.parallel().tween_property(detached_part, "rotation", detached_part.rotation + Vector3(0.18, 0.32, 0.12), 0.38)
	detach_tween.tween_callback(Callable(detached_part, "queue_free"))
	var note := "拆解顺序正确，零件得到保护。" if sequence_penalty == 0 else "未先拆外壳，内部零件完整度 -18%。"
	status_label.text = "完整拆解：%s\n完整度 %d%% | 二手估值 $%d\n%s" % [_display_module(label), integrity, part_value, note]
	status_label.add_theme_color_override("font_color", Color(0.45, 0.95, 0.62))
	_record_transaction("拆下%s：完整度 %d%%，估值 $%d" % [_display_module(label), integrity, part_value])
	_refresh_interface()
	_save_game(false)

func _recover_material_target() -> void:
	if not is_instance_valid(target_module) or generator_sold:
		return
	var module_id := str(target_module.get_meta("module_id"))
	if removed_modules.has(module_id):
		return
	var material_name := str(target_module.get_meta("material_name"))
	var amount := int(target_module.get_meta("amount"))
	if inspected_modules.has(module_id):
		amount += int(target_module.get_meta("hidden_bonus"))
	inventory[material_name] = int(inventory.get(material_name, 0)) + amount
	removed_modules.append(module_id)
	var label := str(target_module.get_meta("module_label"))
	var value := amount * int(MATERIAL_PRICES.get(material_name, 0))
	target_module.queue_free()
	target_module = null
	status_label.text = "材料回收：%s\n获得 %d 单位%s，估值 $%d" % [_display_module(label), amount, _display_material(material_name), value]
	status_label.add_theme_color_override("font_color", Color(0.45, 0.95, 0.62))
	_record_transaction("回收%s：%d单位%s，估值 $%d" % [_display_module(label), amount, _display_material(material_name), value])
	_refresh_interface()
	_save_game(false)

func _get_inventory_value() -> int:
	var total := 0
	for material_name in inventory.keys():
		total += int(inventory[material_name]) * int(MATERIAL_PRICES.get(material_name, 0))
	return total

func _get_parts_value() -> int:
	var total := 0
	for part_id in parts_inventory.keys():
		var data: Dictionary = parts_inventory[part_id]
		total += int(data.get("value", 0))
	return total

func _sell_all_parts() -> void:
	var earned := _get_parts_value()
	if earned <= 0:
		status_label.text = "目前没有可出售的二手零件。"
		return
	cash += earned
	parts_inventory.clear()
	status_label.text = "二手零件出售：收入 $%d | 当前资金 $%d" % [earned, cash]
	status_label.add_theme_color_override("font_color", Color(0.45, 0.95, 0.62))
	var profit_delta := earned
	if not asset_cost_booked:
		profit_delta -= generator_purchase_cost
		asset_cost_booked = true
	_record_transaction("出售二手零件：收入 $%d，计入设备成本后收益 $%d" % [earned, profit_delta], profit_delta)
	_refresh_interface()
	_save_game(false)

func _sell_generator_whole() -> void:
	if generator_sold or not removed_modules.is_empty():
		status_label.text = "机械已经拆动，不能再按完整设备出售。"
		return
	var revenue := 300
	var profit := revenue - generator_purchase_cost
	cash += revenue
	generator_sold = true
	for data in MODULES:
		var node := get_node_or_null(NodePath(str(data["id"])))
		if node != null:
			node.queue_free()
	status_label.text = "整机出售完成：收入 $%d\n成本 $%d | 本次利润 $%d" % [revenue, generator_purchase_cost, profit]
	status_label.add_theme_color_override("font_color", Color(0.45, 0.95, 0.62))
	asset_cost_booked = true
	_record_transaction("整机出售：收入 $%d，成本 $%d，利润 $%d" % [revenue, generator_purchase_cost, profit], profit)
	_refresh_interface()
	_save_game(false)

func _sell_all_salvage() -> void:
	var earned := _get_inventory_value()
	if earned <= 0:
		status_label.text = "当前没有可出售的回收材料。"
		status_label.add_theme_color_override("font_color", Color(1.0, 0.72, 0.42))
		return
	cash += earned
	inventory.clear()
	status_label.text = "材料出售完成：收入 $%d | 当前资金 $%d" % [earned, cash]
	status_label.add_theme_color_override("font_color", Color(0.45, 0.95, 0.62))
	var profit_delta := earned
	if not asset_cost_booked:
		profit_delta -= generator_purchase_cost
		asset_cost_booked = true
	_record_transaction("出售材料：收入 $%d，计入设备成本后收益 $%d" % [earned, profit_delta], profit_delta)
	_refresh_interface()
	_save_game(false)

func _upgrade_tool() -> void:
	if tool_level >= 3:
		status_label.text = "拆解工具已达到最高等级。"
		return
	var cost := 120 + tool_level * 100
	if cash < cost:
		status_label.text = "资金不足：升级需要 $%d。" % cost
		return
	cash -= cost
	tool_level += 1
	status_label.text = "工具升级至 Lv.%d！拆解速度提升，零件完整度加成 +%d%%。" % [tool_level, tool_level * 5]
	status_label.add_theme_color_override("font_color", Color(0.45, 0.95, 0.62))
	_record_transaction("工具升级至 Lv.%d：支出 $%d" % [tool_level, cost], -cost)
	_refresh_interface()
	_save_game(false)

func _record_transaction(entry: String, profit_delta: int = 0) -> void:
	realized_profit += profit_delta
	transaction_history.append(entry)
	while transaction_history.size() > 6:
		transaction_history.pop_front()

func _save_game(show_feedback: bool = true) -> void:
	var save_data := {
		"cash": cash, "inventory": inventory, "parts_inventory": parts_inventory,
		"removed_modules": removed_modules, "inspected_modules": inspected_modules,
		"module_integrity": module_integrity, "transaction_history": transaction_history,
		"tool_level": tool_level, "generator_sold": generator_sold, "realized_profit": realized_profit, "asset_cost_booked": asset_cost_booked
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		if is_instance_valid(status_label):
			status_label.text = "保存失败：无法写入存档文件。"
		return
	file.store_string(JSON.stringify(save_data))
	if show_feedback and is_instance_valid(status_label):
		status_label.text = "游戏已保存 | 回收场进度已安全保存"
		status_label.add_theme_color_override("font_color", Color(0.55, 0.82, 1.0))

func _load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not (parsed is Dictionary):
		return
	cash = int(parsed.get("cash", 250))
	var saved_inventory: Variant = parsed.get("inventory", {})
	if saved_inventory is Dictionary:
		inventory = saved_inventory
	var saved_parts: Variant = parsed.get("parts_inventory", {})
	if saved_parts is Dictionary:
		parts_inventory = saved_parts
	var saved_inspected: Variant = parsed.get("inspected_modules", [])
	if saved_inspected is Array:
		for id in saved_inspected:
			inspected_modules.append(str(id))
	var saved_removed: Variant = parsed.get("removed_modules", [])
	if saved_removed is Array:
		for id_value in saved_removed:
			var id := str(id_value)
			removed_modules.append(id)
			var node := get_node_or_null(NodePath(id))
			if node != null:
				node.queue_free()
	var saved_integrity: Variant = parsed.get("module_integrity", {})
	if saved_integrity is Dictionary:
		module_integrity = saved_integrity
	var saved_history: Variant = parsed.get("transaction_history", [])
	if saved_history is Array:
		for entry in saved_history:
			transaction_history.append(str(entry))
	tool_level = int(parsed.get("tool_level", 0))
	realized_profit = int(parsed.get("realized_profit", 0))
	asset_cost_booked = bool(parsed.get("asset_cost_booked", false))
	generator_sold = bool(parsed.get("generator_sold", false))
	if generator_sold:
		for data in MODULES:
			var sold_node := get_node_or_null(NodePath(str(data["id"])))
			if sold_node != null:
				sold_node.queue_free()

func _refresh_interface() -> void:
	cash_label.text = "资金：$%d | 工具 Lv.%d | 累计净利润：$%d" % [cash, tool_level, realized_profit]
	var lines := PackedStringArray()
	if inventory.is_empty():
		lines.append("材料库存：（空）")
	else:
		for material_name in inventory.keys():
			lines.append("%s：%d单位 ($%d)" % [_display_material(str(material_name)), int(inventory[material_name]), int(inventory[material_name]) * int(MATERIAL_PRICES.get(material_name, 0))])
	lines.append("二手零件：%d件 ($%d)" % [parts_inventory.size(), _get_parts_value()])
	lines.append("材料估值：$%d" % _get_inventory_value())
	inventory_label.text = "\n".join(lines)
	var history_lines := PackedStringArray()
	var first := maxi(0, transaction_history.size() - 3)
	for i in range(first, transaction_history.size()):
		history_lines.append("· " + transaction_history[i])
	transaction_label.text = "最近交易：\n" + ("\n".join(history_lines) if not history_lines.is_empty() else "暂无交易记录")
	if is_instance_valid(whole_sale_button):
		whole_sale_button.disabled = generator_sold or not removed_modules.is_empty()
	if is_instance_valid(part_sale_button):
		part_sale_button.disabled = parts_inventory.is_empty()
	if is_instance_valid(upgrade_tool_button):
		upgrade_tool_button.disabled = tool_level >= 3
		upgrade_tool_button.text = "升级拆解工具（$%d）" % (120 + tool_level * 100) if tool_level < 3 else "拆解工具已满级"

func _apply_art_style(style_id: String) -> void:
	# The selected presentation variant never changes gameplay state or machine data.
	current_art_style = style_id
	for variant_id in style_environment_nodes.keys():
		var variant_root := style_environment_nodes[variant_id] as Node3D
		variant_root.visible = str(variant_id) == style_id
	var style_names := {
		"A": "A 真实工业风",
		"B": "B 明亮现代工业风",
		"C": "C 废旧粗犷工业风"
	}
	if is_instance_valid(art_style_label):
		art_style_label.text = "当前美术版本：" + str(style_names.get(style_id, style_names["A"]))
	# Capture each original material once, then derive every variant from that baseline.
	_apply_style_to_tree(self, style_id)
	# Re-light the same yard to make the three presentations visibly distinct.
	var sun := _find_first_node_of_type(self, "DirectionalLight3D") as DirectionalLight3D
	var world_node := _find_first_node_of_type(self, "WorldEnvironment") as WorldEnvironment
	if sun != null:
		match style_id:
			"A":
				sun.light_color = Color(0.94, 0.91, 0.84)
				sun.light_energy = 1.18
			"B":
				sun.light_color = Color(0.82, 0.91, 1.0)
				sun.light_energy = 0.90
			"C":
				sun.light_color = Color(1.0, 0.72, 0.48)
				sun.light_energy = 1.32
	if world_node != null and world_node.environment != null:
		match style_id:
			"A":
				world_node.environment.ambient_light_color = Color(0.68, 0.68, 0.64)
				world_node.environment.ambient_light_energy = 0.58
			"B":
				world_node.environment.ambient_light_color = Color(0.72, 0.82, 0.91)
				world_node.environment.ambient_light_energy = 0.72
			"C":
				world_node.environment.ambient_light_color = Color(0.66, 0.49, 0.38)
				world_node.environment.ambient_light_energy = 0.62
	var ground := get_node_or_null("ConcreteYardSurface") as MeshInstance3D
	if ground != null and ground.material_override is ShaderMaterial:
		var ground_material := ground.material_override as ShaderMaterial
		ground_material.set_shader_parameter("surface_style", 0 if style_id == "A" else (1 if style_id == "B" else 2))
	_update_art_style_ui(style_id)

func _apply_style_to_tree(node: Node, style_id: String) -> void:
	if node is MeshInstance3D:
		var mesh_node := node as MeshInstance3D
		if mesh_node.material_override is StandardMaterial3D:
			if not mesh_node.has_meta("art_style_base_material"):
				mesh_node.set_meta("art_style_base_material", (mesh_node.material_override as StandardMaterial3D).duplicate())
			var base_material := mesh_node.get_meta("art_style_base_material") as StandardMaterial3D
			var styled := base_material.duplicate() as StandardMaterial3D
			styled.albedo_color = _style_color(base_material.albedo_color, style_id)
			match style_id:
				"A":
					styled.roughness = clampf(base_material.roughness + 0.08, 0.0, 1.0)
					styled.metallic = clampf(base_material.metallic * 0.92, 0.0, 1.0)
				"B":
					styled.roughness = clampf(base_material.roughness - 0.12, 0.18, 1.0)
					styled.metallic = clampf(base_material.metallic * 0.82, 0.0, 1.0)
				"C":
					styled.roughness = clampf(base_material.roughness + 0.16, 0.0, 1.0)
					styled.metallic = clampf(base_material.metallic * 1.08, 0.0, 1.0)
			mesh_node.material_override = styled
	elif node is Label3D:
		var label_3d := node as Label3D
		if not label_3d.has_meta("art_style_base_modulate"):
			label_3d.set_meta("art_style_base_modulate", label_3d.modulate)
		label_3d.modulate = _style_color(label_3d.get_meta("art_style_base_modulate"), style_id)
	for child in node.get_children():
		_apply_style_to_tree(child, style_id)

func _style_color(source: Color, style_id: String) -> Color:
	var h := source.h
	var sat := source.s
	var val := source.v
	match style_id:
		"A":
			# Natural, slightly desaturated workshop palette.
			sat *= 0.78
			val *= 0.90
			if sat < 0.12:
				val *= 0.94
		"B":
			# Cleaner, brighter industrial palette with cooler blue-grey bias.
			sat = clampf(sat * 1.16, 0.0, 1.0)
			val = clampf(val * 1.02 + 0.010, 0.0, 1.0)
			if sat < 0.20:
				h = lerpf(h, 0.56, 0.18)
		"C":
			# Weathered salvage palette: warm rust tint and deeper values.
			sat = clampf(sat * 1.12 + 0.06, 0.0, 1.0)
			val *= 0.78
			if source.s < 0.28:
				h = 0.075
				sat = maxf(sat, 0.24)
			else:
				h = lerpf(h, 0.075, 0.16)
	return Color.from_hsv(h, sat, clampf(val, 0.0, 1.0), source.a)

func _find_first_node_of_type(root: Node, type_name: String) -> Node:
	if root.get_class() == type_name:
		return root
	for child in root.get_children():
		var found := _find_first_node_of_type(child, type_name)
		if found != null:
			return found
	return null

func _update_art_style_ui(style_id: String) -> void:
	var panel := get_node_or_null("CanvasLayer/Control/PanelContainer") as PanelContainer
	# The HUD is built dynamically; style the first top-level panel and all action buttons.
	if panel != null:
		var panel_style := StyleBoxFlat.new()
		match style_id:
			"A":
				panel_style.bg_color = Color(0.12, 0.15, 0.16, 0.94)
				panel_style.border_color = Color(0.48, 0.49, 0.44)
				panel_style.set_border_width_all(1)
				panel_style.set_corner_radius_all(5)
			"B":
				panel_style.bg_color = Color(0.88, 0.93, 0.95, 0.96)
				panel_style.border_color = Color(0.30, 0.53, 0.65)
				panel_style.set_border_width_all(2)
				panel_style.set_corner_radius_all(10)
			"C":
				panel_style.bg_color = Color(0.16, 0.12, 0.10, 0.96)
				panel_style.border_color = Color(0.70, 0.34, 0.18)
				panel_style.set_border_width_all(2)
				panel_style.set_corner_radius_all(2)
		panel.add_theme_stylebox_override("panel", panel_style)
	for key in art_style_buttons.keys():
		var button := art_style_buttons[key] as Button
		var button_style := StyleBoxFlat.new()
		button_style.set_content_margin_all(5.0)
		button_style.set_corner_radius_all(4 if style_id != "C" else 1)
		button_style.bg_color = Color(0.22, 0.31, 0.34) if style_id == "A" else (Color(0.72, 0.84, 0.89) if style_id == "B" else Color(0.34, 0.20, 0.14))
		button.add_theme_stylebox_override("normal", button_style)
		button.add_theme_color_override("font_color", Color(0.96, 0.96, 0.91) if style_id != "B" else Color(0.10, 0.18, 0.22))

func _set_move_input(direction: String, pressed: bool) -> void:
	match direction:
		"forward":
			move_forward = pressed
		"backward":
			move_backward = pressed
		"left":
			move_left = pressed
		"right":
			move_right = pressed

func _select_next_part() -> void:
	var available_parts: Array[StaticBody3D] = []
	for child in get_children():
		if child is StaticBody3D and child.has_meta("module_id"):
			var part_id := str(child.get_meta("module_id"))
			if not removed_modules.has(part_id):
				available_parts.append(child as StaticBody3D)
	if available_parts.is_empty():
		manual_target_id = ""
		status_label.text = "这台发电机已经没有可拆解的部件了。"
		return
	var next_index := 0
	for i in range(available_parts.size()):
		if str(available_parts[i].get_meta("module_id")) == manual_target_id:
			next_index = (i + 1) % available_parts.size()
			break
	manual_target_id = str(available_parts[next_index].get_meta("module_id"))
	target_module = available_parts[next_index]
	var material_name := str(target_module.get_meta("material_name"))
	var estimate := int(target_module.get_meta("amount")) * int(MATERIAL_PRICES[material_name])
	status_label.text = "已选中：" + _display_module(str(target_module.get_meta("module_label"))) + " | 材料回收估值：$%d | 可检测机械健康度" % estimate


func _inspect_target() -> void:
	if not is_instance_valid(target_module):
		return
	var module_id := str(target_module.get_meta("module_id"))
	if inspected_modules.has(module_id):
		return
	inspected_modules.append(module_id)
	target_module.set_meta("inspected", true)
	var condition := str(target_module.get_meta("condition"))
	var bonus := int(target_module.get_meta("hidden_bonus"))
	var material_name := str(target_module.get_meta("material_name"))
	var value := bonus * int(MATERIAL_PRICES[material_name])
	var health := int(target_module.get_meta("base_condition"))
	var target_mesh := target_module.get_node_or_null("MeshInstance3D") as MeshInstance3D
	if target_mesh != null and target_mesh.material_override is StandardMaterial3D:
		var inspected_material := (target_mesh.material_override as StandardMaterial3D).duplicate() as StandardMaterial3D
		inspected_material.albedo_color = inspected_material.albedo_color.lerp(Color(0.88, 0.66, 0.30), 0.22)
		target_mesh.material_override = inspected_material
	var estimate := int(round(float(int(target_module.get_meta("amount")) * int(MATERIAL_PRICES[material_name])) * (0.75 + float(health) * 0.005)))
	status_label.text = "鉴定结果：%s\n机械健康度：%d%% | %s\n隐藏资源：%d单位%s\n二手零件参考价：$%d" % [_display_module(str(target_module.get_meta("module_label"))), health, condition, bonus, _display_material(material_name), estimate + value]
	status_label.add_theme_color_override("font_color", Color(1.0, 0.82, 0.42))
	inspect_button.disabled = true
	_save_game(false)

func _display_material(material_name: String) -> String:
	match material_name:
		"Steel":
			return "钢材"
		"Mixed metal":
			return "混合金属"
		"Copper":
			return "铜材"
		"Aluminium":
			return "铝材"
	return material_name

func _display_module(module_name: String) -> String:
	match module_name:
		"Steel outer casing":
			return "钢制外壳"
		"Diesel engine block":
			return "柴油发动机本体"
		"Copper alternator":
			return "铜制发电机"
		"Cooling radiator":
			return "冷却散热器"
	return module_name


func _load_chinese_font() -> void:
	var font_resource: Resource = load("res://assets/fonts/NotoSansCJKsc-Regular.otf")
	if font_resource is Font:
		chinese_font = font_resource as Font


func _add_environment_art_pass() -> void:
	# Concrete service-yard markings, drain channels and safety bollards.
	var line_color := Color(0.78, 0.72, 0.52)
	for z in [-5.7, -3.8, -1.9, 0.0, 1.9, 3.8, 5.7]:
		_add_visual_box(Vector3(-1.95, 0.018, z), Vector3(0.035, 0.012, 0.72), line_color)
		_add_visual_box(Vector3(1.95, 0.018, z), Vector3(0.035, 0.012, 0.72), line_color)
	for x in [-2.7, 2.7]:
		_add_visual_box(Vector3(x, 0.022, -0.15), Vector3(0.07, 0.014, 4.0), Color(0.88, 0.68, 0.22))
	# Drain grates add a readable industrial floor detail.
	for z in [-2.2, 2.2]:
		_add_visual_box(Vector3(0.0, 0.025, z), Vector3(1.55, 0.025, 0.22), Color(0.12, 0.16, 0.17))
		for x in range(9):
			_add_visual_box(Vector3(-0.68 + float(x) * 0.17, 0.043, z), Vector3(0.035, 0.012, 0.18), Color(0.43, 0.49, 0.48))
	for x in [-2.85, 2.85]:
		_add_safety_bollard(Vector3(x, 0.0, 2.8))
	# Wall-mounted floodlights and small warning placards.
	for x in [-5.8, 5.8]:
		_add_visual_box(Vector3(x, 2.55, -6.72), Vector3(0.58, 0.28, 0.16), Color(0.24, 0.29, 0.30))
		_add_visual_box(Vector3(x, 2.52, -6.62), Vector3(0.38, 0.10, 0.035), Color(0.96, 0.79, 0.38))
	_add_warning_placard(Vector3(-6.72, 1.65, -1.2), "注意安全")
	_add_warning_placard(Vector3(6.72, 1.65, 1.6), "分类作业")

func _add_safety_bollard(base: Vector3) -> void:
	var post := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.09
	mesh.bottom_radius = 0.13
	mesh.height = 0.82
	mesh.radial_segments = 10
	post.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.88, 0.57, 0.12)
	mat.metallic = 0.28
	post.material_override = mat
	post.position = base + Vector3(0.0, 0.41, 0.0)
	add_child(post)
	for y in [0.30, 0.53]:
		_add_visual_box(base + Vector3(0.0, y, 0.105), Vector3(0.17, 0.055, 0.025), Color(0.12, 0.15, 0.16))

func _add_warning_placard(base: Vector3, caption: String) -> void:
	_add_visual_box(base, Vector3(0.055, 0.52, 0.88), Color(0.13, 0.19, 0.20))
	_add_visual_box(base + Vector3(-0.035, 0.0, 0.0), Vector3(0.025, 0.43, 0.76), Color(0.82, 0.58, 0.18))
	var label := Label3D.new()
	if chinese_font != null:
		label.font = chinese_font
	label.text = caption
	label.font_size = 19
	label.position = base + Vector3(-0.06, 0.0, 0.0)
	label.rotation.y = PI * 0.5
	label.modulate = Color(0.12, 0.16, 0.16)
	add_child(label)

func _add_generator_mechanical_details() -> void:
	# Fuel system, battery, starter motor, flywheel and service hardware.
	var tank := MeshInstance3D.new()
	var tank_mesh := CylinderMesh.new()
	tank_mesh.top_radius = 0.28
	tank_mesh.bottom_radius = 0.28
	tank_mesh.height = 0.72
	tank_mesh.radial_segments = 12
	tank.mesh = tank_mesh
	var tank_mat := StandardMaterial3D.new()
	tank_mat.albedo_color = Color(0.42, 0.48, 0.43)
	tank_mat.metallic = 0.52
	tank_mat.roughness = 0.58
	tank.material_override = tank_mat
	tank.position = Vector3(-0.60, 1.58, -0.53)
	tank.rotation_degrees.z = 90.0
	add_child(tank)
	_add_visual_box(Vector3(-0.60, 1.98, -0.53), Vector3(0.16, 0.08, 0.16), Color(0.18, 0.22, 0.22))
	# Battery casing and terminals on the service side.
	_add_visual_box(Vector3(0.82, 0.78, 0.62), Vector3(0.42, 0.42, 0.48), Color(0.18, 0.25, 0.27))
	_add_visual_box(Vector3(0.82, 1.01, 0.62), Vector3(0.36, 0.045, 0.40), Color(0.12, 0.16, 0.17))
	_add_visual_box(Vector3(0.70, 1.06, 0.62), Vector3(0.07, 0.07, 0.07), Color(0.78, 0.20, 0.14))
	_add_visual_box(Vector3(0.94, 1.06, 0.62), Vector3(0.07, 0.07, 0.07), Color(0.20, 0.28, 0.76))
	# Starter motor and mounting flange.
	var starter := MeshInstance3D.new()
	var starter_mesh := CylinderMesh.new()
	starter_mesh.top_radius = 0.16
	starter_mesh.bottom_radius = 0.16
	starter_mesh.height = 0.38
	starter_mesh.radial_segments = 12
	starter.mesh = starter_mesh
	var starter_mat := StandardMaterial3D.new()
	starter_mat.albedo_color = Color(0.34, 0.39, 0.40)
	starter_mat.metallic = 0.76
	starter.material_override = starter_mat
	starter.position = Vector3(0.30, 0.66, 0.54)
	starter.rotation_degrees.x = 90.0
	add_child(starter)
	# Flywheel housing and pulley.
	var flywheel := MeshInstance3D.new()
	var flywheel_mesh := CylinderMesh.new()
	flywheel_mesh.top_radius = 0.34
	flywheel_mesh.bottom_radius = 0.34
	flywheel_mesh.height = 0.12
	flywheel_mesh.radial_segments = 20
	flywheel.mesh = flywheel_mesh
	var flywheel_mat := StandardMaterial3D.new()
	flywheel_mat.albedo_color = Color(0.22, 0.27, 0.28)
	flywheel_mat.metallic = 0.82
	flywheel_mat.roughness = 0.42
	flywheel.material_override = flywheel_mat
	flywheel.position = Vector3(-0.90, 0.92, -0.18)
	flywheel.rotation_degrees.z = 90.0
	add_child(flywheel)
	var pulley := MeshInstance3D.new()
	var pulley_mesh := CylinderMesh.new()
	pulley_mesh.top_radius = 0.15
	pulley_mesh.bottom_radius = 0.15
	pulley_mesh.height = 0.18
	pulley_mesh.radial_segments = 16
	pulley.mesh = pulley_mesh
	pulley.material_override = flywheel_mat
	pulley.position = Vector3(-1.00, 0.92, -0.18)
	pulley.rotation_degrees.z = 90.0
	add_child(pulley)
	# Service label and visible fasteners.
	_add_visual_box(Vector3(-0.62, 1.22, 0.48), Vector3(0.34, 0.20, 0.035), Color(0.82, 0.68, 0.30))
	_add_visual_box(Vector3(-0.62, 1.22, 0.505), Vector3(0.22, 0.035, 0.018), Color(0.16, 0.20, 0.20))
	for x in [-0.72, -0.48, 0.48, 0.72]:
		var fastener := MeshInstance3D.new()
		var fastener_mesh := CylinderMesh.new()
		fastener_mesh.top_radius = 0.035
		fastener_mesh.bottom_radius = 0.035
		fastener_mesh.height = 0.025
		fastener.mesh = fastener_mesh
		fastener.position = Vector3(x, 1.30, 0.54)
		var fastener_mat := StandardMaterial3D.new()
		fastener_mat.albedo_color = Color(0.76, 0.78, 0.72)
		fastener_mat.metallic = 0.85
		fastener.material_override = fastener_mat
		add_child(fastener)

func _add_generator_art_pass() -> void:
	# A layered engine silhouette: hoses, exhaust, service cap, bolts and instrument panel.
	var hose_material := StandardMaterial3D.new()
	hose_material.albedo_color = Color(0.12, 0.16, 0.17)
	hose_material.metallic = 0.22
	for x in [-0.62, 0.62]:
		var hose := MeshInstance3D.new()
		var hose_mesh := CylinderMesh.new()
		hose_mesh.top_radius = 0.045
		hose_mesh.bottom_radius = 0.045
		hose_mesh.height = 0.72
		hose_mesh.radial_segments = 8
		hose.mesh = hose_mesh
		hose.material_override = hose_material
		hose.position = Vector3(x, 1.18, -0.43)
		hose.rotation_degrees.z = 28.0 if x < 0.0 else -28.0
		add_child(hose)
	# Exhaust stack and muffler.
	var exhaust := MeshInstance3D.new()
	var exhaust_mesh := CylinderMesh.new()
	exhaust_mesh.top_radius = 0.075
	exhaust_mesh.bottom_radius = 0.095
	exhaust_mesh.height = 0.78
	exhaust_mesh.radial_segments = 10
	exhaust.mesh = exhaust_mesh
	var exhaust_mat := StandardMaterial3D.new()
	exhaust_mat.albedo_color = Color(0.25, 0.29, 0.29)
	exhaust_mat.metallic = 0.72
	exhaust.material_override = exhaust_mat
	exhaust.position = Vector3(0.62, 1.55, -0.46)
	add_child(exhaust)
	_add_visual_box(Vector3(0.0, 1.35, 0.435), Vector3(0.54, 0.34, 0.055), Color(0.10, 0.15, 0.17))
	_add_visual_box(Vector3(0.0, 1.36, 0.47), Vector3(0.42, 0.22, 0.025), Color(0.22, 0.34, 0.34))
	# Small gauge face and warning lamp on the front service panel.
	var gauge := MeshInstance3D.new()
	var gauge_mesh := CylinderMesh.new()
	gauge_mesh.top_radius = 0.105
	gauge_mesh.bottom_radius = 0.105
	gauge_mesh.height = 0.035
	gauge.mesh = gauge_mesh
	gauge.rotation_degrees.x = 90.0
	gauge.position = Vector3(-0.52, 1.38, 0.49)
	var gauge_mat := StandardMaterial3D.new()
	gauge_mat.albedo_color = Color(0.82, 0.84, 0.77)
	gauge.material_override = gauge_mat
	add_child(gauge)
	_add_visual_box(Vector3(0.48, 1.38, 0.49), Vector3(0.11, 0.11, 0.035), Color(0.84, 0.20, 0.12))
	# Fasteners and foot pads along the chassis.
	for x in [-0.92, 0.92]:
		for z in [-0.68, 0.68]:
			var bolt := MeshInstance3D.new()
			var bolt_mesh := CylinderMesh.new()
			bolt_mesh.top_radius = 0.045
			bolt_mesh.bottom_radius = 0.045
			bolt_mesh.height = 0.025
			bolt.mesh = bolt_mesh
			bolt.position = Vector3(x, 0.39, z)
			var bolt_mat := StandardMaterial3D.new()
			bolt_mat.albedo_color = Color(0.68, 0.70, 0.65)
			bolt_mat.metallic = 0.8
			bolt.material_override = bolt_mat
			add_child(bolt)


func _build_environment_style_variants() -> void:
	# Import complete, licensed GLB building assets as the primary environment silhouettes.
	# The OBJ kits remain a fallback for local runs when the asset download step was skipped.
	var glb_paths := {
		"A": "res://assets/environment/imported/steel_warehouse_v2.glb",
		"B": "res://assets/environment/imported/factory_hall_v1.glb",
		"C": "res://assets/environment/imported/abandoned_warehouse_v2.glb"
	}
	var fallback_obj_paths := {
		"A": "res://assets/environment/environment_a.obj",
		"B": "res://assets/environment/environment_b.obj",
		"C": "res://assets/environment/environment_c.obj"
	}
	var node_names := {
		"A": "StyleEnvironment_A_Industrial",
		"B": "StyleEnvironment_B_Modern",
		"C": "StyleEnvironment_C_Salvage"
	}
	var asset_scales := {"A": 0.30, "B": 0.25, "C": 0.32}
	var asset_positions := {
		"A": Vector3(0.0, 0.0, -4.5),
		"B": Vector3(0.0, 0.0, -4.7),
		"C": Vector3(0.0, 0.0, -4.5)
	}
	for style_id in ["A", "B", "C"]:
		var root := Node3D.new()
		root.name = str(node_names[style_id])
		add_child(root)
		style_environment_nodes[style_id] = root
		var imported_scene := load(str(glb_paths[style_id])) as PackedScene
		if imported_scene != null:
			var model_root := imported_scene.instantiate() as Node3D
			if model_root != null:
				model_root.name = "LicensedBuildingAsset_" + style_id
				model_root.scale = Vector3.ONE * float(asset_scales[style_id])
				model_root.position = asset_positions[style_id]
				root.add_child(model_root)
			else:
				push_error("GLB asset did not instantiate as Node3D: " + str(glb_paths[style_id]))
		else:
			var fallback_mesh := load(str(fallback_obj_paths[style_id])) as Mesh
			if fallback_mesh == null:
				push_error("Neither GLB nor fallback OBJ could be loaded for style " + style_id)
				continue
			var fallback_model := MeshInstance3D.new()
			fallback_model.name = "FallbackEnvironmentMesh_" + style_id
			fallback_model.mesh = fallback_mesh
			fallback_model.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			root.add_child(fallback_model)
		_build_style_specific_yard_dressing(style_id, root)
		_build_style_yard_facilities(style_id, root)
		_build_style_scrap_clusters(style_id, root)
		_build_style_ground_language(style_id, root)
		_build_style_lighting_rig(style_id, root)
		root.visible = false


func _build_style_specific_yard_dressing(style_id: String, root: Node3D) -> void:
	match style_id:
		"A":
			# Heavy steel stock rack and cable reels: orderly, load-bearing industrial yard dressing.
			var steel := Color(0.24, 0.31, 0.32)
			var safety := Color(0.86, 0.61, 0.18)
			for x in [-5.65, -4.55]:
				for y in [0.55, 1.55]:
					_style_box(root, Vector3(x, y, -0.75), Vector3(0.12, 0.12, 2.1), steel, 0.78, 0.46)
				_style_box(root, Vector3(x, 1.02, -0.75), Vector3(0.10, 1.95, 0.12), steel, 0.78, 0.46)
			for y in [0.28, 1.08, 1.88]:
				_style_box(root, Vector3(-5.10, y, -0.75), Vector3(1.18, 0.10, 2.1), safety if y == 0.28 else steel, 0.72, 0.52)
			for z in [-1.42, -0.92, -0.42]:
				var stock := _style_cylinder(root, Vector3(-5.10, 0.48, z), 0.13, 1.0, Color(0.48, 0.52, 0.50), 0.86, 0.38)
				stock.rotation_degrees.z = 90.0
			for x in [-3.9, -3.35]:
				var reel := _style_cylinder(root, Vector3(x, 0.42, -0.95), 0.42, 0.16, Color(0.20, 0.25, 0.26), 0.82, 0.44)
				reel.rotation_degrees.x = 90.0
				var reel_hub := _style_cylinder(root, Vector3(x, 0.42, -0.95), 0.12, 0.24, Color(0.78, 0.61, 0.30), 0.72, 0.40)
				reel_hub.rotation_degrees.x = 90.0
			# Foreground A treatment: recessed service trench and pipe cradles.
			_style_box(root, Vector3(-3.35, 0.035, 1.55), Vector3(0.18, 0.035, 3.05), Color(0.12, 0.15, 0.15), 0.82, 0.62)
			for z in [-0.05, 0.25, 0.55, 0.85, 1.15, 1.45, 1.75, 2.05, 2.35, 2.65, 2.95]:
				_style_box(root, Vector3(-3.35, 0.065, z), Vector3(0.32, 0.035, 0.055), Color(0.48, 0.52, 0.50), 0.88, 0.38)
			for z in [0.15, 0.85, 1.55]:
				var cradle := _style_cylinder(root, Vector3(-2.72, 0.32, z), 0.12, 1.12, Color(0.30, 0.36, 0.37), 0.78, 0.52)
				cradle.rotation_degrees.z = 90.0
		"B":
			# Clean roller conveyor and inspection frame: bright modular processing-facility language.
			var blue := Color(0.12, 0.34, 0.52)
			var white := Color(0.78, 0.84, 0.84)
			for x in [4.55, 6.05]:
				for z in [-1.55, -0.85, -0.15, 0.55]:
					_style_box(root, Vector3(x, 0.52, z), Vector3(0.09, 0.95, 0.09), blue, 0.62, 0.34)
				_style_box(root, Vector3(x, 1.05, -0.50), Vector3(0.12, 0.10, 2.35), white, 0.28, 0.30)
			for z in [-1.42, -1.02, -0.62, -0.22, 0.18, 0.48]:
				var roller := _style_cylinder(root, Vector3(5.30, 0.88, z), 0.075, 1.34, Color(0.55, 0.63, 0.66), 0.76, 0.28)
				roller.rotation_degrees.z = 90.0
			_style_box(root, Vector3(5.30, 1.68, -0.50), Vector3(1.72, 0.08, 2.28), blue, 0.54, 0.32)
			_style_box(root, Vector3(5.30, 1.38, -0.50), Vector3(1.46, 0.48, 0.08), white, 0.22, 0.30)
			for x in [4.82, 5.30, 5.78]:
				_style_box(root, Vector3(x, 0.10, 1.0), Vector3(0.38, 0.18, 0.62), blue, 0.42, 0.48)
			# Foreground B treatment: process lanes and raised modular zone curbs.
			for x in [2.65, 3.95]:
				_style_box(root, Vector3(x, 0.028, 1.72), Vector3(0.055, 0.025, 3.65), Color(0.12, 0.48, 0.72), 0.18, 0.42)
			for z in [-0.05, 0.48, 1.01, 1.54, 2.07, 2.60, 3.13]:
				_style_box(root, Vector3(3.30, 0.032, z), Vector3(0.48, 0.028, 0.07), Color(0.88, 0.91, 0.88), 0.12, 0.48)
			for x in [2.45, 4.15]:
				_style_box(root, Vector3(x, 0.10, 3.72), Vector3(0.18, 0.20, 0.62), Color(0.80, 0.86, 0.86), 0.28, 0.36)
		"C":
			# Leaning salvage canopy, patched roof sheets and an irregular scrap cage.
			var rust := Color(0.43, 0.22, 0.14)
			var dark := Color(0.22, 0.25, 0.24)
			for x in [-5.9, -4.35]:
				var post := _style_box(root, Vector3(x, 1.25, -0.72), Vector3(0.12, 2.5, 0.12), dark, 0.62, 0.84)
				post.rotation_degrees.z = -7.0 if x < -5.0 else 5.0
			for x in [-5.45, -4.85]:
				var roof := _style_box(root, Vector3(x, 2.52, -0.72), Vector3(0.68, 0.10, 2.05), rust, 0.42, 0.92)
				roof.rotation_degrees.z = -8.0 if x < -5.0 else 4.0
			_style_box(root, Vector3(-5.10, 0.20, -0.72), Vector3(1.62, 0.12, 2.12), dark, 0.66, 0.86)
			for i in range(5):
				var scrap := _style_box(root, Vector3(-5.55 + float(i % 3) * 0.38, 0.52 + float(i / 3) * 0.28, -1.35 + float(i % 2) * 0.42), Vector3(0.58, 0.32, 0.52), rust.lightened(float(i) * 0.035), 0.48, 0.94)
				scrap.rotation_degrees = Vector3(float(i * 9), float(i * 17), float(i * 13 - 18))
			for x in [-4.45, -3.95]:
				var drum := _style_cylinder(root, Vector3(x, 0.42, -0.95), 0.27, 0.82, Color(0.42, 0.28, 0.18), 0.34, 0.90)
				drum.rotation_degrees.z = 90.0

			# Foreground C treatment: fractured reclaimed slabs and rough tire-rut forms.
			for i in range(6):
				var slab := _style_box(root, Vector3(-2.8 + float(i % 2) * 0.42, 0.045, 0.35 + float(i) * 0.48), Vector3(0.72, 0.07, 0.46), Color(0.29 + float(i % 3) * 0.035, 0.27, 0.23), 0.08, 0.96)
				slab.rotation_degrees.y = float(i * 13 - 22)
				slab.rotation_degrees.z = float(i % 2) * 3.0
			var rut_left := _style_cylinder(root, Vector3(-1.82, 0.035, 1.55), 0.13, 3.0, Color(0.12, 0.13, 0.12), 0.02, 1.0)
			rut_left.rotation_degrees.x = 90.0
			var rut_right := _style_cylinder(root, Vector3(-1.34, 0.035, 1.55), 0.13, 3.0, Color(0.12, 0.13, 0.12), 0.02, 1.0)
			rut_right.rotation_degrees.x = 90.0


func _build_style_ground_language(style_id: String, root: Node3D) -> void:
	# Replace the old shared yellow/grey floor decals with a ground treatment authored per style.
	match style_id:
		"A":
			# Heavy service apron: steel deck plates, recessed joints and restrained hazard edging.
			for x in [-1.95, -0.65, 0.65, 1.95]:
				_style_box(root, Vector3(x, 0.025, 2.82), Vector3(1.22, 0.035, 1.42), Color(0.25, 0.31, 0.32), 0.78, 0.58)
				for z in [2.18, 3.46]:
					_style_box(root, Vector3(x, 0.046, z), Vector3(1.12, 0.012, 0.025), Color(0.48, 0.52, 0.49), 0.82, 0.42)
			for x in [-2.62, 2.62]:
				for z in [2.25, 3.35]:
					_style_cylinder(root, Vector3(x, 0.055, z), 0.045, 0.018, Color(0.78, 0.61, 0.27), 0.72, 0.48)
			for i in range(12):
				var stripe := _style_box(root, Vector3(-2.72 + float(i) * 0.49, 0.052, 3.62), Vector3(0.25, 0.012, 0.12), Color(0.88, 0.64, 0.18), 0.28, 0.62)
				stripe.rotation_degrees.y = -24.0
		"B":
			# Bright process apron: clear blue aisle, white pedestrian crossing and clean zone borders.
			_style_box(root, Vector3(0.0, 0.022, 2.82), Vector3(5.35, 0.018, 1.48), Color(0.72, 0.79, 0.79), 0.08, 0.82)
			for x in [-2.48, 2.48]:
				_style_box(root, Vector3(x, 0.040, 2.82), Vector3(0.045, 0.018, 1.42), Color(0.08, 0.39, 0.67), 0.12, 0.58)
			for i in range(9):
				_style_box(root, Vector3(-1.92 + float(i) * 0.48, 0.043, 3.38), Vector3(0.27, 0.018, 0.16), Color(0.94, 0.96, 0.92), 0.04, 0.68)
			_style_box(root, Vector3(0.0, 0.042, 2.25), Vector3(5.0, 0.018, 0.035), Color(0.08, 0.39, 0.67), 0.12, 0.58)
		"C":
			# Worn salvage apron: mismatched reclaimed plates, dark oil marks and timber runners.
			for i in range(5):
				var plate := _style_box(root, Vector3(-2.1 + float(i) * 1.02, 0.028, 2.78 + float(i % 2) * 0.18), Vector3(0.90, 0.045, 1.20), [Color(0.27, 0.29, 0.27), Color(0.36, 0.29, 0.23), Color(0.31, 0.34, 0.32)][i % 3], 0.38, 0.92)
				plate.rotation_degrees.y = float(i * 7 - 12)
			for x in [-2.8, -0.25, 2.25]:
				var stain := _style_cylinder(root, Vector3(x, 0.018, 2.52), 0.34, 0.012, Color(0.12, 0.13, 0.11), 0.0, 1.0)
				stain.scale = Vector3(1.7, 1.0, 0.58)
			for z in [2.15, 3.50]:
				_style_box(root, Vector3(0.0, 0.065, z), Vector3(4.8, 0.09, 0.12), Color(0.34, 0.24, 0.16), 0.12, 0.94)


func _build_style_lighting_rig(style_id: String, root: Node3D) -> void:
	# Local fixtures are part of each environment kit; switching styles swaps their actual light sources.
	match style_id:
		"A":
			# Warm industrial pendants mounted on the steel workshop bay.
			for x in [-3.6, 0.0, 3.6]:
				# The pendant cable stays vertical and terminates just below the roof truss.
				_style_cylinder(root, Vector3(x, 3.03, -4.65), 0.025, 0.48, Color(0.16, 0.19, 0.19), 0.68, 0.58)
				_style_cylinder(root, Vector3(x, 2.78, -4.65), 0.24, 0.12, Color(0.28, 0.32, 0.31), 0.72, 0.46)
				var diffuser := _style_cylinder(root, Vector3(x, 2.71, -4.65), 0.15, 0.018, Color(1.0, 0.82, 0.56), 0.0, 0.3)
				_set_style_emission(diffuser, Color(1.0, 0.70, 0.38), 1.4)
				var lamp := OmniLight3D.new()
				lamp.name = "IndustrialPendant_" + str(x)
				lamp.position = Vector3(x, 2.68, -4.65)
				lamp.light_color = Color(1.0, 0.83, 0.61)
				lamp.light_energy = 0.48
				lamp.omni_range = 5.2
				lamp.shadow_enabled = false
				root.add_child(lamp)
		"B":
			# Cool linear LED bars emphasize the clean, evenly lit processing bay.
			for x in [-3.2, -1.1, 1.1, 3.2]:
				var led_bar := _style_box(root, Vector3(x, 3.34, -4.35), Vector3(0.10, 0.07, 2.65), Color(0.86, 0.93, 0.96), 0.18, 0.24)
				_set_style_emission(led_bar, Color(0.62, 0.82, 1.0), 1.2)
				var lamp := OmniLight3D.new()
				lamp.name = "CleanLED_" + str(x)
				lamp.position = Vector3(x, 3.08, -4.20)
				lamp.light_color = Color(0.72, 0.86, 1.0)
				lamp.light_energy = 0.34
				lamp.omni_range = 5.8
				lamp.shadow_enabled = false
				root.add_child(lamp)
		"C":
			# Uneven amber work lamps sit on posts inside the lower patched shed roofline.
			for i in range(3):
				var x := -4.0 + float(i) * 4.0
				var post := _style_cylinder(root, Vector3(x, 1.34, -4.35), 0.045, 2.68, Color(0.25, 0.20, 0.16), 0.16, 0.94)
				post.rotation_degrees.z = -5.0 if i == 0 else (4.0 if i == 2 else 0.0)
				_style_cylinder(root, Vector3(x, 2.68, -4.35), 0.17, 0.12, Color(0.43, 0.29, 0.17), 0.22, 0.88)
				var diffuser := _style_cylinder(root, Vector3(x, 2.60, -4.35), 0.11, 0.018, Color(1.0, 0.68, 0.42), 0.0, 0.32)
				_set_style_emission(diffuser, Color(1.0, 0.48, 0.20), 1.5)
				var lamp := OmniLight3D.new()
				lamp.name = "SalvageWorkLamp_" + str(i)
				lamp.position = Vector3(x, 2.56, -4.35)
				lamp.light_color = Color(1.0, 0.56, 0.29)
				lamp.light_energy = 0.58
				lamp.omni_range = 4.4
				lamp.shadow_enabled = false
				root.add_child(lamp)


func _set_style_emission(instance: MeshInstance3D, emission_color: Color, energy: float) -> void:
	var material := instance.material_override as StandardMaterial3D
	if material == null:
		return
	material.emission_enabled = true
	material.emission = emission_color
	material.emission_energy_multiplier = energy


func _build_style_yard_facilities(style_id: String, root: Node3D) -> void:
	# These are deliberately separate facility layouts, not shared props with recolored materials.
	match style_id:
		"A":
			# Heavy industrial logistics: framed steel container, fabrication bench, sorting bays and gantry lights.
			for x in [-5.85, -3.95]:
				for y in [0.45, 1.35]:
					_style_box(root, Vector3(x, y, -3.45), Vector3(0.12, 0.12, 2.25), Color(0.19, 0.25, 0.26), 0.82, 0.48)
			for y in [0.12, 1.72]:
				_style_box(root, Vector3(-4.90, y, -3.45), Vector3(1.98, 0.12, 2.25), Color(0.36, 0.43, 0.42), 0.72, 0.58)
			for i in range(15):
				_style_box(root, Vector3(-5.82 + float(i) * 0.13, 0.92, -2.30), Vector3(0.045, 1.42, 0.045), Color(0.48, 0.53, 0.50), 0.76, 0.52)
			# Steel fabrication bench with visible legs, braces and overhead tool rail.
			for x in [3.95, 5.45]:
				for z in [-0.20, 0.55]:
					_style_box(root, Vector3(x, 0.42, z), Vector3(0.10, 0.82, 0.10), Color(0.18, 0.23, 0.24), 0.82, 0.46)
			_style_box(root, Vector3(4.70, 0.88, 0.18), Vector3(1.72, 0.14, 0.94), Color(0.34, 0.28, 0.21), 0.48, 0.82)
			_style_box(root, Vector3(4.70, 1.58, -0.32), Vector3(1.72, 0.78, 0.09), Color(0.22, 0.29, 0.29), 0.62, 0.68)
			for i in range(6):
				_style_box(root, Vector3(4.05 + float(i) * 0.25, 1.52, -0.25), Vector3(0.045, 0.30, 0.05), Color(0.76, 0.62, 0.34), 0.72, 0.42)
			# Three steel receiving skips with thick rolled lips.
			for i in range(3):
				var x := -5.20 + float(i) * 0.92
				_style_box(root, Vector3(x, 0.40, 3.45), Vector3(0.78, 0.72, 0.76), [Color(0.28, 0.36, 0.38), Color(0.58, 0.37, 0.19), Color(0.28, 0.43, 0.34)][i], 0.54, 0.78)
				_style_box(root, Vector3(x, 0.80, 3.45), Vector3(0.88, 0.08, 0.86), Color(0.65, 0.68, 0.62), 0.82, 0.42)
			# Tall mast lights with industrial cantilever arms.
			for x in [-6.1, 6.1]:
				_style_cylinder(root, Vector3(x, 1.72, -5.15), 0.07, 3.4, Color(0.20, 0.25, 0.25), 0.78, 0.52)
				_style_box(root, Vector3(x + 0.32, 3.28, -5.15), Vector3(0.72, 0.08, 0.12), Color(0.38, 0.43, 0.41), 0.72, 0.44)
			# Welded perimeter mesh and diagonal bracing.
			for x in [-6.82, 6.82]:
				for z in [-4.8, -2.0, 0.8, 3.6]:
					_style_box(root, Vector3(x, 1.0, z), Vector3(0.12, 2.0, 0.12), Color(0.20, 0.27, 0.27), 0.78, 0.52)
					var brace := _style_box(root, Vector3(x, 1.0, z + 0.65), Vector3(0.08, 1.62, 0.08), Color(0.38, 0.45, 0.44), 0.78, 0.50)
					brace.rotation_degrees.x = 42.0
		"B":
			# Bright modular recycling center: open-sided rack bays, sorting line and clean inspection island.
			for x in [-5.90, -4.00]:
				for z in [-4.40, -2.80]:
					_style_box(root, Vector3(x, 1.10, z), Vector3(0.10, 2.20, 0.10), Color(0.12, 0.34, 0.52), 0.52, 0.34)
			for y in [0.18, 1.12, 2.05]:
				_style_box(root, Vector3(-4.95, y, -3.60), Vector3(2.0, 0.10, 1.72), Color(0.78, 0.84, 0.84), 0.24, 0.34)
			for i in range(4):
				_style_box(root, Vector3(-5.55 + float(i) * 0.40, 0.62, -3.55), Vector3(0.32, 0.76, 1.25), [Color(0.10, 0.46, 0.72), Color(0.18, 0.62, 0.48), Color(0.92, 0.66, 0.18), Color(0.54, 0.58, 0.62)][i], 0.18, 0.48)
			# Clean inspection island and overhead luminous frame.
			_style_box(root, Vector3(4.70, 0.92, 0.18), Vector3(2.05, 0.14, 1.12), Color(0.86, 0.90, 0.89), 0.18, 0.30)
			for x in [3.78, 5.62]:
				_style_box(root, Vector3(x, 1.55, -0.25), Vector3(0.08, 1.20, 0.08), Color(0.12, 0.34, 0.52), 0.46, 0.32)
			_style_box(root, Vector3(4.70, 2.18, -0.25), Vector3(1.92, 0.08, 0.08), Color(0.82, 0.88, 0.88), 0.24, 0.28)
			# Color-coded material hoppers on a continuous clean plinth.
			for i in range(4):
				var x := -5.55 + float(i) * 0.92
				var hopper := _style_cylinder(root, Vector3(x, 0.56, 3.55), 0.42, 0.96, [Color(0.12, 0.43, 0.68), Color(0.12, 0.58, 0.46), Color(0.82, 0.58, 0.12), Color(0.50, 0.56, 0.60)][i], 0.12, 0.64)
				_style_box(root, Vector3(x, 1.06, 3.55), Vector3(0.88, 0.07, 0.88), Color(0.84, 0.89, 0.88), 0.20, 0.30)
			# White powder-coated modular fence panels and gate frames.
			for x in [-6.82, 6.82]:
				for z in [-4.8, -2.0, 0.8, 3.6]:
					_style_box(root, Vector3(x, 1.0, z), Vector3(0.10, 2.0, 0.10), Color(0.78, 0.84, 0.84), 0.28, 0.30)
					_style_box(root, Vector3(x, 1.86, z), Vector3(0.08, 0.08, 2.72), Color(0.12, 0.40, 0.64), 0.38, 0.30)
			# Compact blue LED area lights.
			for x in [-6.1, 6.1]:
				_style_cylinder(root, Vector3(x, 1.72, -5.15), 0.055, 3.4, Color(0.72, 0.80, 0.82), 0.34, 0.34)
				_style_box(root, Vector3(x, 3.42, -5.15), Vector3(0.48, 0.10, 0.34), Color(0.78, 0.90, 0.96), 0.12, 0.24)
		"C":
			# Salvage yard: patched tarp shelters, irregular drums, timber sorting bins and improvised work area.
			for x in [-5.95, -4.05]:
				var post := _style_box(root, Vector3(x, 1.10, -3.45), Vector3(0.12, 2.20, 0.12), Color(0.28, 0.25, 0.21), 0.32, 0.96)
				post.rotation_degrees.z = -6.0 if x < -5.0 else 8.0
			for x in [-5.55, -4.70]:
				var tarp := _style_box(root, Vector3(x, 2.25, -3.45), Vector3(0.92, 0.10, 2.30), Color(0.34, 0.31, 0.22), 0.08, 0.98)
				tarp.rotation_degrees.z = -7.0 if x < -5.0 else 5.0
			# Rough timber sorting crates, each visibly different in size and angle.
			for i in range(3):
				var x := -5.25 + float(i) * 0.94
				var crate := _style_box(root, Vector3(x, 0.45, 3.48), Vector3(0.82, 0.82, 0.76), Color(0.35, 0.27, 0.18), 0.04, 0.98)
				crate.rotation_degrees.y = float(i * 9 - 8)
				for y in [0.18, 0.48, 0.78]:
					_style_box(root, Vector3(x, y, 3.88), Vector3(0.86, 0.055, 0.055), Color(0.48, 0.35, 0.22), 0.02, 0.98)
			# Improvised bench from reclaimed sleepers and mismatched metal legs.
			_style_box(root, Vector3(4.70, 0.88, 0.18), Vector3(2.12, 0.18, 1.08), Color(0.34, 0.25, 0.17), 0.02, 0.98)
			for x in [3.88, 5.50]:
				var leg := _style_box(root, Vector3(x, 0.40, 0.18), Vector3(0.14, 0.78, 0.14), Color(0.30, 0.29, 0.25), 0.42, 0.92)
				leg.rotation_degrees.z = -4.0 if x < 4.0 else 5.0
			for i in range(4):
				var scrap_tool := _style_box(root, Vector3(4.10 + float(i) * 0.34, 1.18, -0.30), Vector3(0.06, 0.42, 0.06), Color(0.45, 0.43, 0.36), 0.38, 0.92)
				scrap_tool.rotation_degrees.z = float(i * 7 - 12)
			# Rusty oil drums and mismatched salvage perimeter frames.
			for i in range(4):
				var drum := _style_cylinder(root, Vector3(3.50 + float(i % 2) * 0.55, 0.43, 2.10 + float(i / 2) * 0.62), 0.28, 0.82, [Color(0.48, 0.23, 0.14), Color(0.30, 0.35, 0.30), Color(0.54, 0.39, 0.18), Color(0.34, 0.27, 0.21)][i], 0.24, 0.96)
				if i % 2 == 1:
					drum.rotation_degrees.z = 90.0
			for x in [-6.82, 6.82]:
				for z in [-4.8, -2.0, 0.8, 3.6]:
					var post := _style_box(root, Vector3(x, 0.95, z), Vector3(0.12, 1.90, 0.12), Color(0.31, 0.26, 0.20), 0.34, 0.94)
					post.rotation_degrees.z = float(int(z * 10.0) % 7) - 3.0
					_style_box(root, Vector3(x, 1.86, z), Vector3(0.10, 0.08, 2.72), Color(0.43, 0.29, 0.19), 0.32, 0.96)
			# Bare work lamps on leaning poles.
			for x in [-6.1, 6.1]:
				var pole := _style_cylinder(root, Vector3(x, 1.55, -5.15), 0.06, 3.1, Color(0.29, 0.25, 0.20), 0.28, 0.94)
				pole.rotation_degrees.z = -4.0 if x < 0.0 else 5.0


func _build_style_scrap_clusters(style_id: String, root: Node3D) -> void:
	# Three styles communicate different salvage handling: ordered stock, clean sorting, or chaotic reclaim.
	match style_id:
		"A":
			# Heavy, straight-cut steel offcuts arranged in a controlled stack.
			for i in range(5):
				var beam := _style_box(root, Vector3(-0.78 + float(i % 2) * 0.08, 0.18 + float(i) * 0.16, 3.72 + float(i % 2) * 0.18), Vector3(1.38, 0.12, 0.16), Color(0.31 + float(i % 2) * 0.08, 0.37, 0.38), 0.82, 0.52)
				beam.rotation_degrees.y = float(i % 2) * 2.0
			for x in [-1.38, 0.02]:
				_style_cylinder(root, Vector3(x, 0.24, 3.92), 0.18, 0.46, Color(0.48, 0.52, 0.50), 0.86, 0.42)
		"B":
			# Sorted and separated material bundles on a clean receiving pallet.
			_style_box(root, Vector3(-0.05, 0.10, 3.78), Vector3(2.10, 0.16, 0.92), Color(0.78, 0.83, 0.82), 0.22, 0.34)
			for i in range(4):
				var bundle := _style_box(root, Vector3(-0.76 + float(i) * 0.48, 0.34, 3.76), Vector3(0.36, 0.30, 0.70), [Color(0.12, 0.42, 0.68), Color(0.12, 0.58, 0.46), Color(0.82, 0.59, 0.14), Color(0.55, 0.60, 0.62)][i], 0.22, 0.44)
				bundle.rotation_degrees.y = float(i % 2) * 4.0
			for z in [3.40, 4.14]:
				_style_box(root, Vector3(-0.05, 0.24, z), Vector3(2.18, 0.035, 0.035), Color(0.90, 0.93, 0.90), 0.18, 0.30)
		"C":
			# Irregular crushed sheet, bent pipe and mixed reclaimed fragments.
			for i in range(7):
				var shard := _style_box(root, Vector3(-0.65 + float(i % 3) * 0.43, 0.20 + float(i % 2) * 0.13, 3.56 + float(i / 3) * 0.34), Vector3(0.70, 0.16, 0.36), [Color(0.37, 0.29, 0.22), Color(0.28, 0.33, 0.31), Color(0.49, 0.31, 0.20)][i % 3], 0.12, 0.94)
				shard.rotation_degrees = Vector3(float(i * 9), float(i * 23), float(i * 13 - 28))
			for i in range(3):
				var pipe := _style_cylinder(root, Vector3(-0.80 + float(i) * 0.72, 0.36, 4.10), 0.085, 1.20, Color(0.39, 0.30, 0.22), 0.18, 0.92)
				pipe.rotation_degrees = Vector3(90.0, float(i * 17), float(i * 8 - 12))


func _style_box(parent: Node3D, box_position: Vector3, box_size: Vector3, tint: Color, metallic: float, roughness: float) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = box_size
	instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.metallic = metallic
	material.roughness = roughness
	instance.material_override = material
	instance.position = box_position
	parent.add_child(instance)
	return instance

func _style_cylinder(parent: Node3D, item_position: Vector3, radius: float, height: float, tint: Color, metallic: float, roughness: float) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 16
	instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.metallic = metallic
	material.roughness = roughness
	instance.material_override = material
	instance.position = item_position
	parent.add_child(instance)
	return instance
