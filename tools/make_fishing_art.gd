extends SceneTree
## Draws the fish, their shadow and the fishing tools into res://art/fishing.
## godot --headless --path . --script tools/make_fishing_art.gd, then --import.

const INK := Color("1c1430")
const WHITE := Color("f4f8ff")
## Body length and height, and tones: body, shade, belly, fins. Same order as Fish.SPECIES.
const FISH := [
	[8.0, 3.6, "9fc4dc", "6b93b8", "eef6fa", "6b93b8"],
	[10.0, 4.8, "8aa86a", "5f7e4c", "f2e2b4", "c8743a"],
	[9.5, 6.2, "ffb23a", "d87a26", "ffe9a0", "f0613a"],
	[11.0, 6.0, "7a6a62", "54484a", "d8c4a4", "54484a"],
	[9.0, 5.4, "ffa8c4", "e06c98", "fff0f4", "ffd3e0"],
	[9.5, 5.0, "a8e4f8", "62b0dc", "f4fcff", "d4f4ff"],
	[12.0, 5.0, "5c8a58", "3c6248", "e4e8b0", "b0843c"],
	[9.5, 6.0, "c3cede", "8a97b2", "eef3fa", "d8404a"],
	[8.5, 7.4, "ffd35a", "d8952c", "fff3c0", "ff8a3c"],
	[9.5, 5.4, "4a3a9c", "2f2468", "6ff5e8", "ff5ad8"],
]

var image: Image


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute("res://art/fishing")
	var cells: Array[Callable] = []
	for i in FISH.size():
		cells.append(fish.bind(i))
	sheet("fish", 32, 32, cells, true)
	sheet("tools", 32, 32, [wooden_rod, reed_net, laser_rod], true)
	sheet("bait", 12, 12, [cork, spark], true)
	sheet("shadow", 24, 12, [shadow.bind(0), shadow.bind(1)], false)
	sheet("net", 56, 56, [net], false)
	sheet("target", 24, 24, [target], false)
	sheet("hole", 24, 24, [hole], false)
	quit()


func sheet(id: String, wide: int, high: int, cells: Array, line: bool) -> void:
	var all := Image.create_empty(wide * cells.size(), high, false, Image.FORMAT_RGBA8)
	for i in cells.size():
		image = Image.create_empty(wide, high, false, Image.FORMAT_RGBA8)
		cells[i].call()
		if line:
			outline()
		all.blit_rect(image, Rect2i(0, 0, wide, high), Vector2i(i * wide, 0))
	all.save_png("res://art/fishing/%s.png" % id)


func dot(x: int, y: int, color: Color) -> void:
	if Rect2i(Vector2i.ZERO, image.get_size()).has_point(Vector2i(x, y)):
		image.set_pixel(x, y, color)


func box(x: int, y: int, wide: int, high: int, color: Color) -> void:
	for j in high:
		for i in wide:
			dot(x + i, y + j, color)


func shape(points: Array, color: Color) -> void:
	var outline_points := PackedVector2Array(points)
	for y in image.get_height():
		for x in image.get_width():
			if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), outline_points):
				image.set_pixel(x, y, color)


func fish(index: int) -> void:
	var data: Array = FISH[index]
	var long: float = data[0]
	var high: float = data[1]
	var tones: Array[Color] = [Color(data[2]), Color(data[3]), Color(data[4]), Color(data[5])]
	var c := Vector2(17.5, 16.0)
	var back := c.x - long
	# Tail and fins behind the body. The head looks right.
	shape([Vector2(back + 4, c.y), Vector2(back - 3.5, c.y - high), Vector2(back - 1, c.y), Vector2(back - 3.5, c.y + high)], tones[3])
	shape([Vector2(c.x - 5, c.y - high + 1.5), Vector2(c.x - 3, c.y - high - 3.2), Vector2(c.x + 4, c.y - high + 1.5)], tones[3])
	shape([Vector2(c.x - 3, c.y + high - 1.5), Vector2(c.x - 4, c.y + high + 2.4), Vector2(c.x + 2, c.y + high - 1.5)], tones[3])
	for y in 32:
		for x in 32:
			var u := (x + 0.5 - c.x) / long
			var v := (y + 0.5 - c.y) / high
			if u * u + v * v <= 1.0:
				dot(x, y, tones[2] if v > 0.42 else tones[1] if v < -0.45 else tones[0])
	details(index, c, long, high, tones)
	# Side fin, gill, eye and mouth.
	box(int(c.x) - 1, int(c.y) + 1, 3, 2, tones[3])
	var eye := Vector2i(int(c.x + long * 0.55), int(c.y) - 2)
	box(eye.x, eye.y, 2, 2, WHITE)
	dot(eye.x + 1, eye.y + 1, INK)
	dot(eye.x + 1, eye.y, INK)


func details(index: int, c: Vector2, long: float, high: float, tones: Array[Color]) -> void:
	var x := int(c.x)
	var y := int(c.y)
	match index:
		1:
			for p: Vector2i in [Vector2i(-6, -2), Vector2i(-3, -3), Vector2i(0, -2), Vector2i(-4, 0), Vector2i(3, -3), Vector2i(1, 0)]:
				dot(x + p.x, y + p.y, Color("c8403a"))
		2:
			for i in 4:
				for j in 3:
					dot(x - 5 + i * 3 + j % 2, y - 3 + j * 2, tones[1])
		3:
			# Whiskers.
			for i in 4:
				dot(x + int(long) - 1 - i, y + 3 + i, INK)
				dot(x + int(long) - 4 - i, y + 4 + i, INK)
		4:
			for p: Vector2i in [Vector2i(-5, -1), Vector2i(-1, -3), Vector2i(2, 0)]:
				box(x + p.x - 1, y + p.y, 3, 1, WHITE)
				box(x + p.x, y + p.y - 1, 1, 3, WHITE)
				dot(x + p.x, y + p.y, Color("ffd35a"))
		5:
			for i in 3:
				shape([Vector2(x - 6 + i * 4, y - high + 1.5), Vector2(x - 5 + i * 4, y - high - 4 + i), Vector2(x - 3 + i * 4, y - high + 1.5)], Color("d4f4ff"))
			box(x - 4, y - 2, 4, 1, WHITE)
		6:
			for i in 5:
				box(x - 9 + i * 3, y - 3, 1, 4, tones[1])
			box(x + 10, y + 1, 4, 1, tones[0])
			box(x + 10, y + 2, 3, 1, INK)
		7:
			# Helmet with a plume, and rivets.
			box(x + 3, y - 5, 1, 10, tones[1])
			box(x + 4, y - 3, 6, 1, INK)
			for i in 6:
				box(x + 2 - i, y - 7 - (1 if i in [1, 2, 3] else 0), 1, 3, tones[3])
			for i in 3:
				dot(x - 6 + i * 3, y, tones[2])
		8:
			for i in 10:
				var way := Vector2.from_angle(i * TAU / 10.0 + 0.3)
				for r in 3:
					var p := c + way * Vector2(long + r, high + r)
					if p.x > c.x - long * 0.7:
						dot(int(p.x), int(p.y), tones[3])
			box(x - 3, y - 1, 3, 3, tones[3])
			dot(x - 2, y, tones[2])
		9:
			box(x - 8, y, 13, 1, Color("6ff5e8"))
			box(x - 6, y - 3, 8, 1, Color("ff5ad8"))
			dot(x + 5, y - 1, Color("6ff5e8"))


func wooden_rod() -> void:
	for i in 23:
		box(4 + i, 27 - i, 2, 2, Color("b5854f") if i % 6 else Color("7a5034"))
	box(3, 25, 5, 4, Color("7a5034"))
	box(9, 21, 4, 4, Color("ffd35a"))
	box(26, 6, 1, 13, Color("f3e3c0"))
	box(25, 18, 3, 2, Color("f0544c"))
	box(25, 20, 3, 2, WHITE)


func reed_net() -> void:
	for i in 12:
		box(4 + i, 28 - i, 2, 2, Color("9a6a3c"))
	for y in 32:
		for x in 32:
			var d := Vector2(x + 0.5, y + 0.5).distance_to(Vector2(19.5, 12.5))
			if d <= 9.5:
				var cord := (x + y) % 4 == 0 or posmod(x - y, 4) == 0
				dot(x, y, Color("d8b070") if d > 7.6 else Color("f0d898") if cord else Color("6a5040"))
	box(12, 18, 3, 3, Color("d8404a"))


func laser_rod() -> void:
	for i in 21:
		box(5 + i, 26 - i, 2, 2, Color("c3cede") if i % 5 else Color("4df0ff"))
	box(3, 24, 6, 5, Color("5a6488"))
	box(5, 25, 2, 2, Color("ff5ad8"))
	for i in 12:
		dot(26, 7 + i, Color("4df0ff"))
	box(24, 19, 5, 5, Color("4df0ff"))
	box(25, 20, 3, 3, WHITE)


func cork() -> void:
	box(4, 2, 4, 1, Color("f0544c"))
	box(3, 3, 6, 3, Color("f0544c"))
	box(3, 6, 6, 2, WHITE)
	box(4, 8, 4, 1, Color("c3cede"))
	dot(4, 3, Color("ffc0b0"))


func spark() -> void:
	for y in 12:
		for x in 12:
			var d := absf(x - 5.5) + absf(y - 5.5)
			if d <= 5.0:
				dot(x, y, WHITE if d <= 2.0 else Color("4df0ff"))


func shadow(beat: int) -> void:
	for y in 12:
		for x in 24:
			var u := (x + 0.5 - 14.5) / 8.5
			var v := (y + 0.5 - 6.0) / 3.6
			if u * u + v * v <= 1.0:
				dot(x, y, Color.WHITE)
	var sway := 2.0 if beat == 1 else -1.0
	shape([Vector2(8, 6), Vector2(0.5, 1.5 + sway), Vector2(2.5, 6 + sway * 0.6), Vector2(0.5, 9.5 + sway)], Color.WHITE)
	shape([Vector2(12, 3), Vector2(9, 0.5), Vector2(16, 3)], Color.WHITE)
	shape([Vector2(12, 9), Vector2(9, 11.5), Vector2(16, 9)], Color.WHITE)


func net() -> void:
	for y in 56:
		for x in 56:
			var d := Vector2(x + 0.5, y + 0.5).distance_to(Vector2(28, 28))
			if d > 27.5:
				continue
			if d > 25.0:
				dot(x, y, Color("9a6a3c") if (x + y) % 5 else Color("d8404a"))
			elif posmod(x + y, 7) == 0 or posmod(x - y, 7) == 0:
				dot(x, y, Color("f0d898"))


func target() -> void:
	for y in 24:
		for x in 24:
			var p := Vector2(x + 0.5 - 12, y + 0.5 - 12)
			if p.length() <= 11.5 and p.length() > 9.0 and posmod(int(rad_to_deg(p.angle())), 60) < 38:
				dot(x, y, Color("fff3c0"))
	box(11, 11, 2, 2, Color("fff3c0"))


func hole() -> void:
	for y in 24:
		for x in 24:
			var p := Vector2(x + 0.5 - 12, y + 0.5 - 12)
			var edge := 9.6 + sin(p.angle() * 5.0) * 1.1
			if p.length() <= edge + 1.6:
				dot(x, y, Color("1f4a6c") if p.length() <= edge - 1.0 else Color("f4fcff"))


func outline() -> void:
	var before := image.duplicate() as Image
	var area := Rect2i(Vector2i.ZERO, image.get_size())
	for y in area.size.y:
		for x in area.size.x:
			if before.get_pixel(x, y).a > 0.0:
				continue
			for way: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var near := Vector2i(x, y) + way
				if area.has_point(near) and before.get_pixelv(near).a > 0.0:
					image.set_pixel(x, y, INK)
					break
