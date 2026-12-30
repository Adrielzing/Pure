class_name CarryingArm
extends Sprite3D
## The fist that closes over whatever is being carried, plus the far arm that the side view does not draw.

const FRAME := Vector2i(32, 40)
const SKIN := {"": [Color("f8c799"), Color("db8b69")], "_north": [Color("e2453f"), Color("9c2434")], "_south": [Color("3f7fe8"), Color("2348a0")]}
const SLEEVE := [Color("3d488e"), Color("25204f"), Color("25204f")]
const SLEEVE_LIT := [Color("6b8ad0"), Color("3d488e"), Color("25204f")]

var canvas := Image.create_empty(FRAME.x, FRAME.y, false, Image.FORMAT_RGBA8)
var picture := ImageTexture.create_from_image(canvas)
var painted := ""
var lit := false


func _ready() -> void:
	texture = picture
	pixel_size = 1.0 / 24.0
	offset = Vector2(0, 17.5)
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var look := ShaderMaterial.new()
	look.shader = preload("res://shaders/player.gdshader")
	look.set_shader_parameter("albedo_texture", picture)
	material_override = look


func reach(fist: Vector2, shoulder: Vector2, with_sleeve: bool, skin: String) -> void:
	var id := "%s %s %s %s %s" % [fist.round(), shoulder.round(), with_sleeve, skin, lit]
	if id == painted:
		return
	painted = id
	canvas.fill(Color.TRANSPARENT)
	var corner := Vector2i((fist - Vector2(1.5, 1.0)).round())
	if with_sleeve:
		var steps := int(maxf(absf(fist.x - shoulder.x), absf(fist.y - shoulder.y)))
		var across := Vector2i.DOWN if absf(fist.x - shoulder.x) >= absf(fist.y - shoulder.y) else Vector2i.RIGHT
		for i in steps:
			var at := Vector2i(shoulder.lerp(fist, float(i) / steps).round())
			for k in 3:
				dot(at + across * (k - 1), (SLEEVE_LIT if lit else SLEEVE)[k])
	var tones: Array = SKIN[skin]
	for y in 3:
		for x in 3:
			dot(corner + Vector2i(x, y), tones[1] if y == 2 or (x == 2 and y == 1) else tones[0])
	picture.update(canvas)


func dot(at: Vector2i, color: Color) -> void:
	if Rect2i(Vector2i.ZERO, FRAME).has_point(at):
		canvas.set_pixelv(at, color)
