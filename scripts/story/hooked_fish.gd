class_name HookedFish
extends Sprite3D
## The carp out of the water. It hangs by the mouth, swings with the line and flaps with the strength it has left.

const SHEET := preload("res://art/story/hooked.png")
const LOOK := preload("res://shaders/pixel_sprite.gdshader")
const BENDS := 5
const PIXEL := 1.0 / 30.0
## From the middle of a drawing to the mouth, in pixels.
const MOUTH := Vector2(16, 0)

## From 1, just caught, to 0.
var strength := 1.0
var swing := 0.0
var turn := 0.0
var flap := 0.0
var clock := 0.0
var last := Vector3.INF


func _ready() -> void:
	texture = SHEET
	hframes = BENDS
	frame = BENDS / 2
	pixel_size = PIXEL
	texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	shaded = true
	offset = -MOUTH
	rotation.z = PI * 0.5


## Follows the end of the line; every jerk of it makes the fish swing.
func hang(at: Vector3, delta: float) -> void:
	clock += delta
	if last != Vector3.INF:
		turn += clampf((at.x - last.x) * 5.0, -0.6, 0.6)
	last = at
	global_position = at
	flap = maxf(flap - delta, 0.0)
	if flap <= 0.0 and randf() < delta * 2.2 * strength:
		flap = randf_range(0.35, 0.8)
		turn += randf_range(-1.6, 1.6) * strength
		Sfx.at("plop", at, -14.0)
	turn += (-swing * 26.0 - turn * 1.6) * delta
	swing += turn * delta
	rotation.z = PI * 0.5 + swing
	var bend := sin(clock * 24.0) * strength if flap > 0.0 else sin(clock * 2.4) * 0.35 * strength
	frame = clampi(roundi((bend + 1.0) * 0.5 * (BENDS - 1)), 0, BENDS - 1)
