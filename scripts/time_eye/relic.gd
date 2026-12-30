class_name Relic
extends Node3D

enum Era { MEDIEVAL, INCA, PRESENT, FUTURE }

@export_enum("stick", "stone", "board") var kind := "stick"
@export var era := Era.PRESENT

const CHOICES := [0, 1, 3]
const CELL := 48
const PIXEL := 0.7 / 24.0
const ROWS := {"stick": 0, "stone": 1, "board": 2}
## Offset that puts the handle of each form, in era order, on the hand.
const GRIPS := {
	"stick": [Vector2(0, 13), Vector2(0, 13), Vector2(0, 12), Vector2(0, 14)],
	"stone": [Vector2(4, 13), Vector2(0, 14), Vector2(0, 14), Vector2(0, 13)],
	"board": [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO],
}
const ERAS := [
	{"name": "Medieval", "year": "1200", "color": Color("9fb8e8")},
	{"name": "Inca", "year": "1450", "color": Color("ffbe3d")},
	{"name": "Presente", "year": "Hoy", "color": Color("f3e3c0")},
	{"name": "Futuro", "year": "2400", "color": Color("4df0ff")},
]
const FORMS := {
	"stick": [
		{"name": "Espada de acero", "custom": "El arma de un caballero, forjada para jurar lealtad."},
		{"name": "Macana de chonta", "custom": "Espada de madera dura con filo de oro, digna de un guerrero inca."},
		{"name": "Palo", "custom": "Una rama caída. Nadie la mira dos veces."},
		{"name": "Espada láser", "custom": "Un filo de luz que no pesa y no se gasta."},
	],
	"stone": [
		{"name": "Mangual", "custom": "La piedra se volvió hierro con púas y cadena."},
		{"name": "Huaraca", "custom": "Honda tejida a mano para lanzar piedras a gran distancia."},
		{"name": "Piedra", "custom": "Lleva aquí más tiempo que el pueblo."},
		{"name": "Orbe de plasma", "custom": "Una estrella diminuta atrapada en un anillo."},
	],
	"board": [
		{"name": "Escudo de caballero", "custom": "Acero y colores de una casa noble."},
		{"name": "Escudo inca", "custom": "Madera, tejido y plumas, con el sol en el centro."},
		{"name": "Tabla", "custom": "Un trozo de madera que sobró de alguna cerca."},
		{"name": "Escudo de energía", "custom": "Luz sólida que se despliega desde un pequeño emisor."},
	],
}
const REGROW_TIME := 6.0
const GLOWS := {"stick": Color("4df0ff"), "stone": Color("d870ff"), "board": Color("4db8ff")}

var held := false
var loose := false
var exposure := 0.0
var unseen := 0.0
var home := Vector3.ZERO

@onready var sprite: Sprite3D = $Sprite
@onready var light: OmniLight3D = $Light


func _ready() -> void:
	add_to_group("relics")
	if loose:
		add_to_group("branches")
	home = global_position
	sprite.pixel_size = PIXEL
	refresh()
	rest()


func form() -> Dictionary:
	return FORMS[kind][era]


func refresh() -> void:
	sprite.frame = ROWS[kind] * ERAS.size() + era
	light.light_color = GLOWS[kind]
	light.light_energy = 1.3 if era == Era.FUTURE else 0.0


func stare(amount: float) -> bool:
	unseen = 0.0
	exposure += amount
	sprite.set_instance_shader_parameter("highlight", exposure * 5.0)
	return exposure >= 1.0


func lose_sight(delta: float) -> void:
	forget()
	if era == Era.PRESENT:
		return
	unseen += delta
	if unseen > 0.35:
		Sfx.at("time_back", global_position)
		travel(Era.PRESENT)


func forget() -> void:
	if exposure > 0.0:
		exposure = 0.0
		sprite.set_instance_shader_parameter("highlight", 0.0)


func travel(new_era: int) -> void:
	exposure = 0.0
	unseen = 0.0
	era = new_era as Era
	refresh()
	if held:
		sprite.offset = GRIPS[kind][era]
	else:
		rest()
	sprite.scale = Vector3(0.15, 1.5, 1.0)
	create_tween().tween_property(sprite, "scale", Vector3.ONE, 0.45).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	create_tween().tween_method(func(v: float) -> void: sprite.set_instance_shader_parameter("highlight", v), 6.0, 0.0, 0.45)


func grab() -> void:
	held = true
	sprite.offset = GRIPS[kind][era]
	sprite.position = Vector3.ZERO
	sprite.rotation = Vector3.ZERO


func tumble(start: Vector3, spot: Vector3) -> void:
	remove_from_group("relics")
	global_position = start
	home = spot
	var drop := create_tween()
	drop.tween_property(self, "global_position", spot, 0.45).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	drop.parallel().tween_property(self, "rotation:z", TAU, 0.45)
	drop.tween_callback(func() -> void:
		rest()
		add_to_group("relics")
		Sfx.at("drop", spot)
		Effects.burst(get_parent(), spot + Vector3.UP * 0.1, Color("b98a55"), 8, 1.8))


func on_water_changed(solid: bool) -> void:
	if solid or held or not visible:
		return
	remove_from_group("relics")
	var fall := create_tween()
	fall.tween_property(self, "global_position:y", -0.45, 0.28).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	fall.tween_callback(func() -> void: Effects.burst(get_parent(), global_position + Vector3.UP * 0.1, Color("8fdcf0"), 18, 3.0))
	fall.tween_callback(func() -> void: Sfx.at("splash", global_position, -4.0))
	fall.tween_property(self, "global_position:y", -1.3, 0.5)
	fall.tween_interval(1.5)
	fall.tween_callback(func() -> void:
		transform = Transform3D.IDENTITY
		global_position = home
		rest()
		add_to_group("relics"))


func shatter() -> void:
	remove_from_group("relics")
	visible = false
	for half in 2:
		throw_piece(half)
	Sfx.at("wood_break", global_position)
	Effects.burst(get_parent(), global_position + Vector3.UP * 0.3, Color("b98a55"), 16, 3.0)
	await get_tree().create_timer(REGROW_TIME, false).timeout
	if loose:
		queue_free()
		return
	transform = Transform3D.IDENTITY
	global_position = home
	visible = true
	held = false
	travel(Era.PRESENT)
	add_to_group("relics")


func throw_piece(half: int) -> void:
	var piece := Sprite3D.new()
	piece.texture = sprite.texture
	piece.region_enabled = true
	piece.region_rect = Rect2(era * CELL, ROWS[kind] * CELL + half * CELL * 0.5, CELL, CELL * 0.5)
	piece.pixel_size = PIXEL
	piece.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	piece.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	piece.shaded = true
	get_parent().add_child(piece)
	var start := global_position + Vector3.UP * (0.6 - half * 0.3)
	var way := 1.0 if half == 0 else -1.0
	piece.global_position = start
	var fly := piece.create_tween()
	fly.tween_method(func(t: float) -> void:
		piece.global_position = start + Vector3(way * t * 0.9, sin(t * PI) * 0.7 - t * (start.y - global_position.y - 0.1), 0.15)
		piece.rotation.z = -way * t * 7.0, 0.0, 1.0, 0.55)
	fly.tween_interval(1.6)
	fly.tween_property(piece, "scale", Vector3.ONE * 0.01, 0.3)
	fly.tween_callback(piece.queue_free)


func rest() -> void:
	held = false
	rotation = Vector3.ZERO
	sprite.offset = Vector2.ZERO
	if kind == "stone" and era == Era.PRESENT:
		sprite.position = Vector3(0, 0.43, 0)
		sprite.rotation_degrees = Vector3.ZERO
	else:
		sprite.position = Vector3(0, 0.3, 0)
		sprite.rotation_degrees = Vector3(-62, 0, 38 if kind != "board" else 14)
