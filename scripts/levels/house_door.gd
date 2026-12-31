class_name HouseDoor
extends Node3D
## Goes in front of every house, put there by Level.enter(). Walking up into the door leads to a room that is
## kept far to the side of the town, so nothing in the street changes while the player is indoors.

const FAR := 400.0
const GAP := 40.0
const ROOMS := {
	"aldea": [["hogar", "Casa del Viajero"], ["taberna", "Taberna del Arroyo"]],
	"cerezo": [["hogar", "Casa de los Cerezos"], ["biblioteca", "Biblioteca Rosa"], ["taller", "Taller del Carpintero"]],
	"nevado": [["hogar", "Cabaña Nevada"], ["taberna", "Posada del Hielo"], ["biblioteca", "Archivo Blanco"]],
	"desierto": [["taberna", "Cantina del Oasis"], ["hogar", "Casa de Arena"], ["taller", "Taller del Alfarero"]],
	"fragua": [["taller", "La Herrería"], ["hogar", "Casa del Herrero"]],
	"lago": [["pescador", "Cabaña del Pescador"]],
	"ruinas": [["ruina", "La última casa en pie"]],
	"valle": [["familia", "Nuestra casa"], ["biblioteca", "La casa de los libros"], ["taller", "El granero de Vera"]],
}
const STEP := Vector2(0.6, 0.8)
const EXIT := Vector2(0.95, 2.35)
const ENTRANCE := Vector3(0, 0.05, 1.9)
const NEAR := 2.6
const PUSH := 0.4
const LEAF := 28.0 / 24.0
const LIGHT := {"sun": Color("ffd9b0"), "sun_energy": 0.4, "ambient": Color("b896a0"), "ambient_energy": 0.62, "background": Color("0e0a16")}
const COLD := {"sun": Color("b8c4ff"), "sun_energy": 0.55, "ambient": Color("8088b8"), "ambient_energy": 0.6, "background": Color("12101c")}

var kind := "hogar"
var title := ""
var place := 0
var room: Node3D
var leaf: MeshInstance3D
var leaf_at := Vector3.ZERO
var name_label: Label3D

@onready var player: Player = get_tree().get_first_node_in_group("player")
@onready var camera: Camera3D = get_tree().get_first_node_in_group("game_camera")


static func furnish(level: Level, town: String) -> void:
	var rooms: Array = ROOMS.get(town, [])
	var count := 0
	for house: Node3D in level.find_children("House*", "Node3D", true, false):
		if not house.has_node("Door") or count >= rooms.size():
			continue
		var door := HouseDoor.new()
		door.name = "HouseDoor"
		door.kind = rooms[count][0]
		door.title = rooms[count][1]
		door.place = count
		door.leaf = house.get_node("Door")
		door.position = Vector3(door.leaf.position.x, 0, door.leaf.position.z)
		house.add_child(door)
		count += 1


func _ready() -> void:
	leaf_at = leaf.position
	AbstractSolid.cover(leaf, "Puerta", Vector3.ZERO, Vector3(1.1, 1.7, 0.1))
	var dark := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = (leaf.mesh as QuadMesh).size * 0.96
	var look := StandardMaterial3D.new()
	look.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	look.albedo_color = Color("3a1c1c")
	quad.material = look
	dark.mesh = quad
	dark.position = Vector3(0, leaf_at.y, -0.01)
	add_child(dark)
	name_label = Label3D.new()
	name_label.text = title
	name_label.font = preload("res://art/fonts/Jersey15.ttf")
	name_label.font_size = 64
	name_label.outline_size = 18
	name_label.pixel_size = 0.0058
	name_label.modulate = Color("ffd35a", 0.0)
	name_label.outline_modulate = Color("1c1430", 0.0)
	name_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	name_label.no_depth_test = true
	name_label.position = Vector3(0, 2.35, 0.5)
	add_child(name_label)


func _physics_process(delta: float) -> void:
	var away := player.global_position - global_position
	var near := away.length() < NEAR and Levels.main.inside == null
	name_label.modulate.a = move_toward(name_label.modulate.a, 1.0 if near else 0.0, delta * 5.0)
	name_label.outline_modulate.a = name_label.modulate.a
	if Levels.main.travelling or player.travelling or player.touching or player.swinging or player.riding:
		return
	var push := Input.get_axis("move_up", "move_down")
	if Levels.main.inside == self:
		var spot := player.global_position - room.global_position
		if push > PUSH and absf(spot.x) < EXIT.x and spot.z > EXIT.y:
			go_out()
	elif near and push < -PUSH and absf(away.x) < STEP.x and away.z > -0.1 and away.z < STEP.y:
		go_in()


func go_in() -> void:
	hold(true)
	Sfx.at("block_wood", global_position, -6.0)
	swing_leaf(0.12)
	await Levels.main.fade(1.0)
	if room == null:
		build_room()
	Levels.main.inside = self
	camera.minimum = Vector2(room.global_position.x, 0.2)
	camera.maximum = camera.minimum
	dress(light())
	await put(room.global_position + ENTRANCE, Vector2.UP)
	Levels.main.announce(title)


func go_out() -> void:
	hold(true)
	Sfx.at("block_wood", player.global_position, -6.0)
	await Levels.main.fade(1.0)
	Levels.main.leave_house()
	await put(global_position + Vector3(0, 0.1, 1.0), Vector2.DOWN)
	swing_leaf(1.0)


func hold(on: bool) -> void:
	Levels.main.travelling = on
	player.travelling = on
	player.velocity = Vector3.ZERO
	if on:
		player.get_node("Magnet").aim_at(null)
		if player.seeing:
			player.get_node("TimeEye").toggle()


func put(at: Vector3, look: Vector2) -> void:
	player.global_position = at
	player.last_safe = at
	player.turn(look)
	camera.shift = Vector3.ZERO
	camera.focus = camera.wanted_focus()
	camera.place()
	for i in Levels.WARM_FRAMES:
		await get_tree().process_frame
	hold(false)
	Saves.save()
	await Levels.main.fade(0.0)


func build_room() -> void:
	room = (load("res://scenes/interiors/%s.tscn" % kind) as PackedScene).instantiate()
	Levels.room().add_child(room)
	AbstractSolid.furnish(room)
	Campfire.furnish_room(room)
	Bed.furnish_room(room)
	Rest.furnish_room(room)
	Person.furnish(room, Levels.main.town, kind)
	Chest.furnish(room, Levels.main.town, kind)
	room.global_position = Vector3(FAR + place * GAP, 0, 0)
	if room.has_node("Heart"):
		HeartPickup.drop(room, room.get_node("Heart").global_position, true)


func light() -> Dictionary:
	return COLD if kind == "ruina" else LIGHT


func dress(with: Dictionary) -> void:
	var sun: DirectionalLight3D = get_tree().get_first_node_in_group("sun")
	sun.light_color = with.sun
	sun.light_energy = with.sun_energy
	var environment: Environment = get_tree().get_first_node_in_group("world_environment").environment
	environment.ambient_light_color = with.ambient
	environment.ambient_light_energy = with.ambient_energy
	environment.volumetric_fog_albedo = with.sun
	environment.background_color = with.background


## The leaf turns on its hinge, seen from the front as a door that gets narrower.
func swing_leaf(width: float) -> void:
	var tween := create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(leaf, "scale:x", width, 0.25)
	tween.tween_property(leaf, "position:x", leaf_at.x - LEAF * 0.5 * (1.0 - width), 0.25)
