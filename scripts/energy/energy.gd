class_name Energy
extends Node3D
## Holding the button pulls in the light of lamps, windows and crystals nearby. Releasing it throws the ball.

signal changed

const REACH := 9.0
const PACE := 0.13
const MOST := 10
const ICON := preload("res://art/energy/energy.png")

var owned := false
var equipped := true
var ball: EnergyBall
var wait := 0.0

@onready var player: Player = get_parent()
@onready var fishing: Fishing = $"../Fishing"
@onready var timeline: Control = get_tree().get_first_node_in_group("timeline_panel")


func _physics_process(delta: float) -> void:
	if not owned or not equipped:
		return
	var free := not player.touching and not player.travelling and not player.swinging and not player.seeing and not player.riding and not player.magnetic and not player.guarding
	if player.charging:
		if not free or not is_instance_valid(ball):
			cancel()
		elif Input.is_action_pressed("energy"):
			gather(delta)
		else:
			throw()
	elif free and Input.is_action_just_pressed("energy") and not (Controls.on_pad() and fishing.can_fish()):
		begin()


func collect() -> void:
	owned = true
	Sfx.at("pickup_big", player.global_position)
	Effects.ring(player.get_parent(), player.global_position, Color("ffd35a"), 2.4, 1.0)
	Controls.rumble(0.4, 0.4, 0.25)
	timeline.show_toast(ICON, "Esfera de energía", "Mantén %s para absorber la luz cercana y suelta para lanzarla." % Controls.key("energy"))
	changed.emit()


func equip(on: bool) -> void:
	equipped = on
	if not on:
		cancel()
	changed.emit()


func begin() -> void:
	if sources().is_empty():
		timeline.show_toast(ICON, "Sin luz cerca", "Acércate a un farol o a una casa encendida.")
		return
	player.charging = true
	wait = 0.0
	ball = EnergyBall.new()
	Levels.room().add_child(ball)
	ball.global_position = hand()


func gather(delta: float) -> void:
	ball.global_position = ball.global_position.lerp(hand(), 1.0 - exp(-30.0 * delta))
	wait -= delta
	if wait > 0.0 or ball.lights.size() >= MOST:
		return
	var near := sources()
	if near.is_empty():
		return
	wait = PACE
	ball.absorb(near[0])
	Controls.rumble(0.25, 0.1 + 0.05 * ball.lights.size(), 0.1)


func throw() -> void:
	player.charging = false
	ball.launch(player.look_direction(), player.global_position.y + 0.8)
	ball = null
	Controls.rumble(0.6, 0.6, 0.15)


func cancel() -> void:
	player.charging = false
	if is_instance_valid(ball):
		ball.fade()
	ball = null


func hand() -> Vector3:
	return player.global_position + Vector3(0, 1.75 + (ball.size() * 0.7 if is_instance_valid(ball) else 0.0), 0.05)


## Lit lights in reach, nearest first.
func sources() -> Array[FlickerLight]:
	var list: Array[FlickerLight] = []
	for light: FlickerLight in get_tree().get_nodes_in_group("flicker_lights"):
		if light.is_free() and distance(light) < REACH:
			list.append(light)
	list.sort_custom(func(a: FlickerLight, b: FlickerLight) -> bool: return distance(a) < distance(b))
	return list


func distance(light: Node3D) -> float:
	var away := light.global_position - player.global_position
	return Vector2(away.x, away.z).length()
