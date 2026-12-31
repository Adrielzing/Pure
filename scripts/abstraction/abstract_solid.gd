class_name AbstractSolid
extends Abstractable
## A door or a barrel: wood breaks after a few blows and ice at the first one; the rest do not give in.
## Level.enter() and HouseDoor put them over what is already drawn in the scene.

const BLOWS := {"wood": 3, "ice": 1}
const REBUILD_TIME := 12.0
const CHIPS := 7

var skin: MeshInstance3D
var body: StaticBody3D
var drawing: Texture2D
var place := Vector3.ZERO
var damage := 0
var broken := false
var jolt: Tween


static func furnish(area: Node3D) -> void:
	for barrel: MeshInstance3D in area.find_children("Barrel*", "MeshInstance3D", true, false):
		if barrel.get_parent() is AbstractSolid:
			continue
		var solid := cover(barrel, "Barril", Vector3(0, 0.55, 0), Vector3(0.8, 1.1, 0.4))
		for other in barrel.get_parent().get_children():
			if other is StaticBody3D and Vector2(other.position.x - barrel.position.x, other.position.z - barrel.position.z).length() < 0.05:
				solid.body = other


static func cover(mesh: MeshInstance3D, title_of: String, center: Vector3, size: Vector3) -> AbstractSolid:
	var solid := AbstractSolid.new()
	solid.name = "Solid" + mesh.name
	solid.title = title_of
	solid.skin = mesh
	solid.reach_center = center
	solid.reach_size = size
	solid.position = mesh.position
	mesh.get_parent().add_child(solid)
	return solid


func define() -> void:
	add_to_group("solids")
	add_property("matter", "Material", Matter.options("wood"))
	place = skin.position
	var look := skin.get_active_material(0).duplicate()
	drawing = look.get_shader_parameter("albedo_texture") if look is ShaderMaterial else look.albedo_texture
	skin.material_override = look


func visuals() -> Array[Node]:
	return [skin]


func sound(_id: String) -> String:
	return Matter.SOUNDS[value("matter")]


func apply(_id: String) -> void:
	var matter: String = value("matter")
	var look := skin.material_override
	var texture := Matter.repaint(drawing, matter)
	if look is ShaderMaterial:
		look.set_shader_parameter("albedo_texture", texture)
	else:
		look.albedo_texture = texture
		look.metallic = 0.3 if matter in ["iron", "gold"] else 0.0
	damage = 0
	magnetic(matter == "iron")
	Effects.burst(world(), middle(), Matter.DUST[matter], 14, 2.0)


func magnetic(on: bool) -> void:
	if on:
		add_to_group("anchors")
	elif is_in_group("anchors"):
		remove_from_group("anchors")


func world() -> Node:
	return Levels.room()


func middle() -> Vector3:
	return global_position + reach_center + Vector3(0, 0, 0.15)


func is_hard() -> bool:
	return not BLOWS.has(value("matter"))


func strike(look: Vector3) -> void:
	if broken:
		return
	Sfx.at(sound("matter"), middle())
	Effects.burst(world(), middle(), Matter.DUST[value("matter")], 10, 2.4)
	if jolt:
		jolt.kill()
	jolt = create_tween()
	for push: float in ([0.03, 0.0] if is_hard() else [0.09, -0.05, 0.0]):
		jolt.tween_property(skin, "position", place + (Vector3.RIGHT if absf(look.x) < 0.5 else look) * push, 0.05)
	if is_hard():
		return
	damage += 1
	if damage >= BLOWS[value("matter")]:
		shatter(look)


func shatter(look: Vector3) -> void:
	broken = true
	damage = 0
	remove_from_group("abstractable")
	skin.visible = false
	set_solid(false)
	Sfx.at("ice_break" if value("matter") == "ice" else "crate_wood", middle(), 3.0)
	Effects.burst(world(), middle(), Matter.DUST[value("matter")], 26, 3.6)
	for i in CHIPS:
		Matter.chip(world(), middle(), value("matter"), look)
	await get_tree().create_timer(REBUILD_TIME, false).timeout
	while Outgrowth.blocks(get_tree(), Outgrowth.space_of(skin)):
		await get_tree().create_timer(0.5, false).timeout
	broken = false
	add_to_group("abstractable")
	set_solid(true)
	if jolt:
		jolt.kill()
	skin.position = place
	skin.visible = true
	Effects.burst(world(), middle(), Matter.DUST[value("matter")], 14, 1.8)


func set_solid(on: bool) -> void:
	if is_instance_valid(body):
		for shape: CollisionShape3D in body.find_children("*", "CollisionShape3D", true, false):
			shape.set_deferred("disabled", not on)
