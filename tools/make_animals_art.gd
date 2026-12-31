extends SceneTree
## Draws the animals of the valley, looking to the right: one row each, with standing, two steps and grazing.
## godot --headless --path . -s tools/make_animals_art.gd

const SIZE := Vector2i(48, 36)
const FRAMES := 4
const INK := Color("2a1534")
const FLOOR := 33
const DITHER := [0.0, 0.5, 0.125, 0.625, 0.75, 0.25, 0.875, 0.375, 0.1875, 0.6875, 0.0625, 0.5625, 0.9375, 0.4375, 0.8125, 0.3125]
const WOOL := ["a894b0", "d0c0cc", "f0e4dc", "fff8ea"]
const DARK := ["2c2030", "4a3644", "6a5058"]
const HIDE := ["9c8894", "cfc0c0", "f2e8dc", "fffaf0"]
const SPOTS := ["3a2430", "5c3830", "84523c", "a87050"]
const PINK := ["b05a6c", "dc8488", "f6aca4", "ffd0c0"]
const RUST := ["7c3428", "ac4e2c", "d87838", "f4a854"]

var cell: Image


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://art/animals"))
	var sheet := Image.create(SIZE.x * FRAMES, SIZE.y * 4, false, Image.FORMAT_RGBA8)
	for row in 4:
		for frame in FRAMES:
			cell = Image.create(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8)
			[sheep, cow, hen, pig][row].call(frame)
			outline()
			sheet.blit_rect(cell, Rect2i(Vector2i.ZERO, SIZE), Vector2i(frame, row) * SIZE)
	sheet.save_png("res://art/animals/animals.png")
	quit()


func shade(ramp: Array, value: float, x: int, y: int) -> Color:
	return Color(ramp[mini(int(clampf(value, 0.0, 1.0) * (ramp.size() - 1) + DITHER[posmod(y, 4) * 4 + posmod(x, 4)] * 0.8), ramp.size() - 1)])


## An oval lit from the upper left.
func oval(at: Vector2, reach: Vector2, ramp: Array) -> void:
	for y in range(floori(at.y - reach.y), ceili(at.y + reach.y) + 1):
		for x in range(floori(at.x - reach.x), ceili(at.x + reach.x) + 1):
			var away := (Vector2(x + 0.5, y + 0.5) - at) / reach
			if away.length() <= 1.0:
				dot(x, y, shade(ramp, 0.62 - away.y * 0.42 - away.x * 0.2, x, y))


func bar(x: int, y: int, wide: int, high: int, color: Color) -> void:
	for i in wide:
		for j in high:
			dot(x + i, y + j, color)


func dot(x: int, y: int, color: Color) -> void:
	if x > 0 and y > 0 and x < SIZE.x - 1 and y < SIZE.y - 1:
		cell.set_pixel(x, y, color)


## Four legs; in a step the near and the far ones cross. The far ones are darker.
func legs(xs: Array, top: int, wide: int, ramp: Array, hoof: Color, frame: int) -> void:
	for i in 4:
		var far := i % 2 == 0
		var swing := 0
		if frame == 1 or frame == 2:
			swing = (2 if far == (frame == 1) else -2) * (1 if i < 2 else -1)
		var lift := 1 if swing > 0 else 0
		for y in range(top, FLOOR - lift):
			var lean := roundi(float(swing) * (y - top) / (FLOOR - top))
			bar(xs[i] + lean, y, wide, 1, Color(ramp[0 if far else 1]) if y < FLOOR - 2 - lift else hoof)


func sheep(frame: int) -> void:
	var up := 1 if frame == 1 else 0
	var low := frame == 3
	legs([15, 18, 27, 30], 25, 2, DARK, INK, frame)
	for puff: Array in [[Vector2(17, 20), 6.5], [Vector2(23, 17), 7.0], [Vector2(29, 19), 6.5], [Vector2(20, 23), 5.5], [Vector2(27, 23), 5.5], [Vector2(13, 19), 3.0]]:
		oval(puff[0] - Vector2(0, up), Vector2(puff[1], puff[1] * 0.92), WOOL)
	var head := Vector2(37, 27) if low else Vector2(35.5, 15 - up)
	oval(head, Vector2(4.6, 4.0), DARK)
	oval(head + Vector2(2.8, 1.4), Vector2(2.6, 2.4), DARK)
	oval(head + Vector2(-2.0, -3.4), Vector2(4.0, 2.6), WOOL)
	bar(int(head.x) - 5, int(head.y) - 1, 3, 2, Color(DARK[1]))
	bar(int(head.x) + 1, int(head.y) - 1, 1, 2, Color("fff8ea"))


func cow(frame: int) -> void:
	var up := 1 if frame == 1 else 0
	var low := frame == 3
	legs([10, 14, 28, 32], 23, 3, HIDE, INK, frame)
	bar(6, 13 - up, 1, 11, Color(HIDE[1]))
	bar(5, 23 - up, 3, 3, Color(SPOTS[0]))
	oval(Vector2(21, 17 - up), Vector2(15.0, 8.4), HIDE)
	oval(Vector2(26, 25 - up), Vector2(3.4, 2.4), PINK)
	for spot: Array in [[Vector2(13, 14), Vector2(4.6, 4.2)], [Vector2(24, 12), Vector2(5.2, 3.0)], [Vector2(27, 20), Vector2(4.2, 3.4)]]:
		oval(spot[0] - Vector2(0, up), spot[1], SPOTS)
	var head := Vector2(41, 27) if low else Vector2(39, 12 - up)
	oval(Vector2(35, 20 if low else 14 - up), Vector2(4.6, 5.2), HIDE)
	oval(head, Vector2(5.0, 4.8), SPOTS)
	oval(head + Vector2(2.6, 2.8), Vector2(3.8, 2.8), PINK)
	bar(int(head.x) - 3, int(head.y) - 7, 1, 3, Color("f0dca8"))
	bar(int(head.x) + 2, int(head.y) - 7, 1, 3, Color("f0dca8"))
	bar(int(head.x) - 7, int(head.y) - 3, 3, 2, Color(SPOTS[1]))
	bar(int(head.x) + 1, int(head.y) - 1, 1, 2, Color("fffaf0"))
	dot(int(head.x) + 4, int(head.y) + 3, INK)


func hen(frame: int) -> void:
	var low := frame == 3
	for i in 2:
		var x: int = 22 + i * 4 + ([0, 1, -1, 0][frame] * (1 if i == 0 else -1))
		bar(x, 29, 1, 4, Color("e8a030"))
		bar(x, FLOOR, 3, 1, Color("e8a030"))
	for i in 3:
		oval(Vector2(16.5 - i * 0.6, 21.0 - i * 1.6), Vector2(2.4, 3.4), RUST)
	oval(Vector2(23, 25), Vector2(7.2, 5.4), RUST)
	oval(Vector2(21.5, 25), Vector2(4.0, 2.8), [RUST[0], RUST[1], RUST[2]])
	var head := Vector2(31.5, 28) if low else Vector2(29, 18 + (1 if frame == 2 else 0))
	oval(Vector2(28, 23.5), Vector2(3.0, 3.8), RUST)
	oval(head, Vector2(3.3, 3.2), RUST)
	bar(int(head.x) - 1, int(head.y) - 5, 3, 2, Color("e03c3c"))
	bar(int(head.x) + 3, int(head.y), 2, 1, Color("ffd35a"))
	bar(int(head.x) + 2, int(head.y) + 2, 1, 2, Color("e03c3c"))
	dot(int(head.x) + 1, int(head.y) - 1, INK)


func pig(frame: int) -> void:
	var up := 1 if frame == 1 else 0
	var low := frame == 3
	legs([14, 17, 28, 31], 26, 3, PINK, Color("7a3c50"), frame)
	oval(Vector2(23, 21 - up), Vector2(11.5, 7.6), PINK)
	for part: Vector2i in [Vector2i(11, 17), Vector2i(10, 16), Vector2i(9, 17), Vector2i(10, 18), Vector2i(9, 19)]:
		dot(part.x, part.y - up, Color(PINK[1]))
	var head := Vector2(35, 26) if low else Vector2(34, 18 - up)
	oval(head, Vector2(5.6, 5.4), PINK)
	oval(head + Vector2(4.8, 1.4), Vector2(2.4, 2.6), [PINK[0], PINK[1], PINK[2]])
	bar(int(head.x) + 5, int(head.y) + 1, 1, 1, INK)
	bar(int(head.x) - 3, int(head.y) - 6, 3, 3, Color(PINK[0]))
	bar(int(head.x) + 2, int(head.y) - 1, 1, 2, INK)


## The same dark line that goes around everybody else.
func outline() -> void:
	var before := cell.duplicate() as Image
	for y in SIZE.y:
		for x in SIZE.x:
			if before.get_pixel(x, y).a > 0.5:
				continue
			for side: Vector2i in [Vector2i.DOWN, Vector2i.UP, Vector2i.RIGHT, Vector2i.LEFT]:
				var at := Vector2i(x, y) + side
				if Rect2i(Vector2i.ZERO, SIZE).has_point(at) and before.get_pixelv(at).a > 0.5:
					var near := before.get_pixelv(at)
					cell.set_pixel(x, y, Color(near.r * 0.28 + 0.031, near.g * 0.22 + 0.024, near.b * 0.28 + 0.063))
					break
