class_name Remains
extends Node3D

const SHADER := preload("res://shaders/remains.gdshader")
const PIXEL := 1.0 / 24.0
const CELL := 40
const SHARD := 6
const CAUSES := {
	"slime": "squash", "golem_ember": "squash",
	"slime_cherry": "petals", "plant_cherry": "petals",
	"slime_ice": "freeze", "plant_ice": "freeze", "golem_ice": "freeze",
	"slime_lava": "burn", "plant_fire": "burn", "lantern": "burn",
	"slime_sand": "sand", "scorpion": "poison",
	"plant": "throw", "cactus": "throw",
}
const HITS := {"blade": "slice", "laser": "laser", "quake": "squash", "crate": "squash", "plasma": "vapor", "energy": "vapor", "reflected": "vapor"}
const TIMES := {"squash": 1.3, "petals": 1.6, "freeze": 1.7, "burn": 1.6, "sand": 1.6, "poison": 1.9, "throw": 1.5}
const BRITTLE: Array[String] = ["slime_ice", "plant_ice", "golem_ice", "golem_ember"]

const ICE := Color("a8e4f6")
const FIRE := Color("ff9a2c")
const SAND := Color("f0c46a")
const PETAL := Color("ffb3cb")
const POISON := Color("8fe05a")
const VENOM := Color("9a4fd0")
const LASER := Color("4df0ff")
const MOTE := Color("fff3c0")

static var sheets := {}

var picture: Image
var texture: ImageTexture
var center := Vector2.ZERO
var lift := 0.0
var inked := false
var push := Vector3.RIGHT
var color := Color.WHITE
var pivot: Node3D
var body: Sprite3D
var look: ShaderMaterial
var pieces: Array[Dictionary] = []


static func of_player(player: Player, way: String, direction: Vector3) -> void:
	var cloth: PlayerCloth = player.sprite.get_node("Cloth")
	cloth.face.mood = Face.Mood.PAIN
	cloth.paint()
	leave(player.get_parent(), cloth.canvas.duplicate(), player.global_position, cloth.offset.y, true, way, direction, Color("e8404a"))


static func of_enemy(enemy: Enemy, cause: String, direction: Vector3) -> void:
	var way: String = HITS.get(cause, "throw")
	var sprite := enemy.sprite
	if not sheets.has(sprite.texture):
		sheets[sprite.texture] = sprite.texture.get_image()
	var cell := Rect2i(Vector2i(sprite.frame % sprite.hframes, sprite.frame / sprite.hframes) * CELL, Vector2i.ONE * CELL)
	var image: Image = sheets[sprite.texture].get_region(cell)
	if BRITTLE.has(enemy.kind) and way in ["throw", "squash"]:
		way = "shatter"
	leave(enemy.get_parent(), image, enemy.global_position, sprite.offset.y, false, way, direction, enemy.traits.color)


static func leave(world: Node, image: Image, spot: Vector3, height: float, outline: bool, way: String, direction: Vector3, tone: Color) -> void:
	if image.is_empty() or image.get_used_rect().size == Vector2i.ZERO:
		return
	var remains := Remains.new()
	remains.picture = image
	remains.lift = height
	remains.inked = outline
	remains.color = tone
	direction.y = 0.0
	remains.push = direction.normalized() if direction.length() > 0.05 else Vector3.RIGHT
	world.add_child(remains)
	remains.global_position = spot
	remains.start(way)


func start(way: String) -> void:
	texture = ImageTexture.create_from_image(picture)
	var used := picture.get_used_rect()
	center = Vector2(used.get_center())
	pivot = Node3D.new()
	pivot.position = place(center)
	add_child(pivot)
	look = make_look()
	body = make_body(look)
	match way:
		"squash": squash()
		"petals": petals()
		"freeze": freeze()
		"shatter": shatter(color, false)
		"burn": burn()
		"sand": sand()
		"poison": poison()
		"slice": slice(Color("f4feff"), 0.6)
		"laser": slice(LASER, 1.0)
		"vapor": vapor()
		_: fly()


func place(pixel: Vector2) -> Vector3:
	var size := Vector2(picture.get_size())
	return Vector3((pixel.x - size.x * 0.5) * PIXEL, (lift + size.y * 0.5 - pixel.y) * PIXEL, 0.02)


func make_look() -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = SHADER
	material.set_shader_parameter("albedo_texture", texture)
	material.set_shader_parameter("inked", inked)
	var used := picture.get_used_rect()
	material.set_shader_parameter("span", Vector2(used.position.y, used.end.y) / picture.get_height())
	for id: String in ["melt", "flash", "cut_glow"]:
		material.set_shader_parameter(id, 0.0)
	material.set_shader_parameter("tint", Color(1, 1, 1, 0))
	return material


func make_body(material: ShaderMaterial) -> Sprite3D:
	var sprite := Sprite3D.new()
	sprite.texture = texture
	sprite.pixel_size = PIXEL
	sprite.material_override = material
	var size := Vector2(picture.get_size())
	sprite.offset = Vector2(size.x * 0.5 - center.x, center.y - size.y * 0.5)
	pivot.add_child(sprite)
	return sprite


func paint(tint: Color, edge: Color, way := 0.0, power := 1.5) -> void:
	look.set_shader_parameter("tint", tint)
	look.set_shader_parameter("edge", edge)
	look.set_shader_parameter("melt_way", way)
	look.set_shader_parameter("edge_power", power)


func soak(tint: Color, amount: float, seconds: float) -> Tween:
	var tween := create_tween()
	tween.tween_property(look, "shader_parameter/tint", Color(tint, amount), seconds).from(Color(tint, 0.0))
	return tween


func melt(seconds: float) -> void:
	var tween := create_tween()
	tween.tween_property(look, "shader_parameter/melt", 1.0, seconds)
	await tween.finished


func puffs(tone: Color, count: int, gap: float, amount: int, speed: float, gravity: float) -> void:
	for i in count:
		var at := global_position + pivot.position + Vector3(randf_range(-0.25, 0.25), randf_range(-0.4, 0.4), 0.15)
		Effects.burst(get_parent(), at, tone, amount, speed, gravity)
		await pause(gap)


func pause(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout


func side() -> float:
	return -1.0 if push.x < -0.05 else 1.0


func room_to_fly(wanted: float) -> float:
	var from := global_position + Vector3.UP * 0.5
	var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, from + push * (wanted + 0.4), 5))
	return wanted if hit.is_empty() else maxf(from.distance_to(hit.position) - 0.4, 0.0)


func fly() -> void:
	paint(Color(1, 1, 1, 0), MOTE, -0.6)
	var from := pivot.position
	var rest := Vector3(0, 0.3, 0) + push * room_to_fly(1.9)
	var spin := -side() * PI * 2.5
	var jump := create_tween()
	jump.tween_method(func(t: float) -> void:
		pivot.position = from.lerp(rest, t) + Vector3.UP * 4.0 * t * (1.0 - t) * 1.1
		pivot.rotation.z = spin * t, 0.0, 1.0, 0.5)
	await jump.finished
	land()
	var bounce := create_tween()
	bounce.tween_method(func(t: float) -> void: pivot.position = rest + push * 0.35 * t + Vector3.UP * 4.0 * t * (1.0 - t) * 0.22, 0.0, 1.0, 0.2)
	await bounce.finished
	land()
	await pause(0.3)
	puffs(MOTE, 3, 0.1, 6, 1.4, 1.5)
	await melt(0.45)
	queue_free()


func land() -> void:
	Effects.burst(get_parent(), global_position + Vector3(pivot.position.x, 0.08, pivot.position.z + 0.2), Color("d8c8a8"), 10, 1.8)
	Sfx.at("drop", global_position)


func squash() -> void:
	paint(Color(1, 1, 1, 0), color.lightened(0.3), -0.3)
	var press := create_tween()
	press.tween_property(self, "scale", Vector3(0.8, 1.2, 1), 0.07)
	press.tween_property(self, "scale", Vector3(1.6, 0.16, 1), 0.08)
	press.tween_callback(func() -> void:
		Effects.ring(get_parent(), global_position, color, 1.1)
		Effects.burst(get_parent(), global_position + Vector3(0, 0.15, 0.2), color, 24, 3.4))
	press.tween_property(self, "scale", Vector3(1.35, 0.3, 1), 0.1)
	press.tween_property(self, "scale", Vector3(1.5, 0.2, 1), 0.12)
	await press.finished
	await pause(0.45)
	await melt(0.4)
	queue_free()


func petals() -> void:
	paint(Color(PETAL, 0), PETAL, -0.45, 0.5)
	soak(PETAL, 0.65, 0.35)
	create_tween().tween_property(pivot, "position:y", pivot.position.y + 0.35, 1.5).set_trans(Tween.TRANS_SINE)
	await pause(0.35)
	puffs(PETAL, 9, 0.12, 9, 1.7, 0.9)
	puffs(Color("fff0f4"), 5, 0.2, 5, 1.2, 0.5)
	await melt(1.1)
	queue_free()


func freeze() -> void:
	paint(Color(ICE, 0), Color("f0fcff"))
	soak(ICE, 0.85, 0.22)
	Sfx.at("freeze", global_position)
	var used := picture.get_used_rect()
	var block := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(maxf(used.size.x * PIXEL, 0.8) + 0.12, used.size.y * PIXEL + 0.14, 0.5)
	var ice := StandardMaterial3D.new()
	ice.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ice.albedo_color = Color(ICE, 0.42)
	ice.emission_enabled = true
	ice.emission = Color("3f8fb8")
	ice.emission_energy_multiplier = 0.35
	ice.roughness = 0.1
	box.material = ice
	block.mesh = box
	block.position.y = box.size.y * 0.5
	add_child(block)
	block.scale = Vector3(1, 0.02, 1)
	var grow := create_tween()
	grow.tween_interval(0.1)
	grow.tween_property(block, "scale", Vector3.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Effects.burst(get_parent(), global_position + Vector3(0, 0.3, 0.3), ICE, 14, 2.2)
	await pause(0.7)
	var home := position
	var shake := create_tween()
	shake.tween_method(func(t: float) -> void: position.x = home.x + sin(t * 60.0) * 0.035, 0.0, 1.0, 0.25)
	await shake.finished
	block.queue_free()
	Sfx.at("ice_break", global_position)
	shatter(ICE, true)


func shatter(tone: Color, frozen: bool) -> void:
	if not frozen:
		paint(Color(1, 1, 1, 0), tone.lightened(0.4))
	body.hide()
	Effects.burst(get_parent(), global_position + pivot.position, tone, 26, 3.6)
	Effects.flash(get_parent(), global_position, tone, 2.6)
	var used := picture.get_used_rect().grow(1).intersection(Rect2i(Vector2i.ZERO, picture.get_size()))
	for y in range(used.position.y, used.end.y, SHARD):
		for x in range(used.position.x, used.end.x, SHARD):
			var cell := Rect2i(x, y, SHARD, SHARD).intersection(used)
			if picture.get_region(cell).get_used_rect().size == Vector2i.ZERO:
				continue
			var shard := Sprite3D.new()
			shard.texture = texture
			shard.region_enabled = true
			shard.region_rect = cell
			shard.pixel_size = PIXEL
			shard.material_override = look
			add_child(shard)
			var middle := Vector2(cell.get_center())
			shard.position = place(middle) + Vector3(0, 0, randf_range(-0.05, 0.1))
			var away := (middle - center) * PIXEL
			pieces.append({"node": shard, "spin": randf_range(-11.0, 11.0),
				"speed": Vector3(away.x * 3.2 + randf_range(-0.6, 0.6), randf_range(1.2, 3.4) - away.y, randf_range(-0.6, 1.4)) + push * 1.2})
	await pause(0.55)
	await melt(0.4)
	queue_free()


func _process(delta: float) -> void:
	for piece in pieces:
		var node: Sprite3D = piece.node
		piece.speed.y -= 11.0 * delta
		node.position += piece.speed * delta
		node.rotation.z += piece.spin * delta
		if node.position.y < 0.09 and piece.speed.y < 0.0:
			node.position.y = 0.09
			piece.speed = Vector3(piece.speed.x * 0.5, -piece.speed.y * 0.3, piece.speed.z * 0.5)
			piece.spin *= 0.4


func burn() -> void:
	paint(Color("1a1216", 0), FIRE, 0.7, 3.0)
	Sfx.at("sizzle", global_position)
	soak(Color("1a1216"), 0.94, 0.55)
	var glow := OmniLight3D.new()
	glow.light_color = FIRE
	glow.light_energy = 0.0
	glow.omni_range = 3.2
	glow.position = Vector3(0, 0.8, 0.5)
	add_child(glow)
	var heat := create_tween()
	heat.tween_property(glow, "light_energy", 3.0, 0.3)
	heat.tween_interval(0.7)
	heat.tween_property(glow, "light_energy", 0.0, 0.5)
	puffs(FIRE, 10, 0.1, 9, 1.9, 2.4)
	puffs(Color("ffe08a"), 6, 0.16, 5, 1.5, 2.8)
	await pause(0.5)
	puffs(Color("4a4048"), 6, 0.15, 8, 1.1, 0.6)
	await melt(0.95)
	queue_free()


func sand() -> void:
	paint(Color(SAND, 0), Color("fbe2a0"), 0.85, 0.3)
	soak(SAND, 0.95, 0.3)
	Sfx.at("dig", global_position)
	var pile := MeshInstance3D.new()
	var heap := SphereMesh.new()
	heap.radius = 0.5
	heap.height = 1.0
	heap.radial_segments = 10
	heap.rings = 4
	var grain := StandardMaterial3D.new()
	grain.albedo_color = SAND
	grain.roughness = 1.0
	heap.material = grain
	pile.mesh = heap
	pile.scale = Vector3(0.1, 0.01, 0.1)
	add_child(pile)
	await pause(0.3)
	create_tween().tween_property(pile, "scale", Vector3(1.0, 0.34, 0.7), 0.95).set_ease(Tween.EASE_OUT)
	puffs(SAND, 9, 0.1, 10, 1.0, -7.0)
	await melt(0.95)
	await pause(0.35)
	var sink := create_tween()
	sink.tween_property(pile, "scale", Vector3(1.4, 0.01, 1.0), 0.35)
	await sink.finished
	queue_free()


func poison() -> void:
	paint(Color(POISON, 0), POISON, 0.0, 0.8)
	var sick := create_tween()
	for i in 3:
		sick.tween_property(look, "shader_parameter/tint", Color(POISON if i % 2 == 0 else VENOM, 0.6), 0.14)
		sick.tween_property(look, "shader_parameter/tint", Color(POISON if i % 2 == 0 else VENOM, 0.2), 0.1)
	sick.tween_property(look, "shader_parameter/tint", Color(VENOM, 0.8), 0.25)
	var base := pivot.position
	var sway := create_tween()
	sway.tween_method(func(t: float) -> void:
		pivot.rotation.z = sin(t * 15.0) * 0.16
		pivot.position.x = base.x + sin(t * 15.0) * 0.06, 0.0, 1.0, 0.75)
	puffs(VENOM, 10, 0.15, 5, 1.0, 1.6)
	await sway.finished
	var drop := create_tween().set_parallel()
	drop.tween_property(pivot, "rotation:z", -side() * PI * 0.5, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	drop.tween_property(pivot, "position", Vector3(side() * 0.45, 0.28, 0.02), 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await drop.finished
	land()
	puffs(POISON, 4, 0.15, 6, 1.1, 1.4)
	await pause(0.25)
	await melt(0.6)
	queue_free()


func slice(edge: Color, glow: float) -> void:
	paint(Color(1, 1, 1, 0), edge, 0.0, 2.2)
	var normal := Vector2(-side() * 0.42, -0.9).normalized()
	look.set_shader_parameter("cut_normal", normal)
	look.set_shader_parameter("cut_center", center)
	var other: ShaderMaterial = look.duplicate()
	look.set_shader_parameter("cut_side", 1.0)
	other.set_shader_parameter("cut_side", -1.0)
	var legs := make_body(other)
	for half: ShaderMaterial in [look, other]:
		half.set_shader_parameter("cut_glow", 1.0)
		create_tween().tween_property(half, "shader_parameter/cut_glow", glow * 0.6, 0.35)
		var shine := create_tween()
		shine.tween_property(half, "shader_parameter/flash", 0.0, 0.12).from(1.2)
	Effects.flash(get_parent(), global_position, edge, 2.8)
	await pause(0.1)
	Effects.burst(get_parent(), global_position + pivot.position, color, 14, 2.8)
	var fall := create_tween().set_parallel()
	fall.tween_property(body, "position:x", side() * 0.5, 0.42)
	fall.tween_property(body, "position:y", -pivot.position.y + 0.22, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	fall.tween_property(body, "rotation:z", -side() * 1.3, 0.42)
	fall.tween_property(legs, "position:x", -side() * 0.12, 0.42)
	fall.tween_property(legs, "rotation:z", side() * 0.25, 0.42)
	await fall.finished
	Effects.burst(get_parent(), global_position + Vector3(side() * 0.5, 0.1, 0.2), Color("d8c8a8"), 8, 1.6)
	await pause(0.15)
	create_tween().tween_property(other, "shader_parameter/melt", 1.0, 0.35)
	await melt(0.35)
	queue_free()


func vapor() -> void:
	paint(Color(color.lightened(0.5), 0), color.lightened(0.35), 0.0, 3.0)
	soak(color.lightened(0.6), 0.8, 0.12)
	create_tween().tween_property(look, "shader_parameter/flash", 0.0, 0.3).from(1.6)
	create_tween().tween_property(pivot, "scale", Vector3.ONE * 1.25, 0.6).set_ease(Tween.EASE_OUT)
	create_tween().tween_property(pivot, "position:y", pivot.position.y + 0.25, 0.6)
	puffs(color.lightened(0.4), 5, 0.1, 9, 2.0, 1.8)
	await melt(0.6)
	queue_free()
