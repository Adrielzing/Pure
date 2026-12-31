class_name EnergyBall
extends Node3D

const SPEED := 11.0
const DROP := 7.0
const FLIGHT := 1.5
const DARK_TIME := 3.5
const TRIP := 0.45
const LOOK := preload("res://shaders/energy_ball.gdshader")

var lights: Array[FlickerLight] = []
var color := Color("ffcf7a")
var velocity := Vector3.ZERO
var flying := false
var spent := false
var life := FLIGHT
var height := 0.0
var shown := 0.0
var sprite: MeshInstance3D
var glow: OmniLight3D


func _ready() -> void:
	sprite = mote(color)
	add_child(sprite)
	glow = OmniLight3D.new()
	glow.light_energy = 0.0
	add_child(glow)
	resize(0.0)


func size() -> float:
	return 0.35 + 0.95 * sqrt(float(lights.size()) / Energy.MOST) if not lights.is_empty() else 0.2


func absorb(light: FlickerLight) -> void:
	lights.append(light)
	color = color.lerp(light.light_color, 1.0 / lights.size())
	light.put_out()
	Sfx.at("switch", global_position)
	travel(light.global_position, func() -> Vector3: return global_position, light.light_color)


func launch(direction: Vector3, at_height: float) -> void:
	flying = true
	Sfx.at("plasma", global_position)
	height = at_height
	velocity = direction.normalized() * SPEED
	Effects.ring(get_parent(), Vector3(global_position.x, height - 0.8, global_position.z), color, 1.2)


func _physics_process(delta: float) -> void:
	if spent:
		return
	resize(lerpf(shown, size(), 1.0 - exp(-9.0 * delta)))
	if not flying:
		return
	life -= delta
	var step := velocity * delta
	var query := PhysicsRayQueryParameters3D.create(global_position, global_position + step + velocity.normalized() * shown * 0.4, 1)
	query.exclude = [get_tree().get_first_node_in_group("player").get_rid()]
	if life <= 0.0 or not get_world_3d().direct_space_state.intersect_ray(query).is_empty() or touches_enemy():
		explode()
		return
	global_position += step
	global_position.y = move_toward(global_position.y, height, DROP * delta)


func touches_enemy() -> bool:
	for enemy: Enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy.alive and flat_distance(enemy) < 0.4 + shown * 0.5:
			return true
	return false


func explode() -> void:
	var power := lights.size()
	Sfx.at("boom", global_position, 3.0)
	var area := 1.2 + 0.24 * power
	var floor_spot := Vector3(global_position.x, height - 0.8, global_position.z)
	Effects.ring(get_parent(), floor_spot, color, area, 1.0)
	Effects.burst(get_parent(), global_position, color, 16 + power * 4, 3.0 + power * 0.3)
	Effects.flash(get_parent(), global_position, color, area * 2.2)
	Controls.rumble(0.6, minf(0.3 + power * 0.08, 1.0), 0.3)
	for enemy: Enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy.alive and flat_distance(enemy) < area:
			enemy.hit(1 + ceili(power * 0.5), global_position, 6.0 + power, 0.6, "energy")
	for crate: AbstractCrate in get_tree().get_nodes_in_group("crates"):
		if flat_distance(crate) < area:
			var way := crate.global_position - global_position
			crate.shove(Vector3(way.x, 0, way.z).normalized() if Vector2(way.x, way.z).length() > 0.1 else velocity.normalized())
	for solid: AbstractSolid in get_tree().get_nodes_in_group("solids"):
		if flat_distance(solid) < area:
			solid.strike(velocity.normalized())
	give_back(DARK_TIME)


func fade() -> void:
	give_back(0.0)


## The light flies home, one lamp after another.
func give_back(delay: float) -> void:
	spent = true
	sprite.visible = false
	create_tween().tween_property(glow, "light_energy", 0.0, 0.15)
	if delay > 0.0:
		await get_tree().create_timer(delay, false).timeout
	for light in lights:
		var home := light.global_position
		travel(global_position, func() -> Vector3: return home, light.light_color, light.come_back)
		await get_tree().create_timer(0.08, false).timeout
	await get_tree().create_timer(TRIP + 0.1, false).timeout
	queue_free()


func flat_distance(node: Node3D) -> float:
	var away := node.global_position - global_position
	return Vector2(away.x, away.z).length() if absf(away.y) < 1.8 else INF


func resize(value: float) -> void:
	shown = value
	sprite.scale = Vector3.ONE * maxf(value, 0.05) * 1.7
	sprite.material_override.set_shader_parameter("color", color)
	sprite.material_override.set_shader_parameter("pixels", maxf(value, 0.05) * 1.7 * 24.0)
	glow.light_color = color
	glow.light_energy = value * 3.2
	glow.omni_range = 2.0 + value * 3.5


func travel(from: Vector3, to: Callable, tint: Color, done := Callable()) -> void:
	var spark := mote(tint)
	get_parent().add_child(spark)
	spark.scale = Vector3.ONE * 0.5
	spark.global_position = from
	var tween := spark.create_tween()
	tween.tween_method(func(t: float) -> void:
		if is_instance_valid(self):
			spark.global_position = from.lerp(to.call(), t) + Vector3.UP * sin(t * PI) * 0.5, 0.0, 1.0, TRIP).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	if done.is_valid():
		tween.tween_callback(done)
	tween.tween_callback(spark.queue_free)


func mote(tint: Color) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = QuadMesh.new()
	var material := ShaderMaterial.new()
	material.shader = LOOK
	material.set_shader_parameter("color", tint)
	material.set_shader_parameter("pixels", 12.0)
	node.material_override = material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node
