class_name CloseUp
extends Node3D
## Something small on a table that the camera comes down to see: a book to read, a cup to drink.

const REACH := 1.45
const COME := 1.0
const FONT := preload("res://art/fonts/Jersey15.ttf")
## Seconds without harm after looking away from it with enemies around, who had time to come close.
const GRACE := 2.0
const DANGER := 5.0
const STAY := ["TimeVision", "Vignette"]

var open := false
var busy := false
var spark: Label3D
var spark_height := 0.5
var lamp := OmniLight3D.new()
var dim := 0.0
## Light on the thing while the camera is on it; faces need none.
var near_light := 0.9
var hint: HBoxContainer
var saved_pitch := 0.0
var saved_zoom := 1.0

@onready var player: Player = get_tree().get_first_node_in_group("player")
@onready var camera: Camera3D = get_tree().get_first_node_in_group("game_camera")
@onready var prompt: Control = get_tree().get_first_node_in_group("abstraction_panel")


## What the hint says, or nothing while there is nothing to do with it.
func caption() -> String:
	return ""


func begin() -> void:
	pass


## Asked every frame while the camera is on it and nothing is moving.
func use() -> void:
	pass


func add_marks(light: float, height: float) -> void:
	add_to_group("close_ups")
	dim = light
	lamp.light_color = Color("ffe0a0")
	lamp.omni_range = 1.8
	lamp.light_energy = dim
	lamp.position = Vector3(0, 0.9, 0.35)
	add_child(lamp)
	spark_height = height
	spark = Label3D.new()
	spark.text = "!"
	spark.font = FONT
	spark.font_size = 90
	spark.outline_size = 24
	spark.pixel_size = 0.005
	spark.modulate = UiKit.GOLD
	spark.outline_modulate = UiKit.INK
	spark.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(spark)


func box(parent: Node3D, size: Vector3, at: Vector3, color: Color) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var paint := StandardMaterial3D.new()
	paint.albedo_color = color
	paint.roughness = 1.0
	mesh.material = paint
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = at
	parent.add_child(node)
	return node


func _physics_process(_delta: float) -> void:
	spark.position.y = spark_height + sin(Time.get_ticks_msec() * 0.004) * 0.05
	if busy:
		return
	if open:
		use()
		return
	if caption() == "" or player.still or player.touching or player.travelling or player.swinging or player.seeing or not is_nearest():
		return
	prompt.show_prompt(Controls.key("touch") + "   " + caption())
	if Input.is_action_just_pressed("touch"):
		begin()


func away() -> float:
	return Vector2(player.global_position.x - global_position.x, player.global_position.z - global_position.z).length()


func is_nearest() -> bool:
	if away() > REACH or absf(player.global_position.y - global_position.y) > 2.0:
		return false
	return get_tree().get_nodes_in_group("close_ups").all(func(other: CloseUp) -> bool: return other == self or other.caption() == "" or other.away() > away())


## Something to read, drink or cook goes before touching what is around it.
static func at_hand(tree: SceneTree) -> bool:
	return tree.get_nodes_in_group("close_ups").any(func(thing: CloseUp) -> bool: return thing.caption() != "" and thing.is_nearest())


func come(zoom: float, pitch: float, look_at_point: Vector3) -> void:
	busy = true
	open = true
	player.reading = true
	player.velocity = Vector3.ZERO
	player.start_touch(global_position - player.global_position)
	spark.visible = false
	saved_pitch = camera.pitch_degrees
	saved_zoom = camera.zoom
	Sfx.at("pickup", global_position, -4.0)
	hide_interface(true)
	var look := create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	look.tween_property(camera, "zoom", zoom, COME)
	look.tween_property(camera, "pitch_degrees", pitch, COME)
	look.tween_property(camera, "shift", global_position + look_at_point - (camera.wanted_focus() - camera.shift), COME * 0.8)
	look.tween_property(lamp, "light_energy", near_light, COME)
	# The camera passes over the shoulder of the player, who would cover the view.
	look.tween_callback(player.hide).set_delay(COME * 0.5)
	await look.finished


func leave() -> void:
	busy = true
	clear_hint()
	var look := create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	look.tween_property(camera, "zoom", saved_zoom, COME * 0.8)
	look.tween_property(camera, "pitch_degrees", saved_pitch, COME * 0.8)
	look.tween_property(camera, "shift", Vector3.ZERO, COME * 0.8)
	look.tween_property(lamp, "light_energy", dim, COME * 0.8)
	look.tween_callback(player.show).set_delay(COME * 0.4)
	hide_interface(false)
	await look.finished
	if get_tree().get_nodes_in_group("enemies").any(func(enemy: Enemy) -> bool: return enemy.alive and enemy.global_position.distance_to(player.global_position) < DANGER):
		player.get_node("Combat").safe_time = GRACE
	player.reading = false
	player.stop_touch()
	open = false
	busy = false


func interface() -> Node:
	return get_tree().get_first_node_in_group("timeline_panel").get_parent()


func stays(item: Node) -> bool:
	return item is Overlay or STAY.has(String(item.name))


func hide_interface(gone: bool) -> void:
	var tween := create_tween().set_parallel()
	for item in interface().get_children():
		if item is CanvasItem and not stays(item):
			tween.tween_property(item, "modulate:a", 0.0 if gone else 1.0, 0.4)


## Pairs of key and what it does.
func hint_keys(keys: Array[Array]) -> void:
	clear_hint()
	hint = UiKit.keys(keys)
	interface().add_child(hint)


func clear_hint() -> void:
	if is_instance_valid(hint):
		hint.queue_free()
	hint = null
