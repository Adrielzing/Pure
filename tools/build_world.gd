extends SceneTree

const TEXELS := 24.0
const STREAM_LEFT := 10.5
const STREAM_RIGHT := 13.6
const TERRACE_Z := -8.0
const TERRACE_Y := 1.2

var mats := {}
var root_node: Node3D
var blocked: Array[Rect2] = []
var rng := RandomNumberGenerator.new()


func _initialize() -> void:
	rng.seed = 12
	setup_input()
	make_materials()
	build_player()
	build_relic()
	build_enemy()
	build_world()
	build_main()
	quit()


func setup_input() -> void:
	var actions := {
		"move_left": [[KEY_LEFT, KEY_A], JOY_BUTTON_DPAD_LEFT, JOY_AXIS_LEFT_X, -1.0],
		"move_right": [[KEY_RIGHT, KEY_D], JOY_BUTTON_DPAD_RIGHT, JOY_AXIS_LEFT_X, 1.0],
		"move_up": [[KEY_UP, KEY_W], JOY_BUTTON_DPAD_UP, JOY_AXIS_LEFT_Y, -1.0],
		"move_down": [[KEY_DOWN, KEY_S], JOY_BUTTON_DPAD_DOWN, JOY_AXIS_LEFT_Y, 1.0],
		"run": [[KEY_SHIFT], JOY_BUTTON_X, -1, 0.0],
		"touch": [[KEY_E, KEY_SPACE, KEY_ENTER], JOY_BUTTON_A, -1, 0.0],
		"restore": [[KEY_R], JOY_BUTTON_Y, -1, 0.0],
		"eye": [[KEY_Q], JOY_BUTTON_LEFT_SHOULDER, -1, 0.0],
		"attack": [[KEY_J], JOY_BUTTON_RIGHT_SHOULDER, -1, 0.0],
		"defend": [[KEY_K], -1, JOY_AXIS_TRIGGER_RIGHT, 1.0],
		"drop": [[KEY_G], -1, -1, 0.0],
		"inventory": [[KEY_I], JOY_BUTTON_BACK, -1, 0.0],
		"era_next": [[KEY_TAB], JOY_BUTTON_Y, -1, 0.0],
		"era_1": [[KEY_1, KEY_KP_1], -1, -1, 0.0],
		"era_2": [[KEY_2, KEY_KP_2], -1, -1, 0.0],
		"era_3": [[KEY_3, KEY_KP_3], -1, -1, 0.0],
		"magnet": [[KEY_F], -1, JOY_AXIS_TRIGGER_LEFT, 1.0],
		"pole": [[KEY_C], JOY_BUTTON_RIGHT_STICK, -1, 0.0],
		"ride": [[KEY_V], JOY_BUTTON_LEFT_STICK, -1, 0.0],
		"energy": [[KEY_L], JOY_BUTTON_B, -1, 0.0],
		"fish": [[KEY_T], JOY_BUTTON_B, -1, 0.0],
		"cancel": [[KEY_ESCAPE], JOY_BUTTON_B, -1, 0.0],
		"pause": [[KEY_P], JOY_BUTTON_START, -1, 0.0],
	}
	for action in actions:
		var data: Array = actions[action]
		var events := []
		for code in data[0]:
			var key := InputEventKey.new()
			key.physical_keycode = code
			events.append(key)
		if data[1] >= 0:
			var button := InputEventJoypadButton.new()
			button.device = -1
			button.button_index = data[1]
			events.append(button)
		if action == "attack" or action == "defend":
			var click := InputEventMouseButton.new()
			click.button_index = MOUSE_BUTTON_LEFT if action == "attack" else MOUSE_BUTTON_RIGHT
			events.append(click)
		if data[2] >= 0:
			var axis := InputEventJoypadMotion.new()
			axis.device = -1
			axis.axis = data[2]
			axis.axis_value = data[3]
			events.append(axis)
		ProjectSettings.set_setting("input/" + action, {"deadzone": 0.3, "events": events})
	ProjectSettings.save()


func store(resource: Resource, path: String) -> Resource:
	ResourceSaver.save(resource, path)
	resource.take_over_path(path)
	return resource


func make_materials() -> void:
	for tile in ["grass", "cobble", "stone_wall", "plaster", "wood", "wood_dark", "roof_red", "roof_blue"]:
		var texture: Texture2D = load("res://art/tiles/%s.png" % tile)
		var m := StandardMaterial3D.new()
		m.albedo_texture = texture
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		m.roughness = 0.95
		m.metallic_specular = 0.2
		m.uv1_triplanar = true
		m.uv1_world_triplanar = not tile.begins_with("roof")
		m.uv1_triplanar_sharpness = 60.0
		m.uv1_scale = Vector3.ONE * TEXELS / texture.get_width()
		mats[tile] = store(m, "res://materials/%s.tres" % tile)
	for prop in ["door", "crate", "window"]:
		var m := StandardMaterial3D.new()
		m.albedo_texture = load("res://art/props/%s.png" % prop)
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		m.roughness = 0.9
		if prop == "crate":
			m.uv1_scale = Vector3(3, 2, 1)
		if prop == "window":
			m.emission_enabled = true
			m.emission_texture = load("res://art/props/window_glow.png")
			m.emission_energy_multiplier = 0.75
		mats[prop] = store(m, "res://materials/%s.tres" % prop)
	for prop in ["tree_green", "tree_gold", "tree_red", "tree_pink", "tree_snow", "bush", "barrel", "tuft_1", "tuft_2", "tuft_3", "tuft_4", "tuft_5"]:
		var wind := 0.0
		if prop.begins_with("tree"):
			wind = 0.06
		elif prop.begins_with("tuft"):
			wind = 0.05
		elif prop == "bush":
			wind = 0.02
		mats[prop] = sprite_material("res://art/props/%s.png" % prop, wind, "res://materials/%s.tres" % prop)
	var water := ShaderMaterial.new()
	water.shader = load("res://shaders/water.gdshader")
	water.set_shader_parameter("water_texture", load("res://art/tiles/water.png"))
	mats["water"] = store(water, "res://materials/water.tres")
	var ice := ShaderMaterial.new()
	ice.shader = load("res://shaders/ice.gdshader")
	ice.set_shader_parameter("ice_texture", load("res://art/tiles/ice.png"))
	mats["ice"] = store(ice, "res://materials/ice.tres")
	var relics := sprite_material("res://art/relics/relics.png", 0.0, "res://materials/relics.tres") as ShaderMaterial
	relics.set_shader_parameter("glow_texture", load("res://art/relics/relics_glow.png"))
	relics.set_shader_parameter("glow_energy", 1.5)
	ResourceSaver.save(relics, "res://materials/relics.tres")
	mats["relics"] = relics
	var plate := StandardMaterial3D.new()
	plate.albedo_texture = load("res://art/tiles/iron_plate.png")
	plate.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	plate.metallic = 0.35
	plate.roughness = 0.45
	plate.uv1_triplanar = true
	plate.uv1_triplanar_sharpness = 60.0
	plate.uv1_scale = Vector3.ONE * 0.5
	mats["iron_plate"] = store(plate, "res://materials/iron_plate.tres")
	var hologram := ShaderMaterial.new()
	hologram.shader = load("res://shaders/hologram.gdshader")
	store(hologram, "res://materials/hologram.tres")
	var gold := plain(Color("ffc93c"), "gold") as StandardMaterial3D
	gold.metallic = 0.6
	gold.roughness = 0.3
	ResourceSaver.save(gold, "res://materials/gold.tres")
	mats["iron"] = plain(Color("2f2a34"), "iron")
	mats["lamp"] = plain(Color("ffd98a"), "lamp", 2.0)
	mats["crystal"] = plain(Color("6fd8ff"), "crystal", 1.0)


func plain(color: Color, id: String, glow := 0.0) -> Material:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.5
	if glow > 0.0:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = glow
	return store(m, "res://materials/%s.tres" % id)


func sprite_material(path: String, wind: float, save_path: String) -> Material:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/pixel_sprite.gdshader")
	m.set_shader_parameter("albedo_texture", load(path))
	m.set_shader_parameter("wind", wind)
	return store(m, save_path)


func own(node: Node, scene_root: Node) -> void:
	for child in node.get_children():
		child.owner = scene_root
		if child.scene_file_path.is_empty():
			own(child, scene_root)


func save_scene(node: Node, path: String) -> void:
	own(node, node)
	var packed := PackedScene.new()
	packed.pack(node)
	print(path, " ", error_string(ResourceSaver.save(packed, path)))


func group(id: String, parent: Node, at := Vector3.ZERO) -> Node3D:
	var n := Node3D.new()
	n.name = id
	n.position = at
	parent.add_child(n, true)
	return n


func block(parent: Node, id: String, size: Vector3, at: Vector3, material: String, solid := false, turn := Vector3.ZERO) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = mats[material]
	var n := MeshInstance3D.new()
	n.name = id
	n.mesh = mesh
	n.position = at
	n.rotation_degrees = turn
	parent.add_child(n, true)
	if solid:
		collider(n, size)
	return n


func collider(parent: Node, size: Vector3, at := Vector3.ZERO, turn := Vector3.ZERO) -> void:
	var body := StaticBody3D.new()
	body.name = "Body"
	body.position = at
	body.rotation_degrees = turn
	var shape := CollisionShape3D.new()
	shape.name = "Shape"
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	parent.add_child(body, true)


func billboard(parent: Node, id: String, at: Vector3, flip := false, size := 1.0) -> MeshInstance3D:
	var texture: Texture2D = load("res://art/props/%s.png" % id)
	var mesh := QuadMesh.new()
	mesh.size = Vector2(texture.get_width(), texture.get_height()) / TEXELS * size
	mesh.center_offset = Vector3(0, mesh.size.y * 0.5, 0)
	mesh.material = mats[id]
	var n := MeshInstance3D.new()
	n.name = id.to_pascal_case()
	n.mesh = mesh
	n.position = at
	if flip:
		n.rotation_degrees.y = 180.0
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	parent.add_child(n, true)
	return n


func quad(parent: Node, id: String, material: String, size: Vector2, at: Vector3) -> void:
	var mesh := QuadMesh.new()
	mesh.size = size
	mesh.material = mats[material]
	var n := MeshInstance3D.new()
	n.name = id
	n.mesh = mesh
	n.position = at
	parent.add_child(n, true)


func omni(parent: Node, at: Vector3, color: Color, energy: float, reach: float, shadows := false) -> void:
	var l := OmniLight3D.new()
	l.name = "Glow"
	l.position = at
	l.light_color = color
	l.light_energy = energy
	l.omni_range = reach
	l.shadow_enabled = shadows
	l.light_volumetric_fog_energy = 1.6
	l.set_script(load("res://scripts/flicker_light.gd"))
	parent.add_child(l, true)


func build_player() -> void:
	var player := CharacterBody3D.new()
	player.name = "Player"
	player.set_script(load("res://scripts/player.gd"))
	player.floor_snap_length = 0.4
	player.floor_max_angle = deg_to_rad(50.0)
	var shape := CollisionShape3D.new()
	shape.name = "Shape"
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.3
	capsule.height = 1.4
	shape.shape = capsule
	shape.position.y = 0.7
	player.add_child(shape)
	var sprite := Sprite3D.new()
	sprite.name = "Sprite"
	sprite.texture = load("res://art/characters/traveler.png")
	sprite.hframes = 21
	sprite.vframes = 3
	sprite.pixel_size = 1.0 / TEXELS
	sprite.offset = Vector2(0, 17.5)
	var look := sprite_material("res://art/characters/traveler.png", 0.0, "res://materials/traveler.tres") as ShaderMaterial
	look.set_shader_parameter("glow_texture", load("res://art/characters/traveler_glow.png"))
	look.set_shader_parameter("glow_energy", 1.4)
	ResourceSaver.save(look, "res://materials/traveler.tres")
	sprite.material_override = look
	sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	player.add_child(sprite)
	var glove := Node3D.new()
	glove.name = "Glove"
	glove.set_script(load("res://scripts/abstraction/glove.gd"))
	var light := OmniLight3D.new()
	light.name = "Light"
	light.light_color = Color("5ff2e4")
	light.light_energy = 0.35
	light.omni_range = 1.8
	glove.add_child(light)
	var burst := particles("Burst", glove, Vector3.ZERO, 46, 1.1, Color("7ff5ea"), 0.07, true)
	burst.emitting = false
	burst.one_shot = true
	burst.explosiveness = 0.85
	burst.preprocess = 0.0
	burst.top_level = true
	var spray := burst.process_material as ParticleProcessMaterial
	spray.emission_box_extents = Vector3(0.35, 0.25, 0.35)
	spray.direction = Vector3.UP
	spray.spread = 70.0
	spray.initial_velocity_min = 0.6
	spray.initial_velocity_max = 2.0
	player.add_child(glove)
	player.add_child(build_time_eye())
	player.add_child(build_combat())
	player.add_child(build_magnet())
	var energy := Node3D.new()
	energy.name = "Energy"
	energy.set_script(load("res://scripts/energy/energy.gd"))
	player.add_child(energy)
	player.collision_mask = 5
	save_scene(player, "res://scenes/player.tscn")


func build_time_eye() -> Node3D:
	var node := Node3D.new()
	node.name = "TimeEye"
	node.set_script(load("res://scripts/time_eye/time_eye.gd"))
	var eye := Sprite3D.new()
	eye.name = "Eye"
	eye.texture = load("res://art/relics/time_eye.png")
	eye.hframes = 4
	eye.pixel_size = 0.55 / TEXELS
	eye.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	eye.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	eye.shaded = false
	eye.modulate = Color(1.25, 1.2, 1.1)
	eye.position = Vector3(0, 2.25, 0.1)
	eye.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	eye.visible = false
	node.add_child(eye)
	var light := OmniLight3D.new()
	light.name = "Light"
	light.position = Vector3(0, 1.9, 0.8)
	light.light_energy = 0.0
	light.omni_range = 4.0
	node.add_child(light)
	var burst := particles("Burst", node, Vector3.ZERO, 60, 1.0, Color.WHITE, 0.06, true)
	burst.emitting = false
	burst.one_shot = true
	burst.explosiveness = 0.9
	burst.preprocess = 0.0
	burst.top_level = true
	var spray := burst.process_material as ParticleProcessMaterial
	spray.emission_box_extents = Vector3(0.15, 0.45, 0.05)
	spray.spread = 180.0
	spray.initial_velocity_min = 0.5
	spray.initial_velocity_max = 1.8
	return node


func build_magnet() -> Node3D:
	var node := Node3D.new()
	node.name = "Magnet"
	node.set_script(load("res://scripts/magnet/magnet.gd"))
	var field := MeshInstance3D.new()
	field.name = "Field"
	var plane := PlaneMesh.new()
	plane.size = Vector2.ONE * 15.0
	field.mesh = plane
	var waves := ShaderMaterial.new()
	waves.shader = load("res://shaders/magnet_field.gdshader")
	field.material_override = waves
	field.position.y = 0.1
	field.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	field.visible = false
	node.add_child(field)
	var light := OmniLight3D.new()
	light.name = "Light"
	light.omni_range = 2.6
	light.light_energy = 0.0
	node.add_child(light)
	var skate := Sprite3D.new()
	skate.name = "Skate"
	skate.texture = load("res://art/magnet/skate.png")
	skate.hframes = 4
	skate.vframes = 2
	skate.pixel_size = 1.0 / TEXELS
	skate.material_override = sprite_material("res://art/magnet/skate.png", 0.0, "res://materials/skate.tres")
	skate.visible = false
	node.add_child(skate)
	return node


func build_magnet_pickup() -> Node3D:
	var node := Node3D.new()
	node.name = "MagnetPickup"
	node.set_script(load("res://scripts/magnet/magnet_pickup.gd"))
	var sprite := Sprite3D.new()
	sprite.name = "Sprite"
	sprite.texture = load("res://art/magnet/magnet.png")
	sprite.hframes = 4
	sprite.pixel_size = 1.0 / TEXELS
	sprite.material_override = sprite_material("res://art/magnet/magnet.png", 0.0, "res://materials/magnet.tres")
	node.add_child(sprite)
	var light := OmniLight3D.new()
	light.position = Vector3(0, 0.7, 0.5)
	light.light_color = Color("ffd0c0")
	light.light_energy = 1.2
	light.omni_range = 2.4
	node.add_child(light)
	return node


func build_combat() -> Node3D:
	var node := Node3D.new()
	node.name = "Combat"
	node.set_script(load("res://scripts/combat/combat.gd"))
	var slash := MeshInstance3D.new()
	slash.name = "Slash"
	var quad := QuadMesh.new()
	quad.size = Vector2(5, 5)
	slash.mesh = quad
	var look := ShaderMaterial.new()
	look.shader = load("res://shaders/slash.gdshader")
	slash.material_override = look
	slash.position.y = 0.55
	slash.rotation_degrees.x = -65.0
	slash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	slash.visible = false
	node.add_child(slash)
	return node


func build_enemy() -> void:
	var enemy := CharacterBody3D.new()
	enemy.name = "Enemy"
	enemy.set_script(load("res://scripts/combat/enemy.gd"))
	enemy.collision_layer = 2
	enemy.collision_mask = 5
	var shape := CollisionShape3D.new()
	shape.name = "Shape"
	var ball := SphereShape3D.new()
	ball.radius = 0.35
	shape.shape = ball
	shape.position.y = 0.35
	enemy.add_child(shape)
	for id in ["Sprite", "Stars"]:
		var sprite := Sprite3D.new()
		sprite.name = id
		var sheet := "enemies" if id == "Sprite" else "combat"
		sprite.texture = load("res://art/combat/%s.png" % sheet)
		sprite.hframes = 9 if id == "Sprite" else 4
		sprite.vframes = 28 if id == "Sprite" else 4
		sprite.pixel_size = 1.0 / TEXELS
		sprite.offset = Vector2(0, 16 if id == "Sprite" else 14)
		sprite.material_override = sprite_material("res://art/combat/%s.png" % sheet, 0.0, "res://materials/%s.tres" % sheet)
		enemy.add_child(sprite)
	var stars: Sprite3D = enemy.get_node("Stars")
	stars.frame = 15
	stars.position = Vector3(0, 0.55, 0.05)
	stars.visible = false
	stars.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	save_scene(enemy, "res://scenes/enemy.tscn")


func build_relic() -> void:
	var relic := Node3D.new()
	relic.name = "Relic"
	relic.set_script(load("res://scripts/time_eye/relic.gd"))
	var sprite := Sprite3D.new()
	sprite.name = "Sprite"
	sprite.texture = load("res://art/relics/relics.png")
	sprite.hframes = 4
	sprite.vframes = 3
	sprite.pixel_size = 1.0 / TEXELS
	sprite.material_override = mats["relics"]
	relic.add_child(sprite)
	var light := OmniLight3D.new()
	light.name = "Light"
	light.position = Vector3(0, 0.5, 0.3)
	light.omni_range = 3.0
	light.light_energy = 0.0
	relic.add_child(light)
	save_scene(relic, "res://scenes/relic.tscn")


func build_world() -> void:
	root_node = Node3D.new()
	root_node.name = "World"
	build_terrain()
	build_stairs()
	build_house("HouseRed", Vector3(-6.4, 0, -5.4), Vector3(5.6, 2.9, 3.8), "roof_red")
	build_house("HouseBlue", Vector3(6.3, 0, -5.6), Vector3(4.8, 2.7, 3.6), "roof_blue")
	build_bridge()
	build_well(Vector3(3.6, 0, 0.2))
	build_shrine(Vector3(0, TERRACE_Y, -13.0))
	build_props()
	build_nature()
	build_limits()
	save_scene(root_node, "res://scenes/world.tscn")


func build_terrain() -> void:
	var t := group("Terrain", root_node)
	block(t, "GroundLeft", Vector3(46.5, 2, 26), Vector3(-12.75, -1, 5), "grass", true)
	block(t, "GroundRight", Vector3(24, 2, 26), Vector3(25.6, -1, 5), "grass", true)
	block(t, "TerraceLeft", Vector3(46.5, 3.2, 24), Vector3(-12.75, -0.4, -20), "grass", true)
	block(t, "TerraceRight", Vector3(24, 3.2, 24), Vector3(25.6, -0.4, -20), "grass", true)
	block(t, "WallLeft", Vector3(34.2, 1.1, 0.3), Vector3(-18.9, 0.55, -7.95), "stone_wall")
	block(t, "WallMiddle", Vector3(8.7, 1.1, 0.3), Vector3(6.15, 0.55, -7.95), "stone_wall")
	block(t, "WallRight", Vector3(24, 1.1, 0.3), Vector3(25.6, 0.55, -7.95), "stone_wall")
	for x in [STREAM_LEFT + 0.05, STREAM_RIGHT - 0.05]:
		block(t, "Bank", Vector3(0.3, 1.5, 26), Vector3(x, -0.72, 5), "stone_wall")
		block(t, "BankHigh", Vector3(0.3, 3, 24), Vector3(x, -0.35, -20), "stone_wall")
	block(t, "StreamBed", Vector3(4, 0.2, 60), Vector3(12.05, -1.6, -6), "cobble")
	build_stream()
	for r in [
		Rect2(-3.6, -2.6, 9.2, 5.2), Rect2(-1.6, -5.8, 3.2, 3.4), Rect2(5.4, -0.4, 5.2, 2.2), Rect2(-7.4, -1.6, 4.0, 1.8),
		Rect2(-7.2, -3.6, 1.6, 2.2), Rect2(5.5, -3.9, 1.6, 3.6), Rect2(-1.0, 2.4, 2.2, 9.0), Rect2(13.5, -0.4, 5.0, 2.2),
	]:
		blocked.append(r)
		var c: Vector2 = r.get_center()
		block(t, "Path", Vector3(r.size.x, 0.1, r.size.y), Vector3(c.x, 0.0 + 0.0007 * blocked.size(), c.y), "cobble")
	var upper := Rect2(-1.5, -12.0, 3.0, 4.0)
	blocked.append(upper)
	block(t, "PathHigh", Vector3(3.0, 0.1, 4.0), Vector3(0, TERRACE_Y, -10.0), "cobble")


func build_stream() -> void:
	var stream := abstract_group("Stream", root_node, Vector3(12.05, 0, -6), "abstract_water", "Agua", Vector3.ZERO, Vector3(3.5, 2.0, 40))
	var plane := PlaneMesh.new()
	plane.size = Vector2(3.1, 60)
	plane.material = mats["water"]
	var surface := MeshInstance3D.new()
	surface.name = "Surface"
	surface.mesh = plane
	surface.position.y = -0.42
	stream.add_child(surface)
	block(stream, "Ice", Vector3(3.0, 0.5, 60), Vector3(0, -0.28, 0), "ice")
	var body := StaticBody3D.new()
	body.name = "IceBody"
	body.set_meta("slippery", true)
	var shape := CollisionShape3D.new()
	shape.name = "Shape"
	var box := BoxShape3D.new()
	box.size = Vector3(3.1, 0.5, 40)
	shape.shape = box
	shape.disabled = true
	body.position.y = -0.27
	body.add_child(shape)
	stream.add_child(body)
	var barriers := group("Barriers", stream)
	for x in [STREAM_LEFT - 12.05, STREAM_RIGHT - 12.05]:
		collider(barriers, Vector3(0.2, 3, 8.2), Vector3(x, 0.8, 11.8))
		collider(barriers, Vector3(0.2, 3, 7.7), Vector3(x, 0.8, 1.85))
	for wall in barriers.find_children("*", "StaticBody3D", true, false):
		wall.collision_layer = 4
	steam(stream, Vector3(0, -0.7, 4), Vector3(1.4, 0.1, 12), 900, 0.17)


func abstract_group(id: String, parent: Node, at: Vector3, script: String, title: String, reach_center: Vector3, reach_size: Vector3) -> Node3D:
	var n := group(id, parent, at)
	n.set_script(load("res://scripts/abstraction/%s.gd" % script))
	n.set("title", title)
	n.set("reach_center", reach_center)
	n.set("reach_size", reach_size)
	return n


func steam(parent: Node, at: Vector3, extents: Vector3, count: int, size: float) -> void:
	var p := particles("Steam", parent, at, count, 3.2, Color(0.92, 0.96, 1.0, 0.34), size, false)
	p.emitting = false
	p.preprocess = 0.0
	var m := p.process_material as ParticleProcessMaterial
	m.emission_box_extents = extents
	m.direction = Vector3(0.15, 1, 0)
	m.spread = 18.0
	m.initial_velocity_min = 0.4
	m.initial_velocity_max = 0.9


func build_stairs() -> void:
	var s := group("Stairs", root_node)
	for i in 5:
		var h := TERRACE_Y * (5 - i) / 5.0
		block(s, "Step", Vector3(3.2, h, 0.48), Vector3(0, h * 0.5, TERRACE_Z + 0.24 + i * 0.48), "stone_wall")
	var angle := rad_to_deg(atan2(TERRACE_Y, 2.4))
	collider(s, Vector3(3.2, 0.2, 2.8), Vector3(0, 0.52, -6.8), Vector3(angle, 0, 0))
	for x in [-1.85, 1.85]:
		block(s, "Rail", Vector3(0.5, 1.5, 2.7), Vector3(x, 0.75, -6.75), "stone_wall", true)
		block(s, "RailTop", Vector3(0.66, 0.14, 2.86), Vector3(x, 1.55, -6.75), "stone_wall")


func build_house(id: String, at: Vector3, size: Vector3, roof: String) -> void:
	var h := group(id, root_node, at)
	blocked.append(Rect2(at.x - size.x * 0.5 - 0.3, at.z - size.z * 0.5, size.x + 0.6, size.z + 0.7))
	block(h, "Walls", size, Vector3(0, size.y * 0.5, 0), "plaster", true)
	block(h, "Base", Vector3(size.x + 0.2, 0.7, size.z + 0.2), Vector3(0, 0.35, 0), "stone_wall")
	var front := size.z * 0.5
	for x in [-size.x * 0.5, size.x * 0.5]:
		block(h, "Corner", Vector3(0.24, size.y, 0.24), Vector3(x, size.y * 0.5, front), "wood_dark")
	for y in [size.y * 0.52, size.y - 0.1]:
		block(h, "Beam", Vector3(size.x, 0.2, 0.14), Vector3(0, y, front + 0.03), "wood_dark")
	for x in [-size.x * 0.17, size.x * 0.17]:
		block(h, "Post", Vector3(0.18, size.y - 0.7, 0.12), Vector3(x, size.y * 0.5 + 0.35, front + 0.03), "wood_dark")
	var rise := 1.75
	var half := size.z * 0.5 + 0.5
	var slope := atan2(rise, half)
	var length := sqrt(rise * rise + half * half) + 0.12
	for side in [1.0, -1.0]:
		block(h, "Roof", Vector3(size.x + 0.9, 0.2, length), Vector3(0, size.y + rise * 0.5 - 0.08, side * half * 0.5), roof, false, Vector3(rad_to_deg(slope) * side, 0, 0))
	block(h, "Ridge", Vector3(size.x + 1.0, 0.24, 0.3), Vector3(0, size.y + rise + 0.02, 0), "wood_dark")
	block(h, "Eave", Vector3(size.x + 0.94, 0.16, 0.12), Vector3(0, size.y - 0.09, half), "wood_dark")
	var gable := PrismMesh.new()
	gable.size = Vector3(size.z, rise * 0.88, size.x - 0.04)
	gable.material = mats["plaster"]
	var g := MeshInstance3D.new()
	g.name = "Gable"
	g.mesh = gable
	g.position = Vector3(0, size.y + rise * 0.44, 0)
	g.rotation_degrees.y = 90.0
	h.add_child(g)
	block(h, "Chimney", Vector3(0.7, 1.7, 0.7), Vector3(size.x * 0.3, size.y + rise * 0.8, -0.5), "stone_wall")
	smoke(h, Vector3(size.x * 0.3, size.y + rise * 0.8 + 0.9, -0.5))
	quad(h, "Door", "door", Vector2(28, 42) / TEXELS, Vector3(0, 0.89, front + 0.125))
	block(h, "Doorstep", Vector3(1.6, 0.16, 0.6), Vector3(0, 0.08, front + 0.35), "stone_wall")
	for x in [-size.x * 0.33, size.x * 0.33]:
		quad(h, "Window", "window", Vector2(24, 28) / TEXELS, Vector3(x, 1.62, front + 0.11))
		omni(h, Vector3(x, 1.5, front + 0.8), Color("ffb45e"), 0.55, 3.2)
		block(h, "FlowerBox", Vector3(1.0, 0.2, 0.26), Vector3(x, 0.98, front + 0.2), "wood")
		for k in 3:
			billboard(h, "tuft_%d" % rng.randi_range(3, 5), Vector3(x - 0.3 + k * 0.3, 1.02, front + 0.22 + k * 0.01), false, 0.75)


func smoke(parent: Node, at: Vector3) -> void:
	var p := particles("Smoke", parent, at, 14, 4.5, Color(0.75, 0.72, 0.8, 0.30), 0.34, false)
	var m := p.process_material as ParticleProcessMaterial
	m.direction = Vector3(0.35, 1, 0)
	m.spread = 12.0
	m.initial_velocity_min = 0.45
	m.initial_velocity_max = 0.75
	m.emission_box_extents = Vector3(0.12, 0.05, 0.12)


func particles(id: String, parent: Node, at: Vector3, count: int, life: float, color: Color, size: float, glow: bool) -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.name = id
	p.position = at
	p.amount = count
	p.lifetime = life
	p.preprocess = life
	p.visibility_aabb = AABB(Vector3(-16, -3, -16), Vector3(32, 12, 32))
	var m := ParticleProcessMaterial.new()
	m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	m.gravity = Vector3.ZERO
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.25, 0.7, 1.0])
	fade.colors = PackedColorArray([Color(1, 1, 1, 0), Color.WHITE, Color.WHITE, Color(1, 1, 1, 0)])
	var ramp := GradientTexture1D.new()
	ramp.gradient = fade
	m.color_ramp = ramp
	p.process_material = m
	var mesh := QuadMesh.new()
	mesh.size = Vector2.ONE * size
	var look := StandardMaterial3D.new()
	look.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	look.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	look.vertex_color_use_as_albedo = true
	look.albedo_color = color
	if glow:
		look.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		look.albedo_color = Color(color.r * 1.5, color.g * 1.5, color.b * 1.5, color.a)
	mesh.material = look
	p.draw_pass_1 = mesh
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(p, true)
	return p


func build_bridge() -> void:
	var b := abstract_group("Bridge", root_node, Vector3(12.05, 0, 0.7), "abstract_bridge", "Puente", Vector3(0, 0.4, 0), Vector3(4.2, 1.2, 2.0))
	block(b, "Deck", Vector3(4.0, 0.18, 2.0), Vector3(0, 0.02, 0), "wood")
	collider(b, Vector3(4.4, 0.3, 2.0), Vector3(0, -0.04, 0))
	for z in [-1.0, 1.0]:
		collider(b, Vector3(4.0, 1.6, 0.16), Vector3(0, 0.8, z))
		var tall: bool = z < 0.0
		block(b, "Handrail", Vector3(4.2, 0.12, 0.14), Vector3(0, 0.86 if tall else 0.2, z), "wood")
		if tall:
			block(b, "Rail", Vector3(4.0, 0.08, 0.08), Vector3(0, 0.5, z), "wood_dark")
		for x in [-1.9, -0.65, 0.65, 1.9]:
			block(b, "Post", Vector3(0.18, 1.2 if tall else 0.5, 0.18), Vector3(x, 0.4 if tall else 0.08, z), "wood_dark")
	blocked.append(Rect2(9.8, -0.6, 4.6, 2.6))


func build_well(at: Vector3) -> void:
	var w := abstract_group("Well", root_node, at, "abstract_water", "Agua del pozo", Vector3(0, 0.5, 0), Vector3(1.7, 1, 1.7))
	w.set("wave_reach", 3.0)
	for side in [[Vector3(1.7, 0.75, 0.3), Vector3(0, 0.38, 0.7)], [Vector3(1.7, 0.75, 0.3), Vector3(0, 0.38, -0.7)], [Vector3(0.3, 0.75, 1.1), Vector3(0.7, 0.38, 0)], [Vector3(0.3, 0.75, 1.1), Vector3(-0.7, 0.38, 0)]]:
		block(w, "Stone", side[0], side[1], "stone_wall")
	block(w, "Surface", Vector3(1.1, 0.1, 1.1), Vector3(0, 0.45, 0), "water")
	block(w, "Ice", Vector3(1.1, 0.2, 1.1), Vector3(0, 0.52, 0), "ice")
	steam(w, Vector3(0, 0.5, 0), Vector3(0.4, 0.05, 0.4), 70, 0.1)
	collider(w, Vector3(1.7, 2, 1.7), Vector3(0, 1, 0))
	for x in [-0.72, 0.72]:
		block(w, "Post", Vector3(0.14, 1.9, 0.14), Vector3(x, 0.95, 0), "wood_dark")
	block(w, "Axle", Vector3(1.5, 0.1, 0.1), Vector3(0, 1.45, 0), "wood")
	for s in [1.0, -1.0]:
		block(w, "Roof", Vector3(2.0, 0.1, 0.95), Vector3(0, 2.05, s * 0.38), "roof_red", false, Vector3(36.0 * s, 0, 0))
	blocked.append(Rect2(at.x - 1.1, at.z - 1.1, 2.2, 2.2))


func build_shrine(at: Vector3) -> void:
	var s := group("Shrine", root_node, at)
	block(s, "Base", Vector3(3.4, 0.3, 3.0), Vector3(0, 0.15, 0), "stone_wall", true)
	block(s, "Plinth", Vector3(1.6, 0.7, 1.4), Vector3(0, 0.6, 0), "stone_wall", true)
	for x in [-1.4, 1.4]:
		block(s, "Pillar", Vector3(0.42, 2.7, 0.42), Vector3(x, 1.5, -0.9), "stone_wall")
		block(s, "PillarTop", Vector3(0.62, 0.2, 0.62), Vector3(x, 2.9, -0.9), "stone_wall")
	block(s, "Lintel", Vector3(3.7, 0.34, 0.5), Vector3(0, 3.15, -0.9), "stone_wall")
	var crystal := Node3D.new()
	crystal.name = "Crystal"
	crystal.position = Vector3(0, 1.85, 0)
	crystal.set_script(load("res://scripts/floating_crystal.gd"))
	for flip in [1.0, -1.0]:
		var mesh := CylinderMesh.new()
		mesh.top_radius = 0.0
		mesh.bottom_radius = 0.34
		mesh.height = 0.75 if flip > 0.0 else 0.5
		mesh.radial_segments = 6
		mesh.rings = 0
		mesh.material = mats["crystal"]
		var n := MeshInstance3D.new()
		n.name = "Half"
		n.mesh = mesh
		n.position.y = mesh.height * 0.5 * flip
		n.rotation_degrees.x = 0.0 if flip > 0.0 else 180.0
		crystal.add_child(n, true)
	s.add_child(crystal)
	omni(s, Vector3(0, 2.0, 0.7), Color("62cfff"), 2.4, 7.0, true)
	var core := abstract_group("Core", s, Vector3.ZERO, "abstract_crystal", "Cristal", Vector3(0, 0.8, 0.2), Vector3(3.4, 1.6, 2.6))
	core.name = "Core"
	var motes := particles("Motes", s, Vector3(0, 1.6, 0), 26, 3.5, Color("8fe6ff"), 0.05, true)
	var m := motes.process_material as ParticleProcessMaterial
	m.emission_box_extents = Vector3(1.2, 0.8, 0.8)
	m.direction = Vector3.UP
	m.initial_velocity_min = 0.15
	m.initial_velocity_max = 0.4
	blocked.append(Rect2(at.x - 2.0, at.z - 1.8, 4.0, 3.6))


func lamp(parent: Node, at: Vector3) -> void:
	var l := abstract_group("Lamp", parent, at, "abstract_lamp", "Farol", Vector3(0, 1, 0), Vector3(0.3, 2, 0.3))
	block(l, "Foot", Vector3(0.36, 0.2, 0.36), Vector3(0, 0.1, 0), "stone_wall")
	block(l, "Pole", Vector3(0.1, 2.2, 0.1), Vector3(0, 1.2, 0), "iron")
	var glass := block(l, "Glass", Vector3(0.24, 0.32, 0.24), Vector3(0, 2.42, 0), "lamp")
	glass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	block(l, "Cap", Vector3(0.38, 0.08, 0.38), Vector3(0, 2.62, 0), "iron")
	block(l, "Tip", Vector3(0.16, 0.1, 0.16), Vector3(0, 2.7, 0), "iron")
	collider(l, Vector3(0.3, 2.4, 0.3), Vector3(0, 1.2, 0))
	omni(l, Vector3(0, 2.3, 0.25), Color("ffb964"), 1.5, 5.5, true)


func build_props() -> void:
	var p := group("Props", root_node)
	for at in [Vector3(-3.4, 0, -2.9), Vector3(2.5, 0, -4.4), Vector3(-1.5, 0, 3.2), Vector3(9.4, 0, 2.3), Vector3(-2.3, TERRACE_Y, -9.0), Vector3(15.2, 0, -0.9), Vector3(15.3, 0, 4.0)]:
		lamp(p, at)
		blocked.append(Rect2(at.x - 0.3, at.z - 0.3, 0.6, 0.6))
	for c in [[Vector3(-9.8, 0.45, -2.6), 0.9], [Vector3(-9.0, 0.4, -2.2), 0.8], [Vector3(-9.6, 1.25, -2.65), 0.7], [Vector3(9.3, 0.42, -3.0), 0.84]]:
		block(p, "Crate", Vector3.ONE * c[1], c[0], "crate", true, Vector3(0, rng.randf_range(-6, 6), 0))
	for at in [Vector3(-2.7, 0, 0.9), Vector3(6.6, 0, 2.6), Vector3(-4.6, 0, -0.9), Vector3(8.4, 0, -1.4)]:
		var c := abstract_group("AbstractCrate", p, at, "abstract_crate", "Caja", Vector3(0, 0.45, 0), Vector3(0.9, 0.9, 0.9))
		if at.z < 0.0:
			c.set("matter_index", 4)
		block(c, "Mesh", Vector3.ONE * 0.9, Vector3(0, 0.45, 0), "crate", true)
		blocked.append(Rect2(at.x - 0.6, at.z - 0.6, 1.2, 1.2))
	for at in [Vector3(-3.0, 0, -3.5), Vector3(8.5, 0, -3.2), Vector3(3.6, 0, -3.4), Vector3(-9.9, 0, -1.6)]:
		billboard(p, "barrel", at)
		collider(p, Vector3(0.8, 1.6, 0.5), at + Vector3(0, 0.8, 0))
		blocked.append(Rect2(at.x - 0.5, at.z - 0.4, 1.0, 0.8))
	for i in 7:
		var x := -11.6 + i * 1.3
		block(p, "FencePost", Vector3(0.16, 0.95, 0.16), Vector3(x, 0.47, 4.6), "wood_dark")
	for y in [0.4, 0.75]:
		block(p, "FenceRail", Vector3(7.9, 0.1, 0.08), Vector3(-7.7, y, 4.6), "wood")
	collider(p, Vector3(8.0, 1.6, 0.2), Vector3(-7.7, 0.8, 4.6))


func free_spot(x: float, z: float, margin: float) -> bool:
	if x > STREAM_LEFT - 0.3 and x < STREAM_RIGHT + 0.3:
		return false
	if absf(z - TERRACE_Z) < 0.4 or (absf(x) < 2.3 and z > TERRACE_Z and z < -5.2):
		return false
	for r in blocked:
		if r.grow(margin).has_point(Vector2(x, z)):
			return false
	return true


func tree(parent: Node, kind: String, at: Vector3, size: float) -> void:
	billboard(parent, kind, at, rng.randf() < 0.5, size)
	var back := billboard(parent, kind, at + Vector3(rng.randf_range(-0.25, 0.25), -0.02, -0.45), rng.randf() < 0.5, size * 1.04)
	back.name = "TreeBack"
	collider(parent, Vector3(0.6, 3, 0.4), at + Vector3(0, 1.5, 0))


func build_nature() -> void:
	var trees := group("Trees", root_node)
	var kinds := ["tree_green", "tree_gold", "tree_red", "tree_green", "tree_gold"]
	for spot in [
		Vector3(-11.6, 0, -4.4), Vector3(-12.8, 0, 0.4), Vector3(-14.2, 0, -2.4), Vector3(9.5, 0, -7.0), Vector3(16.4, 0, -4.4), Vector3(18.6, 0, -2.2), Vector3(18.9, 0, 1.6), Vector3(14.6, 0, -6.6),
		Vector3(-5.0, TERRACE_Y, -11.4), Vector3(4.8, TERRACE_Y, -11.0), Vector3(8.6, TERRACE_Y, -10.2), Vector3(-9.6, TERRACE_Y, -10.4),
	]:
		var kind: String = kinds[rng.randi() % kinds.size()]
		var living := abstract_group("LivingTree", trees, spot, "abstract_tree", "Árbol", Vector3(0, 1, 0), Vector3(0.6, 2, 0.4))
		living.set("kind", kind)
		var crown := group("Visual", living)
		var size := rng.randf_range(0.88, 1.08)
		billboard(crown, kind, Vector3.ZERO, rng.randf() < 0.5, size).name = "Front"
		billboard(crown, kind, Vector3(rng.randf_range(-0.25, 0.25), -0.02, -0.45), rng.randf() < 0.5, size * 1.04).name = "Back"
		collider(living, Vector3(0.6, 3, 0.4), Vector3(0, 1.5, 0))
		blocked.append(Rect2(spot.x - 0.5, spot.z - 0.4, 1.0, 0.8))
	for row in 5:
		var z := -15.8 - row * 2.3
		var x := -25.0 + row * 0.9
		while x < 28.0:
			if (x < STREAM_LEFT - 0.6 or x > STREAM_RIGHT + 0.6) and not (row == 0 and absf(x) < 2.6):
				tree(trees, kinds[rng.randi() % kinds.size()], Vector3(x, TERRACE_Y, z + rng.randf_range(-0.7, 0.7)), rng.randf_range(1.0, 1.3))
			x += rng.randf_range(2.3, 3.4)
	var bushes := group("Bushes", root_node)
	for spot in [
		Vector3(-10.0, 0, -7.2), Vector3(-2.7, 0, -7.2), Vector3(2.9, 0, -7.2), Vector3(-3.6, 0, 5.4), Vector3(-5.2, 0, 6.6), Vector3(3.2, 0, 5.6), Vector3(5.0, 0, 6.9), Vector3(8.0, 0, 6.2),
		Vector3(-3.3, TERRACE_Y, -13.4), Vector3(3.2, TERRACE_Y, -13.2), Vector3(-7.0, TERRACE_Y, -9.4), Vector3(6.6, TERRACE_Y, -9.0), Vector3(14.6, 0, -5.0), Vector3(17.0, 0, 0.0), Vector3(-9.0, 0, 6.4),
	]:
		billboard(bushes, "bush", spot, rng.randf() < 0.5, rng.randf_range(0.9, 1.2))
		collider(bushes, Vector3(1.1, 1.2, 0.4), spot + Vector3(0, 0.6, 0))
		blocked.append(Rect2(spot.x - 0.7, spot.z - 0.3, 1.4, 0.6))
	var grass := group("Grass", root_node)
	for kind in range(1, 6):
		var id := "tuft_%d" % kind
		var texture: Texture2D = load("res://art/props/%s.png" % id)
		var mesh := QuadMesh.new()
		mesh.size = Vector2(texture.get_width(), texture.get_height()) / TEXELS
		mesh.center_offset = Vector3(0, mesh.size.y * 0.5 - 0.02, 0)
		mesh.material = mats[id]
		var spots: Array[Vector3] = []
		var wanted := 330 if kind < 3 else 75
		while spots.size() < wanted:
			var x := rng.randf_range(-17.0, 22.0)
			var z := rng.randf_range(-15.5, 9.5)
			if free_spot(x, z, 0.12):
				spots.append(Vector3(x, TERRACE_Y if z < TERRACE_Z else 0.0, z))
		var multi := MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.mesh = mesh
		multi.instance_count = spots.size()
		for i in spots.size():
			var facing := Basis.IDENTITY.scaled(Vector3.ONE * rng.randf_range(0.8, 1.15))
			multi.set_instance_transform(i, Transform3D(facing, spots[i]))
		var n := MultiMeshInstance3D.new()
		n.name = id.to_pascal_case()
		n.multimesh = multi
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_to_group("tufts", true)
		grass.add_child(n)


func build_limits() -> void:
	var l := group("Limits", root_node)
	collider(l, Vector3(1, 8, 40), Vector3(-15.5, 3, -4))
	collider(l, Vector3(1, 8, 40), Vector3(19.6, 3, -4))
	collider(l, Vector3(40, 8, 1), Vector3(2, 3, 7.9))
	collider(l, Vector3(40, 8, 1), Vector3(2, 3, -15.2))
	for x in [STREAM_LEFT, STREAM_RIGHT]:
		collider(l, Vector3(0.2, 5, 7.5), Vector3(x, 1.6, -11.75))
	collider(l, Vector3(8.5, 1.6, 0.2), Vector3(6.1, TERRACE_Y + 0.8, TERRACE_Z - 0.1))
	collider(l, Vector3(14.0, 1.6, 0.2), Vector3(-8.7, TERRACE_Y + 0.8, TERRACE_Z - 0.1))


func build_main() -> void:
	var main := Node3D.new()
	main.name = "Main"
	var player: Node3D = (load("res://scenes/player.tscn") as PackedScene).instantiate()
	player.position = Vector3(0, 0.1, 1.4)
	main.add_child(player)
	var camera := Camera3D.new()
	camera.name = "Camera"
	camera.fov = 28.0
	camera.current = true
	camera.set_script(load("res://scripts/follow_camera.gd"))
	var lens := CameraAttributesPractical.new()
	lens.dof_blur_far_enabled = true
	lens.dof_blur_far_distance = 21.0
	lens.dof_blur_far_transition = 9.0
	lens.dof_blur_near_enabled = true
	lens.dof_blur_near_distance = 13.2
	lens.dof_blur_near_transition = 3.5
	lens.dof_blur_amount = 0.09
	camera.attributes = lens
	main.add_child(camera)
	camera.set("target", player)
	camera.add_to_group("game_camera", true)
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(-40, -52, 0)
	sun.light_color = Color("ffcf9e")
	sun.light_energy = 1.35
	sun.shadow_enabled = true
	sun.shadow_blur = 0.7
	sun.directional_shadow_max_distance = 48.0
	sun.light_volumetric_fog_energy = 1.4
	sun.add_to_group("sun", true)
	main.add_child(sun)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("4a4a72")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("8890d0")
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.0
	env.tonemap_white = 4.0
	env.ssao_enabled = true
	env.ssao_radius = 0.9
	env.ssao_intensity = 2.2
	env.ssr_enabled = true
	env.glow_enabled = true
	env.glow_intensity = 0.6
	env.glow_bloom = 0.03
	env.glow_hdr_threshold = 1.0
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.012
	env.volumetric_fog_albedo = Color("ffd9b0")
	env.volumetric_fog_anisotropy = 0.5
	env.volumetric_fog_length = 48.0
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.08
	env.adjustment_contrast = 1.05
	var world_env := WorldEnvironment.new()
	world_env.name = "Environment"
	world_env.environment = env
	world_env.add_to_group("world_environment", true)
	main.add_child(world_env)
	var flies := particles("Fireflies", main, Vector3(1.5, 1.3, -3), 70, 7.0, Color("ffe08a"), 0.05, true)
	var m := flies.process_material as ParticleProcessMaterial
	m.emission_box_extents = Vector3(13, 1.3, 9)
	m.direction = Vector3(1, 0.4, 0)
	m.spread = 180.0
	m.initial_velocity_min = 0.1
	m.initial_velocity_max = 0.35
	var ui := CanvasLayer.new()
	ui.name = "Interface"
	var vision := ColorRect.new()
	vision.name = "TimeVision"
	vision.set_anchors_preset(Control.PRESET_FULL_RECT)
	vision.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vision.visible = false
	var sight := ShaderMaterial.new()
	sight.shader = load("res://shaders/time_vision.gdshader")
	sight.set_shader_parameter("era_color", Color.WHITE)
	sight.set_shader_parameter("strength", 0.0)
	vision.material = sight
	vision.add_to_group("time_vision", true)
	ui.add_child(vision)
	var shade := ColorRect.new()
	shade.name = "Vignette"
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var vignette := ShaderMaterial.new()
	vignette.shader = load("res://shaders/vignette.gdshader")
	shade.material = vignette
	ui.add_child(shade)
	var hint := Label.new()
	hint.name = "Hint"
	hint.set_script(load("res://scripts/controls.gd"))
	hint.add_to_group("controls", true)
	hint.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	hint.offset_left = 28.0
	hint.offset_right = 1000.0
	hint.offset_top = -56.0
	hint.offset_bottom = -22.0
	hint.add_theme_font_size_override("font_size", 26)
	hint.add_theme_color_override("font_color", Color("f3e3c0"))
	hint.add_theme_color_override("font_outline_color", Color("2a1a22"))
	hint.add_theme_constant_override("outline_size", 6)
	ui.add_child(hint)
	var life := Control.new()
	life.name = "LifeCircle"
	life.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	life.offset_left = -156.0
	life.offset_right = -24.0
	life.offset_top = 24.0
	life.offset_bottom = 156.0
	life.mouse_filter = Control.MOUSE_FILTER_IGNORE
	life.set_script(load("res://scripts/combat/life_circle.gd"))
	life.add_to_group("life_circle", true)
	ui.add_child(life)
	var magnet := PanelContainer.new()
	magnet.name = "MagnetPanel"
	magnet.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	magnet.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	magnet.offset_left = -24.0
	magnet.offset_right = -24.0
	magnet.offset_top = 172.0
	magnet.set_script(load("res://scripts/magnet/magnet_panel.gd"))
	ui.add_child(magnet)
	var energy := PanelContainer.new()
	energy.name = "EnergyPanel"
	energy.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	energy.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	energy.offset_left = -24.0
	energy.offset_right = -24.0
	energy.offset_top = 172.0
	energy.set_script(load("res://scripts/energy/energy_panel.gd"))
	energy.set("above", magnet)
	ui.add_child(energy)
	var panel := Control.new()
	panel.name = "AbstractionPanel"
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.set_script(load("res://scripts/abstraction/abstraction_panel.gd"))
	panel.add_to_group("abstraction_panel", true)
	ui.add_child(panel)
	var timeline := Control.new()
	timeline.name = "TimelinePanel"
	timeline.set_anchors_preset(Control.PRESET_FULL_RECT)
	timeline.mouse_filter = Control.MOUSE_FILTER_IGNORE
	timeline.set_script(load("res://scripts/time_eye/timeline_panel.gd"))
	timeline.add_to_group("timeline_panel", true)
	ui.add_child(timeline)
	var inventory := Control.new()
	inventory.name = "Inventory"
	inventory.set_anchors_preset(Control.PRESET_FULL_RECT)
	inventory.set_script(load("res://scripts/inventory.gd"))
	ui.add_child(inventory)
	var pause := Control.new()
	pause.name = "PauseMenu"
	pause.set_anchors_preset(Control.PRESET_FULL_RECT)
	pause.set_script(load("res://scripts/pause_menu.gd"))
	ui.add_child(pause)
	var title := Control.new()
	title.name = "TitleMenu"
	title.set_anchors_preset(Control.PRESET_FULL_RECT)
	title.set_script(load("res://scripts/title_menu.gd"))
	ui.add_child(title)
	main.add_child(ui)
	var levels := Node3D.new()
	levels.name = "Levels"
	levels.set_script(load("res://scripts/levels/levels.gd"))
	main.add_child(levels)
	save_scene(main, "res://scenes/main.tscn")
