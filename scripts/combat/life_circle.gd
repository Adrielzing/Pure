extends Control

const SIDE := 132.0

var circle: ColorRect
var heart: TextureRect
var ratio := 1.0
var motion: Tween


func _ready() -> void:
	circle = ColorRect.new()
	circle.size = Vector2.ONE * SIDE
	circle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var material_look := ShaderMaterial.new()
	material_look.shader = preload("res://shaders/life_circle.gdshader")
	for id: String in ["life", "trail"]:
		material_look.set_shader_parameter(id, 1.0)
	material_look.set_shader_parameter("hurt", 0.0)
	circle.material = material_look
	add_child(circle)
	var atlas := AtlasTexture.new()
	atlas.atlas = preload("res://art/combat/combat.png")
	atlas.region = Rect2(0, 96, 32, 32)
	heart = TextureRect.new()
	heart.texture = atlas
	heart.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	heart.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	heart.mouse_filter = Control.MOUSE_FILTER_IGNORE
	heart.size = Vector2.ONE * 64.0
	heart.position = Vector2.ONE * (SIDE - 64.0) * 0.5
	heart.pivot_offset = Vector2.ONE * 32.0
	add_child(heart)


func _process(_delta: float) -> void:
	var pace := 0.012 if ratio <= 0.3 else 0.004
	var strength := 0.16 if ratio <= 0.3 else 0.04
	heart.scale = Vector2.ONE * (1.0 + maxf(sin(Time.get_ticks_msec() * pace), 0.0) * strength)


func show_health(health: int, total: int) -> void:
	var wanted := float(health) / total
	var look: ShaderMaterial = circle.material
	if motion:
		motion.kill()
	motion = create_tween().set_parallel()
	if wanted < ratio:
		look.set_shader_parameter("life", wanted)
		look.set_shader_parameter("hurt", 1.0)
		motion.tween_property(look, "shader_parameter/hurt", 0.0, 0.25)
		motion.tween_property(look, "shader_parameter/trail", wanted, 0.45).set_delay(0.3)
	else:
		motion.tween_property(look, "shader_parameter/life", wanted, 0.35)
		motion.tween_property(look, "shader_parameter/trail", wanted, 0.35)
		motion.tween_property(look, "shader_parameter/hurt", 0.0, 0.1)
	ratio = wanted
