class_name Daytime
extends Node
## The hour of the world. Every town keeps its own light, and the hour leans it towards morning, dusk or night.

const DAY := 1440.0
## Minutes of the world that go by in a second: a whole day lasts 24 minutes.
const PACE := 1.0
const MORNING := 9.0 * 60.0
const PHASES := [[0.0, "Madrugada"], [6.0, "Día"], [13.0, "Tarde"], [20.0, "Noche"]]
## Places with a light of their own, that the story or the boss needs as it is.
const FIXED := ["templo", "patio", "orilla", "coto", "manzano"]
const NIGHT := Color("0a0e24")
const MOONLIT := Color("7a94ff")
const PANE := Color("ffd08a")
## Shadows move in small steps, because turning them without rest makes their edges boil.
const SHADOW_STEP := 0.4
## Hour, sun, its strength, what fills the shadows, its strength, how dark it is, and how much of all that the town takes.
const HOURS := [
	[0.0, Color("6f8cf0"), 0.5, Color("5468c8"), 0.62, 1.0, 0.9],
	[4.5, Color("7a86e8"), 0.5, Color("6470cc"), 0.62, 0.95, 0.9],
	[6.0, Color("ff9e8c"), 0.8, Color("9a88cc"), 0.65, 0.5, 0.8],
	[7.5, Color("ffe0b8"), 1.35, Color("b0b4e8"), 0.66, 0.05, 0.6],
	[12.0, Color("fff6e4"), 1.7, Color("b4c6f4"), 0.72, 0.0, 0.6],
	[16.0, Color("ffe6bc"), 1.6, Color("b0b0e4"), 0.66, 0.0, 0.55],
	[18.5, Color("ff9c5c"), 1.4, Color("a084c4"), 0.6, 0.25, 0.75],
	[20.0, Color("c070a0"), 0.7, Color("7870c0"), 0.6, 0.7, 0.85],
	[21.5, Color("6f8cf0"), 0.5, Color("5468c8"), 0.62, 1.0, 0.9],
	[24.0, Color("6f8cf0"), 0.5, Color("5468c8"), 0.62, 1.0, 0.9],
]
## Hour, and the pitch and turn of whatever shines: the sun until dusk, and then the moon.
const PATH := [[0.0, -50.0, -20.0], [5.0, -38.0, 40.0], [6.5, -28.0, 58.0], [12.0, -58.0, -5.0], [18.0, -36.0, -56.0], [20.0, -30.0, -64.0], [22.0, -45.0, -42.0], [24.0, -50.0, -20.0]]

static var minutes := MORNING
## How many times faster it goes while someone rests.
static var rush := 1.0
## Stopped while the story talks.
static var held := false

var window: StandardMaterial3D = preload("res://materials/window.tres")
var panes: Array[OmniLight3D] = []
var seen_room: Node3D
var clock := ClockFace.new()

@onready var sun: DirectionalLight3D = get_tree().get_first_node_in_group("sun")
@onready var environment: Environment = get_tree().get_first_node_in_group("world_environment").environment
@onready var fireflies: GPUParticles3D = sun.get_parent().get_node_or_null("Fireflies")


static func hour() -> float:
	return minutes / 60.0


static func phase() -> String:
	var found := ""
	for one: Array in PHASES:
		if hour() >= one[0]:
			found = one[1]
	return found


## Nobody is out in the street.
static func is_night() -> bool:
	return hour() >= 21.0 or hour() < 6.0


static func runs() -> bool:
	return is_instance_valid(Levels.main) and not FIXED.has(Levels.main.town)


## Minutes left until an hour comes again.
static func until(when: float) -> float:
	var left := fposmod(when * 60.0 - minutes, DAY)
	return left if left > 1.0 else left + DAY


static func pass_by(amount: float) -> void:
	minutes = fposmod(minutes + amount, DAY)


## The hour goes ahead to another one, seen as it happens.
static func hurry_to(when: float, seconds: float, by: Node) -> Tween:
	var from := minutes
	var tween := by.create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_method(func(gone: float) -> void: minutes = fposmod(from + gone, DAY), 0.0, until(when), seconds)
	return tween


func _ready() -> void:
	name = "Daytime"
	rush = 1.0
	held = false
	minutes = Saves.data.get("clock", MORNING)
	get_tree().get_first_node_in_group("timeline_panel").get_parent().add_child.call_deferred(clock)


func _process(delta: float) -> void:
	clock.visible = runs()
	if not runs():
		return
	if not held:
		pass_by(delta * PACE * rush)
	if Saves.slot != "":
		Saves.data.clock = minutes
	shine()


func shine() -> void:
	var now := mix(HOURS)
	var house := Levels.main.inside
	var dark: float = now[5]
	if house:
		shine_indoors(house, dark)
		return
	var town := Levels.main.level
	var share: float = now[6]
	sun.light_color = town.sun_color.lerp(now[1], share)
	sun.light_energy = lerpf(town.sun_energy, now[2], share)
	environment.ambient_light_color = town.ambient_color.lerp(now[3], share)
	environment.ambient_light_energy = lerpf(town.ambient_energy, now[4], share)
	environment.volumetric_fog_albedo = town.fog_color.lerp(now[1], share)
	environment.background_color = town.background.lerp(NIGHT, dark)
	var way := mix(PATH)
	sun.rotation_degrees = Vector3(snappedf(way[1], SHADOW_STEP), snappedf(way[2], SHADOW_STEP), 0)
	window.emission_energy_multiplier = lerpf(0.06, 1.25, dark)
	window.albedo_color = Color.WHITE
	for lamp: FlickerLight in get_tree().get_nodes_in_group("street_lamps"):
		lamp.share = clampf(dark * 2.0, 0.05, 1.0)
	if fireflies:
		fireflies.amount_ratio = lerpf(0.3, 1.0, dark)


## Indoors it is the windows that tell the hour; candles and fire stay as they are.
func shine_indoors(house: HouseDoor, dark: float) -> void:
	var light: Dictionary = house.light()
	sun.rotation_degrees = Vector3(-40, -52, 0)
	sun.light_color = light.sun.lerp(MOONLIT, dark * 0.6)
	sun.light_energy = light.sun_energy * lerpf(1.0, 0.6, dark)
	environment.ambient_light_color = light.ambient.lerp(Color("6a70b8"), dark * 0.55)
	environment.ambient_light_energy = light.ambient_energy * lerpf(1.0, 0.72, dark)
	window.emission_energy_multiplier = lerpf(0.8, 0.0, dark)
	window.albedo_color = Color.WHITE.lerp(Color("5a78d8"), dark)
	if seen_room != house.room:
		seen_room = house.room
		panes.clear()
		for lamp: OmniLight3D in seen_room.find_children("*", "OmniLight3D", true, false):
			if lamp.light_color.is_equal_approx(PANE):
				panes.append(lamp)
	for lamp in panes:
		if is_instance_valid(lamp):
			lamp.light_color = PANE.lerp(MOONLIT, dark)
			lamp.light_energy = lerpf(0.8, 0.45, dark)


## The row of a table for this very minute, between the hour before and the one after.
func mix(table: Array) -> Array:
	var after := 1
	while after < table.size() - 1 and table[after][0] < hour():
		after += 1
	var one: Array = table[after - 1]
	var two: Array = table[after]
	var part := clampf(inverse_lerp(one[0], two[0], hour()), 0.0, 1.0)
	var result := []
	for i in one.size():
		result.append(lerp(one[i], two[i], part))
	return result
