class_name Projectile
extends Sprite3D

const SHEET := preload("res://art/combat/combat.png")
const FRAMES := {"seed": 8, "pebble": 9, "blade": 10, "plasma": 11}
const SOUNDS := {"seed": "spit", "pebble": "swing_light", "blade": "laser", "plasma": "plasma"}

var data := {}
var velocity := Vector3.ZERO
var hostile := false
var life := 2.0
var struck: Array[Node] = []


static func launch(world: Node, at: Vector3, direction: Vector3, settings: Dictionary, enemy := false) -> Projectile:
	var shot := Projectile.new()
	shot.data = settings
	shot.hostile = enemy
	shot.velocity = direction.normalized() * settings.speed
	shot.life = settings.life
	world.add_child(shot)
	shot.global_position = at
	Sfx.at(SOUNDS[settings.look], at)
	return shot


func _ready() -> void:
	texture = SHEET
	hframes = 4
	vframes = 4
	frame = FRAMES[data.look]
	pixel_size = 1.0 / 24.0
	texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	shaded = false
	modulate = Color(1.2, 1.2, 1.2)
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if data.look == "blade" or data.look == "plasma":
		var light := OmniLight3D.new()
		light.light_color = data.color
		light.omni_range = 2.6
		add_child(light)
	aim_sprite()


func aim_sprite() -> void:
	if data.look == "blade":
		rotation = Vector3(deg_to_rad(-65.0), 0, 0)
		rotation.z = atan2(-velocity.z, velocity.x)


func _physics_process(delta: float) -> void:
	life -= delta
	if data.get("homing", 0.0) > 0.0:
		seek(delta)
	var next := global_position + velocity * delta
	var query := PhysicsRayQueryParameters3D.create(global_position, next + velocity.normalized() * 0.15, 1)
	query.exclude = [get_tree().get_first_node_in_group("player").get_rid()]
	var wall := get_world_3d().direct_space_state.intersect_ray(query)
	if life <= 0.0 or not wall.is_empty():
		if not hostile and not wall.is_empty():
			strike_tree(wall.collider)
		finish()
		return
	global_position = next
	if data.look != "blade":
		rotation.z -= delta * 9.0
	if hostile:
		check_player()
	else:
		check_enemies()


func strike_tree(body: Node) -> void:
	if body.get_parent().is_in_group("trees"):
		body.get_parent().strike(global_position)


func seek(delta: float) -> void:
	var best: Node3D = null
	var best_distance := 6.0
	for enemy: Enemy in get_tree().get_nodes_in_group("enemies"):
		var distance := enemy.global_position.distance_to(global_position)
		if enemy.alive and distance < best_distance:
			best = enemy
			best_distance = distance
	if best:
		var wanted := (best.global_position + Vector3(0, 0.4, 0) - global_position).normalized() * velocity.length()
		velocity = velocity.lerp(wanted, 1.0 - exp(-data.homing * delta))


func check_player() -> void:
	var player: Player = get_tree().get_first_node_in_group("player")
	if global_position.distance_to(player.global_position + Vector3(0, 0.6, 0)) > 0.55:
		return
	match player.get_node("Combat").receive(data.damage, global_position, null, data.get("cause", "throw")):
		"reflected":
			hostile = false
			velocity = -velocity * 1.7
			life = 2.0
			modulate = Color(0.6, 1.6, 2.0)
			data = data.merged({"damage": 2, "color": Color("4df0ff"), "cause": "reflected"}, true)
		"ignored":
			return
		_:
			finish()


func check_enemies() -> void:
	for enemy: Enemy in get_tree().get_nodes_in_group("enemies"):
		if not enemy.alive or struck.has(enemy):
			continue
		var away := enemy.global_position + Vector3(0, 0.4, 0) - global_position
		if Vector2(away.x, away.z).length() > data.get("width", 0.55) or absf(away.y) > 0.9:
			continue
		struck.append(enemy)
		enemy.hit(data.damage, global_position - velocity, data.get("push", 3.0), data.get("stun", 0.0), data.get("cause", ""))
		if not data.get("pierce", false):
			finish()
			return


func finish() -> void:
	set_physics_process(false)
	if data.has("area"):
		Sfx.at("boom", global_position)
	elif life > 0.0:
		Sfx.at("ice_break" if data.get("icy", false) else "pop", global_position, -6.0 if data.get("icy", false) else 0.0)
	Effects.burst(get_parent(), global_position, data.color, 10)
	if data.has("area"):
		Effects.ring(get_parent(), Vector3(global_position.x, global_position.y - 0.5, global_position.z), data.color, data.area)
		for enemy: Enemy in get_tree().get_nodes_in_group("enemies"):
			if enemy.alive and not struck.has(enemy) and enemy.global_position.distance_to(global_position) < data.area:
				enemy.hit(data.damage, global_position, 5.0, 0.3, data.get("cause", ""))
	queue_free()
