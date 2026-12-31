class_name AppleTree
extends Node3D
## An apple tree that does not want to be anything else: it can be shaken, made small and, for a blink, of stone.

const PICTURE := preload("res://art/story/apple_tree.png")
const LOOK := preload("res://shaders/pixel_sprite.gdshader")
const PIXEL := 1.0 / 24.0

var front := MeshInstance3D.new()
var look := ShaderMaterial.new()
var size := 1.0
var stone := false


func _ready() -> void:
	look.shader = LOOK
	look.set_shader_parameter("wind", 0.03)
	front.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	add_child(front)
	redraw()


## Drawn again at each size, so that its pixels are always as big as those of the rest.
func redraw() -> void:
	var texture: Texture2D = Matter.repaint(PICTURE, "stone") if stone else PICTURE
	if size < 1.0:
		var image := texture.get_image()
		image.convert(Image.FORMAT_RGBA8)
		var wanted := Vector2i((Vector2(image.get_size()) * size).round())
		image.resize(wanted.x, wanted.y, Image.INTERPOLATE_NEAREST)
		texture = ImageTexture.create_from_image(image)
	look.set_shader_parameter("albedo_texture", texture)
	var quad := QuadMesh.new()
	quad.size = Vector2(texture.get_size()) * PIXEL
	quad.center_offset = Vector3(0, quad.size.y * 0.5 - 0.04, 0)
	quad.material = look
	front.mesh = quad


func become(new_size: float, of_stone := false) -> void:
	size = new_size
	stone = of_stone
	redraw()


func top() -> Vector3:
	return global_position + Vector3(0, front.mesh.size.y * 0.62, 0.3)
