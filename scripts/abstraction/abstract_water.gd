extends Abstractable

@export var wave_reach := 36.0
## Half of the width and of the length: a stream by default, wider for a lake.
@export var half := Vector2(1.5, 20.0)

const FLOW := 0.58

var phase := 0.0
var speed := 1.0
var wave: Tween

@onready var surface: MeshInstance3D = $Surface
@onready var ice: MeshInstance3D = $Ice
@onready var steam: GPUParticles3D = $Steam


func define() -> void:
	add_property("state", "Estado", [
		{"label": "Líquido", "value": "liquid"},
		{"label": "Hielo", "value": "ice"},
		{"label": "Vapor", "value": "steam"},
	])
	add_property("color", "Color", [
		{"label": "Azul", "value": Color.WHITE, "swatch": Color("357f91"), "amount": 0.0},
		{"label": "Rojo", "value": Color("ff4040"), "swatch": Color("e03c3c"), "amount": 1.0},
		{"label": "Dorado", "value": Color("ffc02e"), "swatch": Color("ffc02e"), "amount": 1.0},
		{"label": "Verde", "value": Color("4dff6a"), "swatch": Color("3fd45a"), "amount": 1.0},
		{"label": "Violeta", "value": Color("a65cff"), "swatch": Color("9a55ec"), "amount": 1.0},
		{"label": "Rosa", "value": Color("ff7ac0"), "swatch": Color("ff7ac0"), "amount": 1.0},
	])
	add_property("flow", "Corriente", [
		{"label": "Normal", "value": 1.0},
		{"label": "Rápida", "value": 3.4},
		{"label": "Al revés", "value": -1.0},
		{"label": "Detenida", "value": 0.0},
	])
	if has_node("IceBody"):
		add_to_group("streams")
	for mesh: MeshInstance3D in [surface, ice]:
		mesh.material_override = mesh.get_active_material(0).duplicate()
	ice.material_override.set_shader_parameter("present_a", 0.0)
	ice.material_override.set_shader_parameter("present_b", 0.0)
	steam.material_override = steam.draw_pass_1.surface_get_material(0).duplicate()


func current_speed() -> float:
	return FLOW * speed if value("state") == "liquid" else 0.0


func holds(point: Vector3) -> bool:
	return value("state") != "ice" and absf(point.x - global_position.x) < half.x and point.y < 0.05 and absf(point.z - global_position.z) < half.y


func surface_height() -> float:
	return surface.global_position.y if value("state") == "liquid" else -INF


func is_active(id: String) -> bool:
	return id != "flow" or value("state") == "liquid"


func visuals() -> Array[Node]:
	return [surface, ice]


func _process(delta: float) -> void:
	speed = lerpf(speed, value("flow"), 1.0 - exp(-4.0 * delta))
	phase += delta * speed
	surface.material_override.set_shader_parameter("phase", phase)


## Asked right after a change, when "present_a" still tells whether there was ice before.
func sound(id: String) -> String:
	if id != "state":
		return "change"
	match value("state"):
		"ice": return "freeze"
		"steam": return "steam"
	return "ice_break" if ice.material_override.get_shader_parameter("present_a") > 0.5 else "splash"


func apply(id: String) -> void:
	if id == "flow":
		return
	var state: String = value("state")
	var tint := option("color")
	spread(surface.material_override, 1.0 if state == "liquid" else 0.0, tint)
	spread(ice.material_override, 1.0 if state == "ice" else 0.0, tint)
	if wave:
		wave.kill()
	wave = create_tween()
	wave.tween_method(set_wave, 0.0, wave_reach, wave_time()).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	wave.tween_callback(set_wave.bind(1000.0))
	steam.emitting = state == "steam"
	var mist := Color(0.92, 0.96, 1.0).lerp(tint.value, 0.6 * tint.amount)
	steam.material_override.albedo_color = Color(mist, 0.34)
	if id == "state" and has_node("IceBody"):
		freeze_ground(state == "ice")


func spread(material: ShaderMaterial, present: float, tint: Dictionary) -> void:
	for parameter in ["tint", "amount", "present"]:
		material.set_shader_parameter(parameter + "_a", material.get_shader_parameter(parameter + "_b"))
	if material.get_shader_parameter("tint_a") == null:
		material.set_shader_parameter("tint_a", Color.WHITE)
		material.set_shader_parameter("amount_a", 0.0)
	if material.get_shader_parameter("present_a") == null:
		material.set_shader_parameter("present_a", 1.0)
	material.set_shader_parameter("tint_b", tint.value)
	material.set_shader_parameter("amount_b", tint.amount)
	material.set_shader_parameter("present_b", present)
	material.set_shader_parameter("wave_center", touch_point)
	material.set_shader_parameter("wave_glow", 1.0)


func set_wave(radius: float) -> void:
	for mesh: MeshInstance3D in [surface, ice]:
		mesh.material_override.set_shader_parameter("wave_radius", radius)


func freeze_ground(solid: bool) -> void:
	$IceBody/Shape.set_deferred("disabled", not solid)
	for shape: CollisionShape3D in $Barriers.find_children("*", "CollisionShape3D", true, false):
		shape.set_deferred("disabled", solid)
	if not solid:
		var area := AABB(global_position - Vector3(half.x + 0.1, 1.5, half.y), Vector3(half.x * 2.0 + 0.2, 1.55, half.y * 2.0))
		get_tree().call_group("player", "leave_area", area)
	for node: Node3D in get_tree().get_nodes_in_group("crates") + get_tree().get_nodes_in_group("relics"):
		var away := node.global_position - global_position
		if absf(away.x) < half.x + 0.1 and absf(away.z) < half.y and node.global_position.y < 0.08:
			if solid and node is AbstractCrate:
				node.hold_still()
			release_later(node, solid)


func release_later(node: Node3D, solid: bool) -> void:
	var distance := Vector2(node.global_position.x - touch_point.x, node.global_position.z - touch_point.z).length()
	await get_tree().create_timer(wave_time() * sqrt(clampf(distance / wave_reach, 0.0, 1.0)), false).timeout
	if solid == (value("state") == "ice"):
		node.on_water_changed(solid)


func wave_time() -> float:
	return 0.35 + wave_reach * 0.045
