class_name AbstractCrate
extends Abstractable

const EDGE := 0.9
const PUSH_SPEED := 5.2
const FRICTION := 9.0
const ICE_FRICTION := 2.5
const FALL_LIMIT := 2.0
const REBUILD_TIME := 12.0
const HARD := ["stone_wall", "gold", "iron_plate"]
const CRASH_SPEED := 3.0
const DUST := {"crate": Color("b98a55"), "stone_wall": Color("b7aeb0"), "ice": Color("bfeaff"), "gold": Color("ffd35a"), "iron_plate": Color("b9c3d4")}
const FLOATS := {"crate": 0.55, "ice": 0.8}
const BED := -1.5
const SOAK_LIMIT := 25.0
const SPLASH := Color("8fdcf0")
const CUT := Color("4df0ff")
const SOUNDS := {"crate": "crate_wood", "stone_wall": "crate_stone", "ice": "crate_ice", "gold": "crate_metal", "iron_plate": "crate_metal"}
const LANDING_SPEED := 2.5

@export var matter_index := 0

var edge := EDGE
var lift := 0.0
var home := Vector3.ZERO
var velocity := Vector3.ZERO
var loose := false
var broken := false
var in_water := false
var soaked := 0.0
var blocked := false

@onready var mesh: MeshInstance3D = $Mesh
@onready var body: StaticBody3D = $Mesh/Body
@onready var shape: CollisionShape3D = $Mesh/Body/Shape


func define() -> void:
	add_property("matter", "Material", [
		{"label": "Madera", "value": "crate"},
		{"label": "Piedra", "value": "stone_wall"},
		{"label": "Hielo", "value": "ice"},
		{"label": "Oro", "value": "gold"},
		{"label": "Hierro", "value": "iron_plate"},
	], matter_index)
	add_property("size", "Tamaño", [{"label": "Pequeña", "value": 0.5}, {"label": "Normal", "value": 1.0}, {"label": "Grande", "value": 1.7}], 1)
	add_property("gravity", "Gravedad", [{"label": "Normal", "value": 0.0}, {"label": "Flota", "value": 1.0}])
	mesh.mesh = mesh.mesh.duplicate()
	shape.shape = shape.shape.duplicate()
	body.collision_mask = 3
	home = global_position
	mesh.material_override = surface()
	add_to_group("crates")


func _process(_delta: float) -> void:
	var hover := lift * (1.5 + 0.12 * sin(Time.get_ticks_msec() * 0.002))
	mesh.position.y = edge * 0.5 + hover
	mesh.rotation.y = lift * Time.get_ticks_msec() * 0.0005
	var sway := 0.07 if in_water and FLOATS.has(value("matter")) else 0.0
	mesh.rotation.x = lerpf(mesh.rotation.x, sin(Time.get_ticks_msec() * 0.0017) * sway, 0.1)
	mesh.rotation.z = lerpf(mesh.rotation.z, sin(Time.get_ticks_msec() * 0.0023 + 1.0) * sway, 0.1)


func _physics_process(delta: float) -> void:
	if not loose or broken:
		return
	var friction := ICE_FRICTION if value("matter") == "ice" else FRICTION
	var flat := Vector3(velocity.x, 0, velocity.z)
	var stream := stream_here()
	var drift := Vector3.ZERO
	if in_water and stream and FLOATS.has(value("matter")):
		drift.z = stream.current_speed()
		friction = 1.6
	var slide := flat.move_toward(drift, friction * delta)
	if not slide.is_zero_approx():
		var hit := KinematicCollision3D.new()
		var step := slide * delta
		if body.test_move(body.global_transform.translated(Vector3.UP * 0.05), step, hit):
			step = hit.get_travel()
			step.y = 0.0
			if not blocked and slide.length() > CRASH_SPEED * 0.5:
				Sfx.at(knock_sound(), global_position)
			blocked = true
			crash(hit, slide)
			slide = Vector3.ZERO
		else:
			blocked = false
		global_position += step
	velocity = Vector3(slide.x, velocity.y, slide.z)
	var landed := sink(stream, delta) if stream and lift <= 0.05 else fall(delta)
	if stream == null:
		in_water = false
	soaked = soaked + delta if in_water else 0.0
	if soaked > SOAK_LIMIT:
		go_home()
		return
	if global_position.y < home.y - FALL_LIMIT:
		go_home()
	elif landed and slide.is_zero_approx() and not in_water:
		loose = false


func stream_here() -> Node3D:
	for stream: Node3D in get_tree().get_nodes_in_group("streams"):
		if stream.holds(global_position):
			return stream
	return null


func sink(stream: Node3D, delta: float) -> bool:
	var level: float = stream.surface_height()
	var matter: String = value("matter")
	var wet := global_position.y < level
	if wet and not in_water:
		splash(level, stream.splash if "splash" in stream else SPLASH)
		Sfx.at("sizzle" if "splash" in stream else "splash", global_position)
	in_water = wet
	velocity.y -= 20.0 * delta
	if wet and FLOATS.has(matter):
		var rest: float = level - edge * FLOATS[matter]
		velocity.y += (20.0 + (rest - global_position.y) * 45.0 - velocity.y * 5.0) * delta
	elif wet:
		velocity.y = maxf(velocity.y, -1.4)
	var step := Vector3(0, velocity.y * delta, 0)
	var hit := KinematicCollision3D.new()
	if body.test_move(body.global_transform, step, hit):
		step = hit.get_travel()
		velocity.y = 0.0
	global_position.y += step.y
	if global_position.y <= BED:
		global_position.y = BED
		velocity.y = 0.0
		return true
	return false


func splash(level: float, color: Color) -> void:
	var at := Vector3(global_position.x, level + 0.1, global_position.z)
	Effects.burst(get_parent(), at, color, 34, 4.2)
	Effects.ring(get_parent(), at, color, 1.6)


func hold_still() -> void:
	loose = false
	velocity = Vector3.ZERO


func on_water_changed(solid: bool) -> void:
	if broken:
		return
	loose = not solid
	soaked = 0.0
	if solid and global_position.y > BED + 0.3:
		in_water = false
		loose = false
		velocity = Vector3.ZERO
		var rise := create_tween()
		rise.tween_property(self, "global_position:y", 0.02, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		rise.tween_callback(func() -> void: loose = true)


func fall(delta: float) -> bool:
	if lift > 0.05:
		velocity.y = 0.0
		return false
	velocity.y -= 20.0 * delta
	var hit := KinematicCollision3D.new()
	var step := Vector3(0, velocity.y * delta, 0)
	if body.test_move(body.global_transform.translated(Vector3.UP * 0.05), step + Vector3.DOWN * 0.05, hit):
		global_position.y += minf(hit.get_travel().y + 0.05, 0.0)
		if velocity.y < -LANDING_SPEED:
			Sfx.at(knock_sound(), global_position)
		velocity.y = 0.0
		return true
	global_position += step
	return false


func crash(hit: KinematicCollision3D, slide: Vector3) -> void:
	var enemy := hit.get_collider() as Enemy
	if enemy and slide.length() > CRASH_SPEED:
		enemy.hit(2, global_position, slide.length(), 0.6, "crate")


func is_metal() -> bool:
	return value("matter") == "iron_plate"


func magnetize(force: Vector3) -> void:
	soaked = 0.0
	if stream_here() and global_position.y < 0.0:
		velocity = Vector3(0, 3.0, 0)
		loose = true
		return
	velocity = Vector3(force.x, velocity.y, force.z) / sqrt(float(value("size")))
	loose = true


func is_hard() -> bool:
	return value("matter") in HARD


func center() -> Vector3:
	return mesh.global_position


func closest_face(point: Vector3) -> Vector3:
	var half := Vector3.ONE * edge * 0.5
	return center() + (point - center()).clamp(-half, half)


func dust() -> Color:
	return DUST[value("matter")]


func surface() -> Material:
	return CrateFaces.material(value("matter"), EDGE * float(value("size")))


func shove(direction: Vector3) -> void:
	velocity = direction * PUSH_SPEED / sqrt(float(value("size")))
	loose = true
	Sfx.at(knock_sound(), global_position)
	Effects.burst(get_parent(), global_position - direction * edge * 0.5 + Vector3.UP * 0.1, dust(), 12, 1.8)


func split(direction: Vector3) -> void:
	vanish()
	Effects.flash(get_parent(), global_position, CUT, 3.0)
	Sfx.at("laser_cut", global_position)
	Sfx.at("ice_break" if value("matter") == "ice" else knock_sound(), global_position)
	Effects.burst(get_parent(), center(), CUT, 20, 3.4)
	var side := direction.cross(Vector3.UP).normalized()
	for way: float in [-1.0, 1.0]:
		throw_half(side * way)
	come_back()


## Something growing beside it breaks it to pieces.
func smash(direction: Vector3) -> void:
	vanish()
	var ice: bool = value("matter") == "ice"
	Sfx.at("ice_break" if ice else knock_sound(), global_position, 3.0)
	Effects.burst(get_parent(), center(), dust(), 26, 3.6)
	for i in 8:
		Matter.chip(Levels.room(), center(), "ice" if ice else "wood", direction)
	come_back()


func vanish() -> void:
	broken = true
	loose = false
	velocity = Vector3.ZERO
	remove_from_group("abstractable")
	remove_from_group("crates")
	mesh.visible = false
	shape.set_deferred("disabled", true)


func come_back() -> void:
	await get_tree().create_timer(REBUILD_TIME, false).timeout
	var size := EDGE * float(value("size"))
	while Outgrowth.blocks(get_tree(), AABB(home - Vector3(size * 0.5, 0, size * 0.5), Vector3.ONE * size)):
		await get_tree().create_timer(0.5, false).timeout
	go_home()
	broken = false
	mesh.visible = true
	shape.disabled = false
	add_to_group("abstractable")
	add_to_group("crates")


func throw_half(side: Vector3) -> void:
	var half := RigidBody3D.new()
	half.collision_layer = 0
	half.collision_mask = 1
	half.mass = 4.0
	var size := Vector3.ONE * edge - side.abs() * edge * 0.5
	var box := BoxShape3D.new()
	box.size = size * 0.98
	var solid := CollisionShape3D.new()
	solid.shape = box
	half.add_child(solid)
	var look := MeshInstance3D.new()
	look.mesh = BoxMesh.new()
	look.mesh.size = size
	look.material_override = CrateFaces.half_material(value("matter"), edge, side)
	half.add_child(look)
	var hot := StandardMaterial3D.new()
	hot.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	hot.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	hot.albedo_color = CUT * 1.6
	var face := MeshInstance3D.new()
	face.mesh = BoxMesh.new()
	face.mesh.size = size - side.abs() * (edge * 0.5 - 0.02)
	face.position = -side * edge * 0.25
	face.material_override = hot
	half.add_child(face)
	get_parent().add_child(half)
	half.global_position = center() + side * (edge * 0.25 + 0.02)
	half.linear_velocity = side * 1.6 + Vector3.UP * 0.8
	half.angular_velocity = Vector3.UP.cross(side) * 2.6
	var cool := half.create_tween()
	cool.tween_property(hot, "albedo_color", Color(CUT, 0.0), 1.6)
	cool.tween_interval(REBUILD_TIME - 2.2)
	cool.tween_property(look, "scale", Vector3.ONE * 0.01, 0.4)
	cool.tween_callback(half.queue_free)


func go_home() -> void:
	loose = false
	in_water = false
	soaked = 0.0
	velocity = Vector3.ZERO
	global_position = home
	create_tween().tween_method(resize, 0.05, EDGE * float(value("size")), 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Effects.burst(get_parent(), home + Vector3.UP * 0.3, dust(), 14)


func knock_sound() -> String:
	return SOUNDS[value("matter")]


func sound(id: String) -> String:
	return knock_sound() if id == "matter" else "change"


func apply(id: String) -> void:
	match id:
		"matter":
			mesh.material_override = surface()
			set_highlight(0.35)
		"size":
			mesh.material_override = surface()
			var before := edge
			var after := EDGE * float(value("size"))
			create_tween().tween_method(resize, before, after, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			if after > before + 0.05:
				await get_tree().create_timer(0.12, false).timeout
				outgrow(after, after - before)
		"gravity":
			loose = true
			create_tween().tween_property(self, "lift", value("gravity"), 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func outgrow(size: float, gained: float) -> void:
	var middle := Vector3(global_position.x, global_position.y + size * 0.5 + mesh.position.y - edge * 0.5, global_position.z)
	Outgrowth.burst(self, middle, size * 0.5, gained * 0.5, lift < 0.3 and not in_water)
	var player: Player = get_tree().get_first_node_in_group("player")
	var away := player.global_position - global_position
	away.y = 0.0
	if maxf(absf(away.x), absf(away.z)) < size * 0.5 + 0.35 and not away.is_zero_approx():
		player.push(away.normalized() * 4.0)


func resize(length: float) -> void:
	edge = length
	mesh.mesh.size = Vector3.ONE * length
	shape.shape.size = Vector3.ONE * length
