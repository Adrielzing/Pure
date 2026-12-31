class_name Drink
extends CloseUp
## A cup on a table. The camera comes down to it as with a book; each sip lifts it to the mouth, empties it a
## little and gives life back. Some time after it is finished it is full again.

const KINDS := {
	"te": {"title": "Té de menta", "cup": Color("4f8f8a"), "liquid": Color("a9b84a"), "hot": true},
	"chocolate": {"title": "Chocolate caliente", "cup": Color("c4553f"), "liquid": Color("6b3a22"), "hot": true, "float": Color("fff4e2")},
	"jugo": {"title": "Jugo de manzana", "cup": Color("a8733a"), "liquid": Color("f0b23c"), "hot": false},
}
const SIPS := 3
const HEAL := 1
const REFILL := 60.0
const ZOOM := 0.074
const PITCH := 30.0
const WIDE := 0.17
const HIGH := 0.19
const WALL := 0.018
const DEEP := 0.03
const FULL := 0.155
const SIP := 0.028
const TILT := 0.95
## How far below and ahead of the camera the rim is, before drinking and while drinking.
const NEAR := Vector3(0, 0.12, 0.4)
const MOUTH := Vector3(0, 0.1, 0.27)

@export var kind := "te"

var about: Dictionary
var left := SIPS
var cup := Node3D.new()
var liquid := Node3D.new()
var steam: CPUParticles3D


func _ready() -> void:
	about = KINDS[kind]
	add_child(cup)
	var color: Color = about.cup
	box(cup, Vector3(WIDE, DEEP, WIDE), Vector3(0, DEEP * 0.5, 0), color.darkened(0.15))
	for side: float in [-1.0, 1.0]:
		box(cup, Vector3(WALL, HIGH, WIDE), Vector3(side * (WIDE - WALL) * 0.5, HIGH * 0.5, 0), color)
		box(cup, Vector3(WIDE, HIGH, WALL), Vector3(0, HIGH * 0.5, side * (WIDE - WALL) * 0.5), color.lightened(0.04))
		box(cup, Vector3(0.05, 0.022, 0.03), Vector3(WIDE * 0.5 + 0.025, 0.1 + side * 0.04, 0), color.darkened(0.08))
	box(cup, Vector3(0.022, 0.102, 0.03), Vector3(WIDE * 0.5 + 0.05, 0.1, 0), color.darkened(0.08))
	box(cup, Vector3(WIDE + 0.006, 0.02, WIDE + 0.006), Vector3(0, 0.05, 0), color.lightened(0.3))
	cup.add_child(liquid)
	var inside := WIDE - WALL * 2.0
	box(liquid, Vector3(inside, 0.006, inside), Vector3.ZERO, about.liquid)
	box(liquid, Vector3(inside * 0.45, 0.002, inside * 0.12), Vector3(-0.02, 0.004, -0.035), (about.liquid as Color).lightened(0.35))
	if about.has("float"):
		for at: Vector3 in [Vector3(-0.03, 0.01, 0.02), Vector3(0.025, 0.01, -0.01), Vector3(0.0, 0.01, 0.045)]:
			box(liquid, Vector3(0.034, 0.022, 0.034), at, about.float).rotation.y = at.x * 20.0
	if about.hot:
		add_steam()
	add_marks(0.25, 0.42)
	show_level()


func add_steam() -> void:
	steam = CPUParticles3D.new()
	var puff := QuadMesh.new()
	puff.size = Vector2.ONE * 0.022
	var look := StandardMaterial3D.new()
	look.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	look.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	look.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	look.albedo_color = Color(1, 0.97, 0.92, 0.3)
	puff.material = look
	steam.mesh = puff
	steam.amount = 12
	steam.lifetime = 1.6
	steam.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	steam.emission_box_extents = Vector3(0.045, 0.0, 0.045)
	steam.direction = Vector3.UP
	steam.spread = 14.0
	steam.gravity = Vector3.ZERO
	steam.initial_velocity_min = 0.07
	steam.initial_velocity_max = 0.14
	steam.position.y = HIGH
	steam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cup.add_child(steam)


func show_level() -> void:
	liquid.position.y = level()
	liquid.visible = left > 0
	spark.visible = left > 0 and not open
	if steam:
		steam.emitting = left > 0


func level() -> float:
	return FULL - SIP * (SIPS - left) if left > 0 else DEEP + 0.002


func caption() -> String:
	return "Beber: " + about.title if left > 0 else ""


## The life circle stays in sight, to see it fill.
func stays(item: Node) -> bool:
	return super(item) or item.is_in_group("life_circle")


func begin() -> void:
	await come(ZOOM, PITCH, Vector3(0.02, HIGH * 0.55, 0))
	await sip()


func use() -> void:
	if Input.is_action_just_pressed("touch"):
		sip()
	elif Input.is_action_just_pressed("cancel"):
		put_away()


func sip() -> void:
	busy = true
	clear_hint()
	var up := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	up.tween_method(raise, 0.0, 1.0, 0.75)
	await up.finished
	Sfx.at("gulp", global_position)
	Controls.rumble(0.15, 0.1, 0.2)
	if steam:
		steam.emitting = false
	left -= 1
	var drink := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	drink.tween_method(tip, 0.0, 1.0, 0.45)
	drink.tween_property(liquid, "position:y", level(), 0.95)
	await drink.finished
	player.get_node("Combat").heal(HEAL)
	var down := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	down.tween_method(tip, 1.0, 0.0, 0.25)
	down.tween_method(raise, 1.0, 0.0, 0.6)
	await down.finished
	Sfx.at("cup_down", global_position)
	show_level()
	if left == 0:
		await get_tree().create_timer(0.35, false).timeout
		await put_away()
		refill()
		return
	hint_keys([[Controls.key("touch"), "Otro trago"], [Controls.key("cancel"), "Dejar"]] as Array[Array])
	busy = false


## The rim, not the base, is what goes to the mouth. That is just under the camera, which may still be settling,
## so it is looked for on every step.
func raise(amount: float) -> void:
	hold_cup(amount, TILT * 0.3 * amount, NEAR)


func tip(amount: float) -> void:
	hold_cup(1.0, TILT * lerpf(0.3, 1.0, amount), NEAR.lerp(MOUTH, amount))


func hold_cup(amount: float, turn: float, reach: Vector3) -> void:
	var view := camera.global_basis
	var rim := to_local(camera.global_position - view.z * reach.z - view.y * reach.y)
	cup.rotation.x = turn
	cup.position = Vector3.ZERO.lerp(rim - cup.basis.y * HIGH, amount)


func put_away() -> void:
	await leave()
	show_level()


func refill() -> void:
	await get_tree().create_timer(REFILL, false).timeout
	left = SIPS
	show_level()
