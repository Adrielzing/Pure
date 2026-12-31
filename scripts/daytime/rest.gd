class_name Rest
extends CloseUp
## A stool or a bench to sit on: while one rests time goes by faster, and strength comes back.

const BENCHES := {"aldea": [Vector3(-3.3, 0, 3.9)], "lago": [Vector3(2.3, 0, 5.4)], "valle": [Vector3(0.6, 0, -1.0), Vector3(20.4, 0, -1.7)]}
const RUSH := 20.0
const ZOOM := 0.52
const GLIDE := 0.7
const FRONT := 0.24
const DANGER_NEAR := 6.0
const PLANK := Color("a8703c")
const LEG := Color("6b4128")

var back_at := Vector3.ZERO
var next_heart := 0.0


static func furnish(level: Level, town: String) -> void:
	for at: Vector3 in BENCHES.get(town, []):
		var bench := Rest.new()
		bench.name = "Bench"
		bench.position = at
		level.add_child(bench)
		bench.build()
		Campfire.clear_grass(level, bench.global_position, 0.8)


static func furnish_room(room: Node3D) -> void:
	for stool: Node3D in room.find_children("Stool*", "Node3D", true, false):
		if stool.has_node("Seat"):
			stool.add_child(Rest.new())


func _ready() -> void:
	add_marks(0.0, 1.0)
	spark.visible = false
	lamp.visible = false


func build() -> void:
	for side: float in [-1.0, 1.0]:
		box(self, Vector3(0.12, 0.42, 0.36), Vector3(side * 0.56, 0.21, 0), LEG)
		box(self, Vector3(0.1, 0.46, 0.08), Vector3(side * 0.56, 0.66, -0.2), LEG)
	for i in 2:
		box(self, Vector3(1.45, 0.07, 0.19), Vector3(0, 0.45, -0.09 + i * 0.21), PLANK.darkened(0.08 * i))
	box(self, Vector3(1.45, 0.2, 0.06), Vector3(0, 0.8, -0.19), PLANK)
	var solid := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(1.45, 1.2, 0.5)
	shape.position.y = 0.6
	solid.add_child(shape)
	add_child(solid)


## Whatever else is at hand goes first: a stool is always next to something.
func caption() -> String:
	if open:
		return ""
	for other: CloseUp in get_tree().get_nodes_in_group("close_ups"):
		if not other is Rest and other.away() < REACH * 0.8 and other.caption() != "":
			return ""
	for enemy: Node3D in get_tree().get_nodes_in_group("enemies"):
		if enemy is Enemy and enemy.alive and enemy.global_position.distance_to(player.global_position) < DANGER_NEAR:
			return ""
	return "Descansar"


func begin() -> void:
	open = true
	busy = true
	player.reading = true
	player.touching = true
	player.velocity = Vector3.ZERO
	back_at = player.global_position
	saved_zoom = camera.zoom
	player.travelling = true
	Sfx.at("block_wood", global_position, -10.0)
	var move := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	move.tween_property(player, "global_position", global_position + Vector3(0, 0.02, FRONT), 0.25)
	move.tween_property(camera, "zoom", ZOOM, GLIDE)
	await get_tree().create_timer(0.2).timeout
	player.turn(Vector2.DOWN)
	player.sprite.frame = 0
	player.seated = true
	await move.finished
	show_help(false)
	hint_keys([[Controls.key("touch"), "Levantarse"]])
	Daytime.rush = RUSH
	next_heart = 60.0
	busy = false


## The usual keys are written right where this one goes.
func show_help(on: bool) -> void:
	create_tween().tween_property(interface().get_node("Hint"), "modulate:a", 1.0 if on else 0.0, 0.2)


func use() -> void:
	next_heart -= get_physics_process_delta_time() * Daytime.PACE * RUSH
	if next_heart <= 0.0:
		next_heart = 60.0
		var combat := player.get_node("Combat")
		if not player.small and combat.health < combat.TOTAL:
			combat.heal(1)
	if ["touch", "cancel", "move_up", "move_down", "move_left", "move_right"].any(func(action: String) -> bool: return Input.is_action_just_pressed(action)):
		stand()


func stand() -> void:
	busy = true
	clear_hint()
	show_help(true)
	Daytime.rush = 1.0
	player.seated = false
	var move := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	move.tween_property(player, "global_position", back_at, 0.25)
	move.tween_property(camera, "zoom", saved_zoom, GLIDE)
	await move.finished
	player.travelling = false
	player.reading = false
	player.stop_touch()
	Saves.save()
	open = false
	busy = false
