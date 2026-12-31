class_name Animal
extends CloseUp
## Wanders about its field, grazes and lets itself be petted. Hens run from whoever comes running.

const SHEET := preload("res://art/animals/animals.png")
const LOOK := preload("res://shaders/pixel_sprite.gdshader")
const CELL := Vector2i(48, 36)
const PIXEL := 1.0 / 24.0
## Same order as the sheet drawn by tools/make_animals_art.gd.
const ROWS := ["sheep", "cow", "hen", "pig"]
const KINDS := {
	"sheep": {"pet": "Acariciar a la oveja", "pace": 0.7, "size": 1.0},
	"cow": {"pet": "Acariciar a la vaca", "pace": 0.5, "size": 1.25},
	"hen": {"pet": "Acariciar a la gallina", "pace": 0.9, "size": 0.8},
	"pig": {"pet": "Acariciar al cerdo", "pace": 0.6, "size": 0.9},
}
const FRIGHT := 1.7

var kind := "sheep"
var field := Rect2()
var goal := Vector2.ZERO
var wait := 0.0
var grazing := false
var clock := randf() * 5.0
var hurry := 0.0
var hop := 0.0
var sprite := Sprite3D.new()


static func put(area: Node3D, what: String, where: Rect2, count: int) -> void:
	for i in count:
		var animal := Animal.new()
		animal.kind = what
		animal.field = where
		animal.position = Vector3(randf_range(where.position.x, where.end.x), 0, randf_range(where.position.y, where.end.y))
		area.add_child(animal)


func _ready() -> void:
	var material := ShaderMaterial.new()
	material.shader = LOOK
	material.set_shader_parameter("albedo_texture", SHEET)
	sprite.texture = SHEET
	sprite.hframes = 4
	sprite.vframes = ROWS.size()
	sprite.pixel_size = PIXEL * KINDS[kind].size
	sprite.offset = Vector2(0, CELL.y * 0.5 - 2.5)
	sprite.material_override = material
	sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	sprite.flip_h = randf() < 0.5
	add_child(sprite)
	add_marks(0.0, 1.2)
	spark.visible = false
	lamp.visible = false
	wait = randf_range(0.0, 3.0)
	goal = Vector2(position.x, position.z)


func caption() -> String:
	return KINDS[kind].pet if hurry <= 0.0 else ""


func begin() -> void:
	hop = 0.35
	grazing = false
	wait = 1.6
	goal = Vector2(global_position.x, global_position.z)
	Sfx.at(kind, global_position)
	Effects.burst(get_parent(), global_position + Vector3(0, 1.1 * KINDS[kind].size, 0.2), Color("ff8fa8"), 9, 1.5, -1.0)


func _process(delta: float) -> void:
	clock += delta
	hurry = maxf(hurry - delta, 0.0)
	hop = maxf(hop - delta, 0.0)
	var here := Vector2(global_position.x, global_position.z)
	if kind == "hen" and hurry <= 0.0 and away() < FRIGHT and Vector2(player.velocity.x, player.velocity.z).length() > 3.6:
		hurry = 1.1
		goal = inside(here + (here - Vector2(player.global_position.x, player.global_position.z)).normalized() * 3.0)
		Sfx.at("hen", global_position, -3.0)
	var walking := here.distance_to(goal) > 0.05
	if walking:
		var next := here.move_toward(goal, KINDS[kind].pace * (3.6 if hurry > 0.0 else 1.0) * delta)
		sprite.flip_h = goal.x < here.x
		global_position = Vector3(next.x, 0, next.y)
	else:
		rest(delta)
	sprite.position.y = absf(sin(hop / 0.35 * PI)) * 0.22 + (absf(sin(clock * 18.0)) * 0.08 if hurry > 0.0 else 0.0)
	var column := 3 if grazing and (Daytime.is_night() or fmod(clock, 2.4) < 1.9) else 0
	if walking:
		column = 1 + int(clock * (12.0 if hurry > 0.0 else 4.5)) % 2
	sprite.frame = ROWS.find(kind) * 4 + column


func rest(delta: float) -> void:
	wait -= delta
	if wait > 0.0:
		return
	wait = randf_range(1.5, 5.0)
	if Daytime.is_night():
		grazing = true
		return
	if randf() < 0.55:
		grazing = not grazing
		return
	grazing = false
	goal = inside(Vector2(global_position.x, global_position.z) + Vector2(randf_range(-2.4, 2.4), randf_range(-1.2, 1.2)))
	if randf() < 0.12:
		Sfx.at(kind, global_position, -8.0)


func inside(at: Vector2) -> Vector2:
	return at.clamp(field.position, field.end)
