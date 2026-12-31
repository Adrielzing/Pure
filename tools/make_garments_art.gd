extends SceneTree
## Draws what goes on the head: one row each, seen from the front, from behind and from the side.
## Every cell fits over a frame of the traveler, with HEADROOM more rows on top.
## godot --headless --path . -s tools/make_garments_art.gd

const SIZE := Vector2i(32, 54)
const MIDDLE := 16
const FRONT := 0
const BACK := 1
const SIDE := 2
const GOLD := "f2b83c"
## Same order as Garments.HATS.
const DRAW := ["band", "straw", "flowers", "fur", "turban", "wizard", "goggles", "crown"]

var image: Image
var origin := Vector2i.ZERO


func _init() -> void:
	image = Image.create(SIZE.x * 3, SIZE.y * DRAW.size(), false, Image.FORMAT_RGBA8)
	for row in DRAW.size():
		for view in 3:
			origin = Vector2i(view, row) * SIZE
			call(DRAW[row], view)
			if view == SIDE:
				tilt()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://art/wardrobe"))
	image.save_png("res://art/wardrobe/hats.png")
	quit()


func dot(x: int, y: int, color: Color) -> void:
	if Rect2i(1, 1, SIZE.x - 2, SIZE.y - 2).has_point(Vector2i(x, y)):
		image.set_pixelv(origin + Vector2i(x, y), color)


func box(x: int, y: int, wide: int, high: int, color: Color) -> void:
	for i in wide:
		for j in high:
			dot(x + i, y + j, color)


func ramp(code: String) -> Array[Color]:
	var plain := Color(code)
	return [plain.lerp(Color("fff0c0"), 0.42), plain, plain.lerp(Color("4a2a68"), 0.32), plain.lerp(Color("2a1848"), 0.58)]


## A shape given by its half width in every row, lit from the left.
func shape(top: int, halves: Array, tones: Array[Color], shift := 0) -> void:
	for j in halves.size():
		var half: int = halves[j]
		for x in range(-half, half):
			var across := (x + half + 0.5) / (half * 2.0)
			var tone := 0 if across < 0.2 else (1 if across < 0.62 else (2 if across < 0.86 else 3))
			dot(MIDDLE + x + shift, top + j, tones[tone])


## Seen from the side a hat rests lower on the nape than on the forehead.
func tilt() -> void:
	var cell := image.get_region(Rect2i(origin, SIZE))
	image.fill_rect(Rect2i(origin, SIZE), Color.TRANSPARENT)
	for x in SIZE.x:
		var fall := roundi((MIDDLE - x) * 0.13)
		for y in SIZE.y:
			if cell.get_pixel(x, y).a > 0.5:
				dot(x - roundi((21 - y - fall) * 0.13), y + fall, cell.get_pixel(x, y))


## The edge of a hat seen from the side: thin at both ends, light above and dark below.
func brim(from: int, to: int, y: int, tones: Array[Color]) -> void:
	for x in range(from, to):
		var across := float(x - from) / (to - from)
		var end := x < from + 3 or x >= to - 3
		dot(x, y, tones[0 if across < 0.3 else (1 if across < 0.75 else 2)])
		if not end:
			dot(x, y + 1, tones[2 if across < 0.6 else 3])


func band(view: int) -> void:
	var cloth := ramp("d23a44")
	shape(20, [7, 7, 7], cloth)
	box(MIDDLE - 7, 22, 14, 1, cloth[2])
	if view == FRONT:
		box(MIDDLE - 2, 20, 4, 3, Color("e6ecf5"))
		box(MIDDLE - 1, 21, 2, 1, Color("7a86a8"))
	elif view == BACK:
		box(MIDDLE - 1, 19, 3, 4, cloth[2])
	else:
		box(MIDDLE + 5, 20, 2, 3, Color("e6ecf5"))
		box(MIDDLE - 8, 20, 2, 3, cloth[2])


func straw(view: int) -> void:
	var cloth := ramp("e8c260")
	if view == SIDE:
		shape(12, [4, 6, 6, 7, 7, 7], cloth, -1)
		shape(18, [7, 7], ramp("b83a42"), -1)
		brim(3, 29, 20, cloth)
		for i in 4:
			dot(MIDDLE - 6 + i * 3, 14 + i % 2, cloth[2])
		return
	shape(12, [5, 6, 7, 7, 7], cloth)
	shape(17, [7, 7], ramp("b83a42"))
	shape(19, [12, 14, 12], cloth)
	box(MIDDLE - 9, 21, 20, 1, cloth[2])
	for i in 6:
		dot(MIDDLE - 10 + i * 4, 20, cloth[2])
		dot(MIDDLE - 5 + i * 2, 14, cloth[2 if i > 2 else 1])


func flowers(view: int) -> void:
	var leaf := ramp("5a9a48")
	shape(18, [6, 7, 7], leaf)
	var colors := [Color("f58ab0"), Color("fff4e4"), Color("ffcf4a"), Color("f58ab0"), Color("b48af0")]
	for i in 5:
		var x := MIDDLE - 7 + i * 3
		var y := 18 + (1 if i in [0, 4] else 0) + (0 if view != BACK else 1)
		var petal: Color = colors[(i + view) % 5]
		box(x, y - 1, 1, 3, petal)
		box(x - 1, y, 3, 1, petal)
		dot(x, y, Color("ffd84a") if petal != colors[2] else Color("a8602a"))
	dot(MIDDLE + 7, 20, leaf[2])


func fur(view: int) -> void:
	var cloth := ramp("4a78c8")
	var white := ramp("ece8f2")
	var back := -1 if view == SIDE else 0
	shape(13, [5, 7, 8, 8, 8], cloth, back)
	shape(8, [2, 3, 3, 3, 2], white, back)
	for x: int in [MIDDLE - 3, MIDDLE + 3]:
		box(x + back, 14, 1, 4, cloth[2])
	shape(18, [9, 9, 8] if view != SIDE else [8, 8, 8], white, back)
	for i in 5:
		dot(MIDDLE - 7 + i * 3, 19, white[2])
	if view == SIDE:
		box(MIDDLE - 9, 21, 5, 3, cloth[1])
		box(MIDDLE - 9, 23, 4, 1, cloth[2])
		box(MIDDLE - 4, 21, 5, 4, cloth[1])
		box(MIDDLE, 21, 1, 4, cloth[2])
		box(MIDDLE - 4, 25, 5, 1, white[1])
		box(MIDDLE - 3, 26, 3, 1, white[2])
	else:
		box(MIDDLE - 9, 21, 3, 7, white[0])
		box(MIDDLE + 6, 21, 3, 7, white[2])
	if view == BACK:
		shape(21, [7, 7, 7, 6], cloth)


func turban(view: int) -> void:
	var cloth := ramp("38a89c")
	if view == SIDE:
		shape(11, [4, 6, 8, 8, 9, 9, 8, 8, 7], cloth, -1)
		for i in 13:
			dot(MIDDLE - 9 + i, 18 - i * i / 24, cloth[3])
			dot(MIDDLE - 5 + i, 20 - i / 3, cloth[2])
			dot(MIDDLE - 8 + i, 14 - i / 6, cloth[2])
		box(MIDDLE - 9, 19, 3, 6, cloth[1])
		box(MIDDLE - 7, 19, 1, 6, cloth[2])
		box(MIDDLE + 5, 14, 2, 4, Color(GOLD))
		dot(MIDDLE + 6, 15, Color("e0405a"))
		dot(MIDDLE + 6, 16, Color("e0405a"))
		box(MIDDLE + 4, 10, 2, 4, Color("fff4e4"))
		dot(MIDDLE + 3, 9, Color("fff4e4"))
		return
	shape(11, [4, 7, 8, 9, 9, 9, 8, 8, 7], cloth)
	for i in 10:
		dot(MIDDLE - 7 + i, 12 + i * 2 / 3, cloth[3])
		dot(MIDDLE + 7 - i, 13 + i / 2, cloth[2])
		dot(MIDDLE - 7 + i, 18 - i / 4, cloth[2])
	if view == BACK:
		box(MIDDLE - 1, 19, 4, 9, cloth[1])
		box(MIDDLE + 2, 19, 1, 9, cloth[2])
		return
	box(MIDDLE - 1, 10, 2, 5, Color("fff4e4"))
	box(MIDDLE - 2, 15, 4, 3, Color(GOLD))
	box(MIDDLE - 1, 15, 2, 2, Color("e0405a"))


func wizard(view: int) -> void:
	var cloth := ramp("6a4ab8")
	for j in 16:
		var half := 1 + j * 7 / 16
		var bend := maxi(5 - j, 0) * (-1 if view == SIDE else 1)
		shape(2 + j, [half], cloth, bend - (1 if view == SIDE else 0))
	for star: Vector2i in [Vector2i(-2, 13), Vector2i(2, 9), Vector2i(1, 14)]:
		dot(MIDDLE + star.x, star.y, Color("ffe48a"))
	if view == SIDE:
		# Folds where the tip starts to hang.
		box(MIDDLE - 3, 8, 3, 1, cloth[3])
		box(MIDDLE - 2, 11, 4, 1, cloth[2])
		shape(17, [7, 7], ramp(GOLD), -1)
		brim(3, 29, 19, cloth)
		box(MIDDLE + 3, 16, 2, 3, Color("fff0b0"))
		return
	shape(16, [7, 7], ramp(GOLD))
	shape(18, [11, 14, 12], cloth)
	box(MIDDLE - 9, 20, 20, 1, cloth[3])
	if view == FRONT:
		box(MIDDLE - 1, 15, 3, 3, Color("fff0b0"))
		dot(MIDDLE, 16, cloth[3])


func goggles(view: int) -> void:
	box(MIDDLE - 7, 19, 14, 2, Color("6a4432"))
	box(MIDDLE - 7, 20, 14, 1, Color("4a2c2a"))
	var lenses := [MIDDLE - 6, MIDDLE + 1] if view == FRONT else []
	if view == SIDE:
		box(MIDDLE + 3, 17, 2, 5, Color("94562e"))
		box(MIDDLE + 5, 16, 2, 6, Color("d8943a"))
		box(MIDDLE + 7, 17, 1, 4, Color("58d8e8"))
		dot(MIDDLE + 7, 17, Color.WHITE)
		return
	for x: int in lenses:
		box(x, 16, 5, 1, Color("ffd878"))
		box(x - 1, 17, 7, 4, Color("d8943a"))
		box(x, 21, 5, 1, Color("94562e"))
		box(x, 17, 5, 4, Color("58d8e8"))
		box(x, 19, 5, 2, Color("2c98c0"))
		box(x + 1, 17, 1, 2, Color.WHITE)
	if view == BACK:
		box(MIDDLE - 1, 18, 3, 4, Color("d8943a"))


func crown(view: int) -> void:
	var gold := ramp(GOLD)
	shape(16, [7, 7, 7], gold)
	box(MIDDLE - 7, 18, 14, 1, gold[2])
	for i in 5:
		var x := MIDDLE - 7 + i * 3
		var high := 5 if i == 2 else 3
		box(x, 16 - high, 2, high, gold[0 if i < 2 else (1 if i < 4 else 2)])
		dot(x, 15 - high, Color("fff4c8"))
	if view != BACK:
		var middle := MIDDLE - 1 if view == FRONT else MIDDLE + 3
		box(middle, 16, 2, 2, Color("4ad0f0"))
		dot(middle, 16, Color.WHITE)
		dot(MIDDLE - 5, 17, Color("e0405a"))
		dot(MIDDLE + 4, 17, Color("e0405a"))
