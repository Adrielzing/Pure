class_name Outgrowth
extends Node3D
## What happens around something small that suddenly gets big: the ground cracks, fragile things break, lamps lean
## and enemies are hurt. It mends itself after a while, once there is room again.

const MEND_TIME := 12.0
const CLEAR := 1.3
const DAMAGE := 2
const BIG := 1.1
const TRUNK := 1.1
const LEAN := 0.32
## Longer things, such as a whole fence rail, do not vanish at once.
const LONGEST := 2.6
const LEAF := Color("7fae4a")
## Scenery that breaks, by the start of its name, and what it is made of.
const FRAGILE := {"FencePost": "wood", "Crate": "wood", "FlowerBox": "wood", "Plank": "wood", "Window": "ice", "Rubble": "stone", "Bush": "leaf", "Tuft": "leaf"}

var zone: AABB
var broken: Array[MeshInstance3D] = []
var leaning: Array[Node3D] = []
var flattened: Array[Dictionary] = []
var cracks: Decal

static var drawing: ImageTexture


## "half" is what the thing measures now from its center to its side, and "gained" how much of that is new.
static func burst(source: Node3D, center: Vector3, half: float, gained: float, on_ground: bool) -> void:
	var growth := Outgrowth.new()
	var reach := half + gained * 1.8
	growth.zone = AABB(center - Vector3(reach, half + 0.1, reach), Vector3(reach * 2.0, half * 2.0 + 0.2, reach * 2.0))
	Levels.room().add_child(growth)
	growth.global_position = Vector3(center.x, center.y - half, center.z)
	growth.wreck(source, reach, on_ground)


## Whether something mended here would end up inside a thing that is still big, or on top of the player.
static func blocks(tree: SceneTree, space: AABB) -> bool:
	var player: Player = tree.get_first_node_in_group("player")
	if player.global_position.distance_to(space.get_center()) < CLEAR:
		return true
	for crate: AbstractCrate in tree.get_nodes_in_group("crates"):
		if AABB(crate.center() - Vector3.ONE * crate.edge * 0.5, Vector3.ONE * crate.edge).intersects(space):
			return true
	return tree.get_nodes_in_group("trees").any(func(living: Abstractable) -> bool:
		return living.value("age") > BIG and AABB(living.global_position - Vector3(TRUNK, 0, TRUNK), Vector3(TRUNK * 2.0, 2.0, TRUNK * 2.0)).intersects(space))


func wreck(source: Node3D, reach: float, on_ground: bool) -> void:
	break_solids()
	break_crates(source)
	break_scenery()
	hurt_enemies()
	for living: Abstractable in get_tree().get_nodes_in_group("trees"):
		if living != source and near(living.global_position):
			living.strike(global_position)
	lean_lamps()
	if on_ground:
		flatten_grass(reach)
		crack_ground(reach)
		Effects.ring(Levels.room(), global_position, Color("e8d5b0"), reach * 1.25)
		Effects.burst(Levels.room(), global_position + Vector3.UP * 0.1, Color("c9b18c"), 26, 3.6)
	Sfx.at("crate_stone", global_position, 3.0)
	Controls.rumble(0.7, 0.8, 0.25)
	shake_view()
	await get_tree().create_timer(MEND_TIME, false).timeout
	while not mend():
		await get_tree().create_timer(0.5, false).timeout
	queue_free()


func near(at: Vector3) -> bool:
	return zone.has_point(Vector3(at.x, clampf(at.y + 0.4, zone.position.y, zone.end.y) if absf(at.y + 0.4 - zone.get_center().y) < zone.size.y else at.y, at.z))


func away_from(at: Vector3) -> Vector3:
	return Vector3(at.x - global_position.x, 0, at.z - global_position.z).normalized()


static func space_of(mesh: MeshInstance3D) -> AABB:
	return mesh.global_transform * mesh.get_aabb()


func break_solids() -> void:
	for solid: AbstractSolid in get_tree().get_nodes_in_group("solids"):
		if solid.broken or not zone.intersects(space_of(solid.skin)):
			continue
		if solid.is_hard():
			solid.strike(away_from(solid.global_position))
		else:
			solid.shatter(away_from(solid.global_position))


func break_crates(source: Node3D) -> void:
	for crate: AbstractCrate in get_tree().get_nodes_in_group("crates"):
		if crate == source or not zone.intersects(space_of(crate.mesh)):
			continue
		if crate.is_hard():
			crate.shove(away_from(crate.global_position))
		else:
			crate.smash(away_from(crate.global_position))


func break_scenery() -> void:
	for mesh: MeshInstance3D in Levels.room().find_children("*", "MeshInstance3D", true, false):
		var matter := matter_of(mesh)
		if matter == "" or not mesh.is_visible_in_tree():
			continue
		var space := space_of(mesh)
		if space.get_longest_axis_size() > LONGEST or not zone.intersects(space):
			continue
		mesh.visible = false
		set_solid(mesh, false)
		broken.append(mesh)
		var at := space.get_center()
		Effects.burst(Levels.room(), at, LEAF if matter == "leaf" else Matter.DUST[matter], 12, 2.8)
		if matter == "leaf":
			Sfx.at("leaves", at)
			continue
		Sfx.at("ice_break" if matter == "ice" else Matter.SOUNDS[matter], at)
		for i in 4:
			Matter.chip(Levels.room(), at, matter, away_from(at))


func matter_of(mesh: MeshInstance3D) -> String:
	if mesh.get_parent() is AbstractSolid or mesh.get_parent() is AbstractCrate:
		return ""
	for start: String in FRAGILE:
		if String(mesh.name).begins_with(start):
			return FRAGILE[start]
	return ""


## The body of a piece of scenery hangs from it, or stands beside it at the same place.
func set_solid(mesh: MeshInstance3D, on: bool) -> void:
	var bodies: Array = mesh.get_children()
	for other in mesh.get_parent().get_children():
		if other is StaticBody3D and Vector2(other.position.x - mesh.position.x, other.position.z - mesh.position.z).length() < 0.05:
			bodies.append(other)
	for body: Node in bodies:
		if body is StaticBody3D:
			for shape: CollisionShape3D in body.find_children("*", "CollisionShape3D", true, false):
				shape.set_deferred("disabled", not on)


func hurt_enemies() -> void:
	for enemy: Enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy.alive and near(enemy.global_position):
			enemy.hit(DAMAGE, global_position, 8.0, 0.8, "crate")


func lean_lamps() -> void:
	for lamp: Node3D in Levels.room().find_children("Lamp*", "Node3D", true, false):
		if not lamp is Abstractable or lamp.has_meta("leaning") or not near(lamp.global_position):
			continue
		lamp.set_meta("leaning", true)
		leaning.append(lamp)
		Sfx.at("crate_metal", lamp.global_position)
		var way := 1.0 if lamp.global_position.x >= global_position.x else -1.0
		lamp.create_tween().tween_property(lamp, "rotation:z", -LEAN * way, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func flatten_grass(reach: float) -> void:
	for field: MultiMeshInstance3D in Levels.room().find_children("*", "MultiMeshInstance3D", true, false):
		# The scene keeps its own copy, so that a town visited again has its grass back.
		if not field.has_meta("flat"):
			field.multimesh = field.multimesh.duplicate()
			field.set_meta("flat", {})
		var flat: Dictionary = field.get_meta("flat")
		for i in field.multimesh.instance_count:
			var stands := field.multimesh.get_instance_transform(i)
			var at := field.global_transform * stands.origin
			if flat.has(i) or Vector2(at.x - global_position.x, at.z - global_position.z).length() > reach:
				continue
			flat[i] = true
			flattened.append({"field": field, "index": i, "stands": stands})
			field.multimesh.set_instance_transform(i, Transform3D(stands.basis.scaled(Vector3(1.0, 0.2, 1.0)), stands.origin))


func crack_ground(reach: float) -> void:
	cracks = Decal.new()
	cracks.texture_albedo = crack_drawing()
	cracks.size = Vector3(reach * 3.8, 0.3, reach * 3.8)
	cracks.rotation.y = randi_range(0, 3) * PI * 0.5
	add_child(cracks)
	cracks.modulate.a = 0.0
	create_tween().tween_property(cracks, "modulate:a", 1.0, 0.12)


static func crack_drawing() -> ImageTexture:
	if drawing:
		return drawing
	var image := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	var dice := RandomNumberGenerator.new()
	dice.seed = 7
	var dots: Array[Rect2i] = []
	for ray in 9:
		var at := Vector2(32, 32)
		var way := ray * TAU / 9.0 + dice.randf_range(-0.2, 0.2)
		var steps := dice.randi_range(22, 30)
		for i in steps:
			at += Vector2.from_angle(way)
			if i % 5 == 4:
				way += dice.randf_range(-0.7, 0.7)
			# Wide where it starts and a single line at its tip.
			dots.append(Rect2i(Vector2i(at), Vector2i.ONE * (3 - 2 * i / steps)).intersection(Rect2i(1, 1, 61, 61)))
	# The lower edge catches the light, so it reads as a gap and not as a stain.
	for dot in dots:
		image.fill_rect(Rect2i(dot.position + Vector2i.DOWN, dot.size), Color("8f7a5c"))
	for dot in dots:
		image.fill_rect(dot, Color("140d12"))
	drawing = ImageTexture.create_from_image(image)
	return drawing


func shake_view() -> void:
	var camera: Camera3D = get_tree().get_first_node_in_group("game_camera")
	var shake := camera.create_tween()
	for push: float in [0.14, -0.1, 0.06, -0.03, 0.0]:
		shake.tween_property(camera, "v_offset", push, 0.05)


## Puts back what has room again; true when nothing is left to mend.
func mend() -> bool:
	for mesh: MeshInstance3D in broken.duplicate():
		if blocks(get_tree(), space_of(mesh)):
			continue
		broken.erase(mesh)
		mesh.visible = true
		set_solid(mesh, true)
	for lamp: Node3D in leaning.duplicate():
		if blocks(get_tree(), AABB(lamp.global_position - Vector3(0.2, 0, 0.2), Vector3(0.4, 1.6, 0.4))):
			continue
		leaning.erase(lamp)
		lamp.remove_meta("leaning")
		lamp.create_tween().tween_property(lamp, "rotation:z", 0.0, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if cracks:
		var fade := cracks.create_tween()
		fade.tween_property(cracks, "modulate:a", 0.0, 0.8)
		fade.tween_callback(cracks.queue_free)
		cracks = null
		for blade in flattened:
			blade.field.multimesh.set_instance_transform(blade.index, blade.stands)
			blade.field.get_meta("flat").erase(blade.index)
		flattened.clear()
		return false
	return broken.is_empty() and leaning.is_empty()
