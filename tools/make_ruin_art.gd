extends SceneTree
## Draws the burnt trees of the ruined town. godot --headless --path . --script tools/make_ruin_art.gd, then --import.

const SIZE := Vector2i(88, 108)
const TONES := [Color("6a5560"), Color("4a3a48"), Color("33283a")]
const INK := Color("1a1220")

var rng := RandomNumberGenerator.new()


func _initialize() -> void:
	for i in [1, 2]:
		rng.seed = 40 + i * 7
		var image := Image.create_empty(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8)
		branch(image, Vector2(44, 106), -PI * 0.5 + rng.randf_range(-0.06, 0.06), 34.0, 9.0, 0)
		for side in [-1.0, 1.0]:
			limb(image, Vector2(44 + side * 2.0, 101), Vector2(44 + side * 9.0, 106), 4.0, 1.5)
		outline(image)
		image.save_png("res://art/props/tree_dead_%d.png" % i)
	quit()


func branch(image: Image, from: Vector2, angle: float, length: float, width: float, depth: int) -> void:
	var middle := from + Vector2.from_angle(angle + rng.randf_range(-0.16, 0.16)) * length * 0.55
	var to := middle + Vector2.from_angle(angle + rng.randf_range(-0.22, 0.22)) * length * 0.45
	limb(image, from, middle, width, width * 0.82)
	limb(image, middle, to, width * 0.82, width * 0.62)
	if depth == 4 or width < 1.3:
		return
	if depth == 0:
		branch(image, middle, angle - 0.95, length * 0.5, width * 0.45, 2)
	for side in [-1.0, 1.0]:
		branch(image, to, angle + side * rng.randf_range(0.32, 0.72), length * rng.randf_range(0.62, 0.8), width * 0.62, depth + 1)


func limb(image: Image, from: Vector2, to: Vector2, thick: float, thin: float) -> void:
	var steps := int(from.distance_to(to) * 2.0) + 1
	var across := (to - from).orthogonal().normalized()
	if across.x > 0.0:
		across = -across
	for i in steps + 1:
		var t := float(i) / steps
		var half := lerpf(thick, thin, t) * 0.5
		var w := -half
		while w <= half:
			var p := Vector2i((from.lerp(to, t) + across * w).floor())
			if Rect2i(1, 1, SIZE.x - 2, SIZE.y - 2).has_point(p):
				var shade := 0 if w > half * 0.35 else 1 if w > -half * 0.3 else 2
				image.set_pixelv(p, TONES[shade])
			w += 0.5


func outline(image: Image) -> void:
	var before := image.duplicate() as Image
	for y in SIZE.y:
		for x in SIZE.x:
			if before.get_pixel(x, y).a > 0.0:
				continue
			for way in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var near: Vector2i = Vector2i(x, y) + way
				if Rect2i(Vector2i.ZERO, SIZE).has_point(near) and before.get_pixelv(near).a > 0.0:
					image.set_pixel(x, y, INK)
					break
