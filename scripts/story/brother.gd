class_name Brother
extends Sprite3D
## The older one, drawn from the same frames as the traveler but taller. He only turns to the sides and to the front.
## With another "sheet" he is somebody else who can run.

const SHEET := preload("res://art/people/brother.png")
const LOOK := preload("res://shaders/pixel_sprite.gdshader")
const PIXEL := 1.0 / 24.0
const FRAME := Vector2i(32, 46)
const RUN := 3.6
const HANDS := 0.95

var sheet: Texture2D = SHEET
var facing := "side"
var clock := 0.0
## A pose that stands over walking and waiting while it lasts.
var pose := -1
var going := false
var pace := RUN
var goal := Vector3.ZERO


func _ready() -> void:
	texture = sheet
	hframes = Player.COLUMNS
	vframes = Player.ROWS.size()
	pixel_size = PIXEL
	offset = Vector2(0, FRAME.y * 0.5 - 1.5)
	var look := ShaderMaterial.new()
	look.shader = LOOK
	look.set_shader_parameter("albedo_texture", sheet)
	material_override = look
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED


## Other clothes, or the glove in other hands.
func wear(other: Texture2D) -> void:
	sheet = other
	texture = other
	material_override.set_shader_parameter("albedo_texture", other)


func go(to: Vector3) -> void:
	goal = Vector3(to.x, global_position.y, to.z)
	going = true


func is_near(at: Vector3, reach: float) -> bool:
	return Vector2(at.x - global_position.x, at.z - global_position.z).length() < reach


func look_at_point(at: Vector3) -> void:
	facing = "side"
	flip_h = at.x < global_position.x


func hands() -> Vector3:
	return global_position + Vector3(-0.5 if flip_h else 0.5, HANDS, 0.08)


func _physics_process(delta: float) -> void:
	clock += delta
	if going:
		var way := goal - global_position
		if absf(way.x) > 0.05:
			look_at_point(goal)
		global_position = global_position.move_toward(goal, pace * delta)
		going = global_position.distance_to(goal) > 0.02
	var column := int(clock * 1.8) % Player.IDLE_FRAMES
	if pose >= 0:
		column = pose
	elif going:
		column = Player.RUN_COLUMN + int(clock * 12.0) % Player.RUN_FRAMES
	frame = Player.ROWS[facing] * Player.COLUMNS + column
