class_name Magnet
extends Node3D

signal changed

const REACH := 7.5
const HALF_ANGLE := 40.0
const PULL_SPEED := 9.5
const CRATE_PULL := 7.0
const CRATE_PUSH := 11.0
const RELIC_SPEED := 10.0
const RAM_SPEED := 5.5
const HOVER := 0.3
const ATTRACT := 1
const REPEL := -1
const COLORS := {ATTRACT: Color("ff5a50"), REPEL: Color("5aa0ff")}
const LOOKS := {ATTRACT: "north", REPEL: "south"}

var owned := false
var equipped := true
var pole := ATTRACT
var target: Node3D
var board: Relic
var trail := 0.0
var jammed := false
var hum: AudioStreamPlayer

@onready var player: Player = get_parent()
@onready var time_eye: Node3D = $"../TimeEye"
@onready var field: MeshInstance3D = $Field
@onready var light: OmniLight3D = $Light
@onready var skate: Sprite3D = $Skate
@onready var timeline: Control = get_tree().get_first_node_in_group("timeline_panel")


func _ready() -> void:
	hum = Sfx.hum("magnet_hum")
	add_child(hum)
	field.visible = false
	skate.visible = false
	light.light_energy = 0.0


func _physics_process(delta: float) -> void:
	player.pull = Vector3.ZERO
	if not owned or not equipped:
		return
	var free := not player.touching and not player.travelling and not player.swinging
	if free and Input.is_action_just_pressed("pole"):
		flip_pole()
	if free and Input.is_action_just_pressed("ride"):
		toggle_ride()
	if not Input.is_action_pressed("magnet"):
		jammed = false
	player.magnetic = free and not jammed and not player.charging and not player.riding and not player.guarding and Input.is_action_pressed("magnet")
	if player.magnetic:
		use_field()
	else:
		aim_at(null)
	var pitch := (1.0 if pole == ATTRACT else 1.35) + flat(player.velocity).length() * (0.05 if player.riding else 0.0)
	Sfx.sustain(hum, player.magnetic or player.riding, 0.16, pitch)
	field.visible = player.magnetic
	light.light_energy = lerpf(light.light_energy, 1.6 if player.magnetic or player.riding else 0.0, 1.0 - exp(-10.0 * delta))
	light.light_color = COLORS[pole]
	light.position = Vector3(0, 0.15, 0.1) if player.riding else Vector3(0, 0.6, 0.2) + player.look_direction() * 0.6
	if player.riding:
		glide(delta)


func collect() -> void:
	owned = true
	dress()
	Sfx.at("pickup_big", player.global_position)
	Effects.ring(player.get_parent(), player.global_position, COLORS[pole], 2.4, 1.0)
	Controls.rumble(0.4, 0.4, 0.25)
	changed.emit()


func equip(on: bool) -> void:
	equipped = on
	if not on:
		hum.stop()
		if player.riding:
			stop_ride()
		player.magnetic = false
		player.pull = Vector3.ZERO
		aim_at(null)
		field.visible = false
		light.light_energy = 0.0
	dress()
	changed.emit()


func dress() -> void:
	var look: String = "traveler_" + LOOKS[pole] if equipped else "traveler"
	var sheet: Texture2D = load("res://art/characters/%s.png" % look)
	player.sprite.texture = sheet
	player.sprite.material_override.set_shader_parameter("albedo_texture", sheet)
	player.sprite.material_override.set_shader_parameter("glow_texture", load("res://art/characters/%s_glow.png" % look))


## A heavy blow cuts the field until the button is pressed again.
func jam() -> void:
	jammed = true
	player.magnetic = false
	player.pull = Vector3.ZERO
	aim_at(null)


func flip_pole() -> void:
	pole = -pole
	player.floating_ride = pole == REPEL
	dress()
	Sfx.at("pole", player.global_position)
	Effects.ring(player.get_parent(), player.global_position, COLORS[pole], 1.4)
	Controls.rumble(0.5, 0.2, 0.12)
	changed.emit()


func use_field() -> void:
	var material: ShaderMaterial = field.material_override
	var look := player.look_direction()
	material.set_shader_parameter("color", COLORS[pole])
	material.set_shader_parameter("pole", float(pole))
	material.set_shader_parameter("heading", atan2(look.x, -look.z))
	material.set_shader_parameter("half_angle", deg_to_rad(HALF_ANGLE))
	material.set_shader_parameter("reach", REACH)
	material.set_shader_parameter("strength", 1.0)
	if not reaches(target, 1.0):
		aim_at(find_target())
	if target == null:
		return
	var way := flat(target.global_position - player.global_position)
	if target is AbstractCrate:
		target.magnetize(way.normalized() * (-CRATE_PULL if pole == ATTRACT else CRATE_PUSH))
	elif target is Relic:
		move_relic(target, way)
	elif target is Guardian and pole == REPEL:
		target.repel(get_physics_process_delta_time())
	elif pole == REPEL or way.length() > 1.0:
		player.pull = way.normalized() * PULL_SPEED * pole


func move_relic(relic: Relic, way: Vector3) -> void:
	if pole == ATTRACT and way.length() < 0.7:
		aim_at(null)
		time_eye.take(relic)
		return
	var step := way.normalized() * -pole * RELIC_SPEED * get_physics_process_delta_time()
	var from := relic.global_position + Vector3.UP * 0.4
	var space := get_world_3d().direct_space_state
	var wall := PhysicsRayQueryParameters3D.create(from, from + step + step.normalized() * 0.3, 1)
	wall.exclude = [player.get_rid()]
	var ground := PhysicsRayQueryParameters3D.create(from + step, from + step + Vector3.DOWN * 0.8, 1)
	ground.exclude = [player.get_rid()]
	if space.intersect_ray(wall).is_empty() and (pole == ATTRACT or not space.intersect_ray(ground).is_empty()):
		relic.global_position += step


func aim_at(node: Node3D) -> void:
	if target == node:
		return
	if is_instance_valid(target) and target is Abstractable:
		target.set_highlight(0.0)
	target = node
	if target is Abstractable:
		target.set_highlight(0.6)


func find_target() -> Node3D:
	var best: Node3D = null
	var best_score := INF
	for node: Node3D in metals():
		if not reaches(node, 0.0):
			continue
		var way := flat(node.global_position - player.global_position)
		var score := way.length() + way.angle_to(player.look_direction()) * 2.0
		if score < best_score:
			best = node
			best_score = score
	return best


func metals() -> Array[Node]:
	var list: Array[Node] = []
	for crate: AbstractCrate in get_tree().get_nodes_in_group("crates"):
		if crate.is_metal():
			list.append(crate)
	for relic: Relic in get_tree().get_nodes_in_group("relics"):
		if relic.era == Relic.Era.MEDIEVAL and not relic.held:
			list.append(relic)
	list.append_array(get_tree().get_nodes_in_group("anchors"))
	list.append_array(get_tree().get_nodes_in_group("shields").filter(func(guard: Guardian) -> bool: return guard.is_metal()))
	return list


func reaches(node: Node3D, extra: float) -> bool:
	if node == null or not metals().has(node):
		return false
	var away := node.global_position - player.global_position
	var way := flat(away)
	if way.length() > REACH + extra or absf(away.y) > 1.6:
		return false
	if way.length() > 0.5 and rad_to_deg(way.angle_to(player.look_direction())) > HALF_ANGLE + extra * 15.0:
		return false
	if node is AbstractCrate and node.global_position.y < -0.1:
		return true
	var from := player.global_position + Vector3.UP * 0.6
	var query := PhysicsRayQueryParameters3D.create(from, node.global_position + Vector3.UP * 0.4, 1)
	query.exclude = [player.get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	return hit.is_empty() or node.is_ancestor_of(hit.collider)


func flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0, v.z)


func toggle_ride() -> void:
	if player.riding:
		if not player.over_water():
			stop_ride()
		return
	if time_eye.shield == null:
		timeline.show_toast(icon(), "Falta una tabla", "Agarra una tabla y el imán la convierte en patineta.")
		return
	player.riding = true
	player.floating_ride = pole == REPEL
	Sfx.at("pole", player.global_position)
	Effects.ring(player.get_parent(), player.global_position, COLORS[pole], 1.6)
	Controls.rumble(0.4, 0.3, 0.2)
	changed.emit()


func stop_ride() -> void:
	player.riding = false
	skate.visible = false
	if is_instance_valid(board):
		board.visible = true
	board = null
	time_eye.position.y = 0.0
	player.sprite.position.y = 0.0
	player.sprite.rotation.z = 0.0
	changed.emit()


func glide(delta: float) -> void:
	if time_eye.shield == null or player.travelling:
		stop_ride()
		return
	if board != time_eye.shield:
		if is_instance_valid(board):
			board.visible = true
		board = time_eye.shield
	board.visible = false
	var height := (HOVER if pole == REPEL else 0.12) + sin(Time.get_ticks_msec() * 0.005) * (0.04 if pole == REPEL else 0.0)
	var lean := clampf(-player.velocity.x * 0.018, -0.16, 0.16)
	skate.visible = true
	skate.frame = board.era + (0 if player.facing == "side" else 4)
	skate.position = Vector3(0, height - 0.08, 0.02)
	skate.rotation.z = lean
	player.sprite.position.y = height + 0.06
	player.sprite.rotation.z = lean
	time_eye.position.y = height + 0.06
	var speed := flat(player.velocity).length()
	trail -= delta
	if speed > 3.0 and trail <= 0.0:
		trail = 0.09
		Effects.burst(player.get_parent(), player.global_position + Vector3(0, 0.1, 0) - flat(player.velocity).normalized() * 0.5, Color("8fdcf0") if player.over_water() else COLORS[pole], 4, 1.3, -2.0)
	if speed > RAM_SPEED:
		ram()


func ram() -> void:
	for enemy: Enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy.alive and enemy.stun <= 0.0 and enemy.distance_to_player() < 0.95:
			enemy.hit(1, player.global_position, 11.0, 0.7, "ride")


func icon() -> AtlasTexture:
	var atlas := AtlasTexture.new()
	atlas.atlas = preload("res://art/magnet/magnet.png")
	atlas.region = Rect2(64 if pole == ATTRACT else 96, 0, 32, 32)
	return atlas
