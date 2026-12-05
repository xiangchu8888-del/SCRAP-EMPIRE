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

func _ready() -> void:
	_load_chinese_font()
	_build_environment()
	_build_generator()
	_build_player()
	_load_game()
	_build_interface()
	_refresh_interface()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_save_game()

func _build_environment() -> void:
	var floor_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(26.0, 26.0)
	floor_mesh.mesh = plane
	var floor_material := StandardMaterial3D.new()
	floor_material.albedo_color = Color(0.22, 0.27, 0.24)
	floor_mesh.material_override = floor_material
	add_child(floor_mesh)

	var floor_body := StaticBody3D.new()
	var floor_collision := CollisionShape3D.new()
	var floor_shape := BoxShape3D.new()
	floor_shape.size = Vector3(26.0, 0.2, 26.0)
	floor_collision.shape = floor_shape
	floor_collision.position.y = -0.1
	floor_body.add_child(floor_collision)
	add_child(floor_body)

	_add_static_box(Vector3(0.0, 0.8, -5.0), Vector3(9.0, 1.6, 0.25), Color(0.34, 0.31, 0.25))

	var sunlight := DirectionalLight3D.new()
	sunlight.rotation_degrees = Vector3(-52.0, -28.0, 0.0)
	sunlight.light_energy = 1.25
	add_child(sunlight)

	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = Sky.new()
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.58, 0.61, 0.64)
	environment.ambient_light_energy = 0.7
	world.environment = environment
	add_child(world)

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
		module_body.set_meta("inspected", false)

		var mesh_instance := MeshInstance3D.new()
		var box_mesh := BoxMesh.new()
		box_mesh.size = module_data["size"]
		mesh_instance.mesh = box_mesh
		var material := StandardMaterial3D.new()
		material.albedo_color = module_data["color"]
		material.metallic = 0.32
		mesh_instance.material_override = material
		module_body.add_child(mesh_instance)

		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = module_data["size"]
		collision.shape = shape
		module_body.add_child(collision)
		module_body.position = module_data["position"]
		add_child(module_body)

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

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.position = Vector3(0.0, 1.0, 4.8)
	add_child(player)

	var capsule_collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.34
	capsule.height = 1.8
	capsule_collision.shape = capsule
	player.add_child(capsule_collision)

	var player_mesh := MeshInstance3D.new()
	var player_capsule_mesh := CapsuleMesh.new()
	player_capsule_mesh.radius = 0.32
	player_capsule_mesh.height = 1.75
	player_mesh.mesh = player_capsule_mesh
	var player_material := StandardMaterial3D.new()
	player_material.albedo_color = Color(0.18, 0.32, 0.38)
	player_mesh.material_override = player_material
	player_mesh.position.y = 0.9
	player.add_child(player_mesh)

	camera = Camera3D.new()
	camera.position = Vector3(0.0, 2.65, 5.6)
	camera.rotation.x = deg_to_rad(-18.0)
	camera.current = true
	player.add_child(camera)

	interaction_ray = RayCast3D.new()
	interaction_ray.target_position = Vector3(0.0, 0.0, -8.0)
	interaction_ray.enabled = true
	camera.add_child(interaction_ray)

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
	panel.position = Vector2(18.0, 18.0)
	panel.custom_minimum_size = Vector2(320.0, 0.0)
	ui_root.add_child(panel)

	var layout := VBoxContainer.new()
	panel.add_child(layout)

	var heading := Label.new()
	heading.text = "废品帝国  |  原型 01"
	layout.add_child(heading)

	cash_label = Label.new()
	layout.add_child(cash_label)
	inventory_label = Label.new()
	layout.add_child(inventory_label)
	status_label = Label.new()
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(status_label)

	dismantle_button = Button.new()
	dismantle_button.text = "拆解选中部件"
	dismantle_button.disabled = true
	dismantle_button.pressed.connect(_dismantle_target)
	layout.add_child(dismantle_button)

	inspect_button = Button.new()
	inspect_button.text = "检测隐藏价值"
	inspect_button.disabled = true
	inspect_button.pressed.connect(_inspect_target)
	layout.add_child(inspect_button)

	var next_part_button := Button.new()
	next_part_button.text = "切换下一个部件"
	next_part_button.pressed.connect(_select_next_part)
	layout.add_child(next_part_button)

	var sell_button := Button.new()
	sell_button.text = "出售全部回收物"
	sell_button.pressed.connect(_sell_all_salvage)
	layout.add_child(sell_button)

	var save_button := Button.new()
	save_button.text = "保存游戏"
	save_button.pressed.connect(_save_game)
	layout.add_child(save_button)

	var movement_panel := VBoxContainer.new()
	movement_panel.position = Vector2(18.0, 520.0)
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
	prompt_label.anchor_top = 0.84
	prompt_label.anchor_right = 0.5
	prompt_label.anchor_bottom = 0.84
	prompt_label.offset_left = -280.0
	prompt_label.offset_top = -18.0
	prompt_label.offset_right = 280.0
	prompt_label.offset_bottom = 30.0
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_label.add_theme_font_size_override("font_size", 21)
	ui_root.add_child(prompt_label)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		player.rotate_y(-event.relative.x * 0.0025)
		camera.rotate_x(-event.relative.y * 0.0020)
		camera.rotation.x = clampf(camera.rotation.x, deg_to_rad(-55.0), deg_to_rad(-5.0))
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_E:
			_dismantle_target()
		elif event.keycode == KEY_ESCAPE:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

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
		prompt_label.text = "当前目标：" + _display_module(str(target_module.get_meta("module_label"))) + "  |  点击“拆解选中部件”或按 E"
		dismantle_button.disabled = false
		inspect_button.disabled = inspected_modules.has(str(target_module.get_meta("module_id")))
	else:
		prompt_label.text = "按住鼠标右键拖动调整视角 | 点击屏幕方向键移动 | 点击“切换下一个部件”选择目标"
		dismantle_button.disabled = true
		inspect_button.disabled = true

func _dismantle_target() -> void:
	if not is_instance_valid(target_module):
		return
	var module_id := str(target_module.get_meta("module_id"))
	manual_target_id = ""
	if removed_modules.has(module_id):
		return
	var material_name := str(target_module.get_meta("material_name"))
	var recovered_amount := int(target_module.get_meta("amount"))
	var hidden_bonus := int(target_module.get_meta("hidden_bonus")) if inspected_modules.has(module_id) else 0
	recovered_amount += hidden_bonus
	inventory[material_name] = int(inventory.get(material_name, 0)) + recovered_amount
	removed_modules.append(module_id)
	var recovered_label := str(target_module.get_meta("module_label"))
	target_module.queue_free()
	target_module = null
	status_label.text = "拆解完成：%s\n获得：%d 单位%s（隐藏收益 +%d）| 预估价值：$%d" % [_display_module(recovered_label), recovered_amount, _display_material(material_name), hidden_bonus, recovered_amount * int(MATERIAL_PRICES[material_name])]
	status_label.add_theme_color_override("font_color", Color(0.45, 0.95, 0.62))
	_refresh_interface()
	_save_game(false)

func _get_inventory_value() -> int:
	var total := 0
	for material_name in inventory.keys():
		total += int(inventory[material_name]) * int(MATERIAL_PRICES.get(material_name, 0))
	return total

func _sell_all_salvage() -> void:
	var earned := _get_inventory_value()
	if earned <= 0:
		status_label.text = "当前没有可出售的回收材料，请先拆解发电机部件。"
		status_label.add_theme_color_override("font_color", Color(1.0, 0.72, 0.42))
		return
	cash += earned
	inventory.clear()
	status_label.text = "出售完成！\n本次收入：$%d | 当前资金：$%d" % [earned, cash]
	status_label.add_theme_color_override("font_color", Color(0.45, 0.95, 0.62))
	_refresh_interface()
	_save_game(false)

func _save_game(show_feedback: bool = true) -> void:
	var save_data := {
		"cash": cash,
		"inventory": inventory,
		"removed_modules": removed_modules,
		"inspected_modules": inspected_modules
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		if is_instance_valid(status_label):
			status_label.text = "保存失败：无法写入存档文件。"
		return
	file.store_string(JSON.stringify(save_data))
	if show_feedback and is_instance_valid(status_label):
		status_label.text = "游戏已保存  |  回收场进度已安全保存"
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
	var saved_inspected: Variant = parsed.get("inspected_modules", [])
	if saved_inspected is Array:
		for inspected_id in saved_inspected:
			inspected_modules.append(str(inspected_id))
	var saved_removed: Variant = parsed.get("removed_modules", [])
	if saved_removed is Array:
		for module_id in saved_removed:
			var id := str(module_id)
			removed_modules.append(id)
			var module_node := get_node_or_null(NodePath(id))
			if module_node != null:
				module_node.queue_free()

func _refresh_interface() -> void:
	cash_label.text = "资金：$%d" % cash
	if inventory.is_empty():
		inventory_label.text = "回收材料：（空）"
	else:
		var inventory_lines := PackedStringArray()
		for material_name in inventory.keys():
			inventory_lines.append("%s：%d 单位  ($%d)" % [_display_material(str(material_name)), int(inventory[material_name]), int(inventory[material_name]) * int(MATERIAL_PRICES.get(material_name, 0))])
		inventory_label.text = "回收材料（市场估价 $%d）：\n" % _get_inventory_value() + "\n".join(inventory_lines)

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
	status_label.text = "已选中：" + _display_module(str(target_module.get_meta("module_label"))) + "  |  回收预估价值：$%d" % (int(target_module.get_meta("amount")) * int(MATERIAL_PRICES[str(target_module.get_meta("material_name"))]))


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
	status_label.text = "检测结果：%s\n%s\n发现额外回收量：%d 单位%s，潜在价值 +$%d" % [_display_module(str(target_module.get_meta("module_label"))), condition, bonus, _display_material(material_name), value]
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
