class_name Levels
extends Node3D
## Keeps a single town in memory. The next one loads on a thread while the player walks to its portal.

const TOWNS := {
	"aldea": "res://scenes/levels/aldea.tscn",
	"cerezo": "res://scenes/levels/cerezo.tscn",
	"nevado": "res://scenes/levels/nevado.tscn",
	"desierto": "res://scenes/levels/desierto.tscn",
	"fragua": "res://scenes/levels/fragua.tscn",
	"templo": "res://scenes/levels/templo.tscn",
	"ruinas": "res://scenes/levels/ruinas.tscn",
	"lago": "res://scenes/levels/lago.tscn",
	"patio": "res://scenes/levels/patio.tscn",
	"orilla": "res://scenes/levels/orilla.tscn",
	"coto": "res://scenes/levels/coto.tscn",
	"manzano": "res://scenes/levels/manzano.tscn",
	"valle": "res://scenes/levels/valle.tscn",
}
const FADE := 0.22
const WARM_FRAMES := 3
## Seconds between the games saved on their own.
const SAVE_EVERY := 45.0

static var main: Levels

@export var first := "aldea"

var level: Level
var town := ""
var pending := ""
var travelling := false
var unsaved := 0.0
## The door the player went through, or null in the street.
var inside: HouseDoor
var curtain: ColorRect
var sign_label: Label

@onready var player: Player = get_tree().get_first_node_in_group("player")
@onready var camera: Camera3D = get_tree().get_first_node_in_group("game_camera")


func _enter_tree() -> void:
	main = self


func _ready() -> void:
	build_curtain()
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--town=") and TOWNS.has(argument.trim_prefix("--town=")):
			first = argument.trim_prefix("--town=")
	if Saves.slot != "":
		first = Saves.data.town
		Saves.give(player)
		curtain.color.a = 1.0
	add_child(Daytime.new())
	show_town(first, load(TOWNS[first]))
	if Saves.slot != "" and not Saves.is_story():
		Saves.place(player)
		camera.focus = camera.wanted_focus()
		camera.place()
	player.get_node("Combat").enter_level(player.global_position)
	announce()
	if Saves.slot != "":
		for i in WARM_FRAMES:
			await get_tree().process_frame
		fade(0.0)


func _process(delta: float) -> void:
	if Saves.slot == "":
		return
	Saves.data.seconds = Saves.data.get("seconds", 0.0) + delta
	unsaved += delta
	if unsaved > SAVE_EVERY and not travelling and not player.travelling:
		unsaved = 0.0
		Saves.save()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		Saves.save()


## Where things dropped in the world belong, so they leave memory with their town.
static func room() -> Node3D:
	return main.level


func prepare(id: String) -> void:
	if pending == id or travelling:
		return
	if pending != "":
		ResourceLoader.load_threaded_get(TOWNS[pending])
	pending = id
	ResourceLoader.load_threaded_request(TOWNS[id])


func travel(id: String, door: String) -> void:
	if travelling or player.travelling or player.touching:
		return
	prepare(id)
	travelling = true
	player.travelling = true
	player.velocity = Vector3.ZERO
	Sfx.ui("portal")
	if player.seeing:
		player.get_node("TimeEye").toggle()
	await fade(1.0)
	while ResourceLoader.load_threaded_get_status(TOWNS[id]) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		await get_tree().process_frame
	var scene: PackedScene = ResourceLoader.load_threaded_get(TOWNS[id])
	pending = ""
	player.get_node("Magnet").aim_at(null)
	level.queue_free()
	await level.tree_exited
	show_town(id, scene)
	arrive(level.door(door).exit_point())
	# Let the new town draw behind the curtain so nothing stutters on screen.
	for i in WARM_FRAMES:
		await get_tree().process_frame
	player.travelling = false
	travelling = false
	Saves.save()
	announce()
	await fade(0.0)


func show_town(id: String, scene: PackedScene) -> void:
	town = id
	level = scene.instantiate()
	add_child(level)
	level.enter()
	frame_town()


func frame_town() -> void:
	camera.minimum = level.camera_minimum
	camera.maximum = level.camera_maximum


## Back to the light and the limits of the street. Also used when the player faints indoors.
func leave_house() -> void:
	if inside == null:
		return
	inside = null
	level.light_up()
	frame_town()


func arrive(at: Vector3) -> void:
	player.global_position = at
	player.last_safe = at
	player.turn(Vector2.DOWN)
	camera.focus = camera.wanted_focus()
	camera.place()
	var eye: Node3D = player.get_node("TimeEye")
	for relic: Relic in [eye.held, eye.shield]:
		if relic:
			relic.home = at
	player.get_node("Combat").enter_level(at)


func fade(amount: float) -> void:
	var tween := create_tween()
	tween.tween_property(curtain, "color:a", amount, FADE)
	await tween.finished


func announce(text := "") -> void:
	sign_label.text = text if text != "" else level.title
	var tween := create_tween()
	tween.tween_property(sign_label, "modulate:a", 1.0, 0.3)
	tween.tween_interval(1.6)
	tween.tween_property(sign_label, "modulate:a", 0.0, 0.5)


func build_curtain() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	curtain = ColorRect.new()
	curtain.color = Color(Color("1c1430"), 0.0)
	curtain.set_anchors_preset(Control.PRESET_FULL_RECT)
	curtain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(curtain)
	sign_label = Label.new()
	sign_label.set_anchors_preset(Control.PRESET_TOP_WIDE)
	sign_label.offset_top = 130
	sign_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sign_label.add_theme_font_size_override("font_size", 52)
	sign_label.add_theme_color_override("font_color", Color("ffd35a"))
	sign_label.add_theme_color_override("font_outline_color", Color("1c1430"))
	sign_label.add_theme_constant_override("outline_size", 12)
	sign_label.modulate.a = 0.0
	layer.add_child(sign_label)
