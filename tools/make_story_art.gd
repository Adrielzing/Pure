extends SceneTree
## Draws what the scenes of the story need: the ball, turning in four frames, the marks on the ground, and the carp
## seen up close under the water and hanging from the line.
## godot --headless --path . -s tools/make_story_art.gd

const SIDE := 10
const LEATHER := [Color("f0d098"), Color("c8683c")]


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://art/story"))
	ball()
	disc("shade", 14, 0.0, Color(0.09, 0.05, 0.16, 0.45))
	disc("ring", 24, 9.6, Color.WHITE)
	disc("dot", 5, 0.0, Color("fff0b8"))
	big_fish()
	hooked_fish()
	hook()
	reef()
	apples()
	pieces_of_things()
	gifts()
	quit()


func ball() -> void:
	var image := Image.create(SIDE * 4, SIDE, false, Image.FORMAT_RGBA8)
	for frame in 4:
		for y in SIDE:
			for x in SIDE:
				var away := Vector2(x + 0.5, y + 0.5) - Vector2.ONE * SIDE * 0.5
				if away.length() > 4.8:
					continue
				var color := Color("2a1534")
				if away.length() < 3.9:
					var turn := fposmod(away.angle() - frame * TAU / 8.0, TAU)
					color = LEATHER[int(turn / (TAU / 4.0)) % 2]
					color = color.lerp(Color("4a2040"), clampf((away.x + away.y) * 0.075, 0.0, 0.5)).lerp(Color("fff4d0"), clampf(-(away.x + away.y) * 0.07, 0.0, 0.4))
				image.set_pixel(frame * SIDE + x, y, color)
	image.save_png("res://art/story/ball.png")


func disc(id: String, side: int, hollow: float, color: Color) -> void:
	var image := Image.create(side, side, false, Image.FORMAT_RGBA8)
	for y in side:
		for x in side:
			var away := (Vector2(x + 0.5, y + 0.5) - Vector2.ONE * side * 0.5).length()
			if away <= side * 0.5 - 0.3 and away >= hollow:
				image.set_pixel(x, y, color)
	image.save_png("res://art/story/%s.png" % id)


const INK := Color("2a1534")
const BIG := Vector2i(100, 68)
const SMALL := Vector2i(38, 26)
const BENDS := 5
## The carp is drawn once, in the measures of BIG, and seen at two sizes. It looks to the right.
const BACK := [Vector2(20, 31), Vector2(32, 25), Vector2(46, 17), Vector2(60, 14), Vector2(74, 17), Vector2(86, 25), Vector2(93, 33)]
const BELLY := [Vector2(20, 39), Vector2(32, 44), Vector2(46, 51), Vector2(60, 53), Vector2(74, 50), Vector2(86, 43), Vector2(93, 36)]
const TAIL := [Vector2(23, 31), Vector2(14, 22), Vector2(5, 11), Vector2(2, 10), Vector2(3, 20), Vector2(9, 32), Vector2(10, 36), Vector2(7, 44), Vector2(2, 57), Vector2(5, 58), Vector2(15, 49), Vector2(23, 39)]
const SAIL := [Vector2(36, 24), Vector2(31, 13), Vector2(34, 8), Vector2(44, 3), Vector2(55, 3), Vector2(64, 8), Vector2(69, 16)]
const KEEL := [Vector2(40, 46), Vector2(33, 56), Vector2(35, 62), Vector2(41, 60), Vector2(50, 51)]
const FRONT := [Vector2(58, 50), Vector2(54, 60), Vector2(57, 63), Vector2(63, 59), Vector2(68, 50)]
## From the back to the belly, as if the light fell from the surface.
const GOLD := ["a83c2c", "d45a2a", "f07c2e", "ff9d38", "ffba4e", "ffd57a", "ffecb4", "fff8dc"]
const SILK := ["b8323c", "e0503c", "f77c4c", "ffa868", "ffd09a"]
const DITHER := [0.0, 0.5, 0.125, 0.625, 0.75, 0.25, 0.875, 0.375, 0.1875, 0.6875, 0.0625, 0.5625, 0.9375, 0.4375, 0.8125, 0.3125]


## The body, and apart the fin of the side, that Pond moves on its own. The eye is also drawn there, so that it can look.
func big_fish() -> void:
	var image := Image.create(BIG.x * 2, BIG.y, false, Image.FORMAT_RGBA8)
	for open in 2:
		var cell := draw_carp(BIG, open == 1)
		image.blit_rect(cell, Rect2i(Vector2i.ZERO, BIG), Vector2i(BIG.x * open, 0))
	image.save_png("res://art/story/carp.png")
	var side := Image.create(22, 18, false, Image.FORMAT_RGBA8)
	var shape := PackedVector2Array([Vector2(20, 3), Vector2(13, 2), Vector2(4, 7), Vector2(2, 13), Vector2(6, 15), Vector2(13, 13), Vector2(20, 8)])
	for y in 18:
		for x in 22:
			if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), shape):
				side.set_pixel(x, y, silk(Vector2(x, y), Vector2(20, 5), 19.0, x, y))
	outline(side)
	side.save_png("res://art/story/carp_fin.png")


func draw_carp(size: Vector2i, open: bool) -> Image:
	var cell := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	for y in size.y:
		for x in size.x:
			var color := carp(Vector2((x + 0.5) * BIG.x / size.x, (y + 0.5) * BIG.y / size.y), x, y, open, size == BIG)
			if color.a > 0.0:
				cell.set_pixel(x, y, color)
	outline(cell)
	return cell


## Height of a profile at that x, on a smooth curve through its points.
func edge(points: Array, x: float) -> float:
	for i in points.size() - 1:
		if x <= points[i + 1].x:
			var before: Vector2 = points[maxi(i - 1, 0)]
			var after: Vector2 = points[mini(i + 2, points.size() - 1)]
			return cubic_interpolate(points[i].y, points[i + 1].y, before.y, after.y, (x - points[i].x) / (points[i + 1].x - points[i].x))
	return points[-1].y


func step_of(ramp: Array, value: float, x: int, y: int) -> Color:
	var place := clampf(value, 0.0, 1.0) * (ramp.size() - 1)
	return Color(ramp[mini(int(place + DITHER[posmod(y, 4) * 4 + posmod(x, 4)] * 0.7), ramp.size() - 1)])


func carp(at: Vector2, x: int, y: int, open: bool, fine: bool) -> Color:
	if at.x >= 20.0 and at.x <= 93.0:
		var up := edge(BACK, at.x)
		var down := edge(BELLY, at.x)
		if at.y >= up and at.y <= down:
			if open and at.x > 85.0 and absf(at.y - 34.5) < (at.x - 84.0) * 0.6:
				return Color("7a2440") if at.x < 90.0 else Color.TRANSPARENT
			return skin(at, (at.y - up) / (down - up), x, y, fine)
	for fin: Array in [[TAIL, Vector2(26, 35), 34.0], [SAIL, Vector2(56, 26), 34.0], [KEEL, Vector2(48, 44), 23.0], [FRONT, Vector2(66, 46), 21.0]]:
		if Geometry2D.is_point_in_polygon(at, PackedVector2Array(fin[0])):
			return silk(at, fin[1], fin[2], x, y)
	return Color.TRANSPARENT


## Thin fins: dark at the root, almost clear at the edge, with rays that open like a fan.
func silk(at: Vector2, root_at: Vector2, reach: float, x: int, y: int) -> Color:
	var away := at - root_at
	var far := away.length() / reach
	var ray := 0.14 if fposmod(away.angle() * 9.0, 1.0) < 0.38 else 0.0
	return step_of(SILK, far * 1.05 - ray - 0.1, x, y)


func skin(at: Vector2, deep: float, x: int, y: int, fine: bool) -> Color:
	var light := 0.12 + deep * 0.8
	# The shine of the water along the shoulder, and a soft shadow under it all.
	light += 0.16 * exp(-pow((deep - 0.3) / 0.09, 2.0)) * smoothstep(24.0, 50.0, at.x)
	light -= 0.2 * smoothstep(0.88, 1.0, deep)
	light -= 0.12 * smoothstep(40.0, 20.0, at.x)
	if fine:
		if (at - Vector2(75, 41)).length() < 3.4:
			return Color("ff9a86") if posmod(x + y, 2) else Color("ffb49a")
		var gill := (at - Vector2(63, 32)).length()
		if gill > 10.2 and gill < 11.6 and at.x > 66.0 and deep > 0.2 and deep < 0.86:
			return Color("d8642e")
		if gill >= 11.6 and gill < 12.8 and at.x > 66.0 and deep > 0.2 and deep < 0.86:
			light += 0.12
		if at.x < 70.0 and gill > 0.0 and deep > 0.1 and deep < 0.8 and gill < 70.0 and at.x < 66.0 + absf(at.y - 32.0) * 0.12:
			var line := int(floorf(at.y / 5.0))
			var spot := Vector2(fposmod(at.x + (3.0 if line % 2 else 0.0), 6.0) - 1.0, fposmod(at.y, 5.0) - 2.5)
			var ring := spot.length()
			if ring > 2.5 and ring < 3.5 and spot.x < 0.6:
				light -= 0.15
			elif ring < 1.3:
				light += 0.07
		if at.y > 37.0 and at.y < 39.6 and at.x > 85.0 - (at.y - 37.0) * 0.4 and at.x < 91.0 and absf(at.y - (39.0 - (at.x - 85.0) * 0.32)) < 0.6:
			return Color("a83c2c")
	elif (at - Vector2(79, 28)).length() < 5.6:
		return Color.WHITE if at.x < 77.0 or (at.x > 79.0 and at.x < 82.0 and at.y < 26.5) else INK
	# Two warm patches on the back, like those of the carps in the gardens.
	for patch: Vector3 in [Vector3(44, 21, 9), Vector3(68, 17, 7)]:
		light -= 0.2 * smoothstep(1.15, 0.5, ((at - Vector2(patch.x, patch.y)) * Vector2(1.0, 0.9)).length() / patch.z)
	return step_of(GOLD, light, x, y)


func outline(cell: Image) -> void:
	var before: Image = cell.duplicate()
	for y in cell.get_height():
		for x in cell.get_width():
			if before.get_pixel(x, y).a > 0.0:
				continue
			for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var side := Vector2i(x, y) + step
				if Rect2i(Vector2i.ZERO, cell.get_size()).has_point(side) and before.get_pixelv(side).a > 0.0:
					cell.set_pixel(x, y, INK)


## The same one, small, bent to one side and to the other.
func hooked_fish() -> void:
	var small := draw_carp(SMALL, false)
	var image := Image.create(SMALL.x * BENDS, SMALL.y + 14, false, Image.FORMAT_RGBA8)
	for i in BENDS:
		var bend := (i - BENDS / 2) / float(BENDS / 2)
		for x in SMALL.x:
			var drop := roundi(bend * 7.0 * pow(maxf(31 - x, 0) / 30.0, 2.0))
			for y in SMALL.y:
				if small.get_pixel(x, y).a > 0.5:
					image.set_pixel(i * SMALL.x + x, y + 7 + drop, small.get_pixel(x, y))
	image.save_png("res://art/story/hooked.png")


func hook() -> void:
	const ROWS := [
		"....###.......", "....#.#.......", "....###.......", ".....#........", ".....#........", ".....#........", ".....#........",
		".....#.....#..", ".wwW.#....##..", "wwwwW#...###..", "ww.wwwW....#..", "wW..wwwW...#..", "wW...wwwW.##..", ".....#wwwWw...", "......#wwwwW..", "........wW....",
	]
	const TONES := {"#": Color("dfe6f4"), "w": Color("e87890"), "W": Color("b04868")}
	var image := Image.create(14, ROWS.size(), false, Image.FORMAT_RGBA8)
	for y in ROWS.size():
		for x in 14:
			if TONES.has(ROWS[y][x]):
				image.set_pixel(x, y, TONES[ROWS[y][x]])
	outline(image)
	image.save_png("res://art/story/hook.png")


# The bottom of the sea


const CORALS := [["7a2450", "b83a68", "e85c80", "ff94a0"], ["7a3420", "c05a2c", "f08a3c", "ffc070"], ["3c2a78", "6644b0", "9470dc", "c8a8ff"]]
const STONE := ["1e2c50", "2c4468", "406484", "5c88a0", "86b0b8"]


func reef() -> void:
	seed(7)
	for i in CORALS.size():
		var tree := Image.create(46, 48, false, Image.FORMAT_RGBA8)
		branch(tree, Vector2(23, 47), -PI * 0.5, 13.0, 4.6, CORALS[i])
		outline(tree)
		tree.save_png("res://art/story/coral_%d.png" % i)
	dome("coral_dome", Vector2i(40, 22), ["2a6458", "3c9478", "66c492", "a8ecb0"], true)
	dome("rock_0", Vector2i(74, 36), STONE, false)
	dome("rock_1", Vector2i(44, 22), STONE, false)
	tubes()
	star()


func branch(image: Image, from: Vector2, angle: float, length: float, thick: float, ramp: Array) -> void:
	var to := from + Vector2.from_angle(angle) * length
	for i in int(length * 2.0) + 1:
		var spot := from.lerp(to, i / (length * 2.0))
		var wide := thick * (1.0 - 0.25 * i / (length * 2.0))
		for x in range(-3, 4):
			for y in range(-3, 4):
				if Vector2(x, y).length() <= wide * 0.5:
					var light := 0.55 - (x + y) / maxf(wide, 1.0) * 0.5 + (47.0 - spot.y) / 47.0 * 0.25
					stain(image, Vector2i(spot) + Vector2i(x, y), Color(ramp[clampi(int(light * ramp.size()), 0, ramp.size() - 1)]))
	if thick < 1.7:
		stain(image, Vector2i(to), Color(ramp[-1]))
		return
	for side: float in [-1.0, 1.0]:
		branch(image, to, angle + side * randf_range(0.3, 0.62), length * randf_range(0.7, 0.86), thick * 0.72, ramp)


func stain(image: Image, at: Vector2i, color: Color) -> void:
	if Rect2i(Vector2i.ONE, image.get_size() - Vector2i(2, 1)).has_point(at):
		image.set_pixelv(at, color)


func dome(id: String, size: Vector2i, ramp: Array, folds: bool) -> void:
	var image := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	for y in size.y:
		for x in size.x:
			var at := Vector2((x + 0.5) / size.x * 2.0 - 1.0, 1.0 - (y + 0.5) / size.y)
			var bump := 0.0 if folds else 0.09 * sin(at.x * 9.0) + 0.06 * sin(at.x * 17.0 + 1.0)
			var high := sqrt(maxf(0.94 - at.x * at.x, 0.0)) * 0.94 + bump
			if at.y > high:
				continue
			var light := 0.75 * at.y / maxf(high, 0.1) - at.x * 0.28 + 0.12
			if folds and sin(x * 1.1 + sin(y * 0.9) * 2.2) > 0.35:
				light -= 0.22
			elif not folds and posmod(x * 7 + y * 13, 23) == 0:
				light -= 0.2
			image.set_pixel(x, y, step_of(ramp, light, x, y))
	outline(image)
	image.save_png("res://art/story/%s.png" % id)


func tubes() -> void:
	var image := Image.create(30, 38, false, Image.FORMAT_RGBA8)
	var ramp := ["7c3a4c", "c8683c", "f2a03c", "ffd47c"]
	for tube: Array in [[3, 7, 18], [11, 8, 34], [20, 7, 25]]:
		for y in tube[2]:
			for x in tube[1]:
				var light: float = 0.85 - float(x) / tube[1] * 0.8
				var color := step_of(ramp, light, x, y)
				var rim := absf(x - (tube[1] - 1) * 0.5) - 1.5
				if y > tube[2] - 1 - rim:
					continue
				if y >= tube[2] - 3 and x > 1 and x < tube[1] - 2:
					color = Color("5c2a1c")
				image.set_pixel(tube[0] + x, 37 - y, color)
	outline(image)
	image.save_png("res://art/story/coral_tubes.png")


func star() -> void:
	var image := Image.create(15, 13, false, Image.FORMAT_RGBA8)
	for y in 13:
		for x in 15:
			var away := Vector2(x + 0.5 - 7.5, (y + 0.5 - 6.8) * 1.15)
			if away.length() < 3.0 + 3.6 * pow(maxf(cos((away.angle() + PI * 0.5) * 5.0), 0.0), 0.8):
				image.set_pixel(x, y, Color("ffb06a") if away.length() < 2.2 or away.x < -0.5 and posmod(x + y, 2) == 0 else Color("f0703c"))
	outline(image)
	image.save_png("res://art/story/star.png")


const RED := ["6e1c34", "a02438", "d23a3c", "ee6248", "ffa070"]
const WET := ["1f4f86", "2f7fb8", "4fb2dc", "8fdcf0", "e6fbff"]


## The apple in the hand, whole and as water, the one seen in the mind, and the tree with its fruit.
func apples() -> void:
	apple("apple", Vector2i(12, 13), RED)
	apple("apple_water", Vector2i(12, 13), WET)
	apple("apple_big", Vector2i(34, 37), RED)
	var tree := Image.load_from_file(ProjectSettings.globalize_path("res://art/props/tree_green.png"))
	tree.convert(Image.FORMAT_RGBA8)
	var fruit := Image.load_from_file(ProjectSettings.globalize_path("res://art/story/apple.png"))
	fruit.resize(9, 10, Image.INTERPOLATE_NEAREST)
	for spot: Vector2 in [Vector2(0.24, 0.3), Vector2(0.42, 0.16), Vector2(0.62, 0.24), Vector2(0.5, 0.36), Vector2(0.76, 0.38), Vector2(0.33, 0.46), Vector2(0.64, 0.5)]:
		var at := Vector2i(spot * Vector2(tree.get_size()))
		if tree.get_pixelv(at).a > 0.5:
			tree.blend_rect(fruit, Rect2i(Vector2i.ZERO, fruit.get_size()), at - Vector2i(4, 5))
	tree.save_png("res://art/story/apple_tree.png")


func apple(id: String, size: Vector2i, ramp: Array) -> void:
	var image := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	var unit := size.x / 12.0
	for y in size.y:
		for x in size.x:
			var at := Vector2(x + 0.5, y + 0.5) / unit
			var side := absf(at.x - 6.0)
			# Two round halves that meet in a dip above and below.
			var half := Vector2((side - 2.0) / 2.9, (at.y - 7.6) / 4.3).length()
			if half < 1.0 or (side < 2.0 and at.y > 4.4 and at.y < 11.2):
				var light := clampf(0.72 - (at.x - 4.0) * 0.075 - (at.y - 5.5) * 0.085, 0.0, 0.99)
				if Vector2(at.x - 3.7, at.y - 5.9).length() < 0.95:
					light = 0.99
				image.set_pixel(x, y, step_of(ramp, light, x, y))
			elif absf(at.x - 6.0 - (4.0 - at.y) * 0.25) < 0.55 and at.y > 1.2 and at.y <= 4.6:
				image.set_pixel(x, y, Color("6a3c28") if ramp == RED else Color(WET[1]))
			elif Vector2((at.x - 8.4) / 1.9, (at.y - 2.2) / 1.0).length() < 1.0:
				image.set_pixel(x, y, Color("74b43c") if ramp == RED else Color(WET[3]))
	outline(image)
	image.save_png("res://art/story/%s.png" % id)


## What anything is made of, as he sees it: color, shape, size and matter, that may also be water.
func pieces_of_things() -> void:
	var side := 22
	var sheet := Image.create(side * 5, side, false, Image.FORMAT_RGBA8)
	for kind in 5:
		var cell := Image.create(side, side, false, Image.FORMAT_RGBA8)
		for y in side:
			for x in side:
				var color := piece_of(kind, Vector2(x + 0.5, y + 0.5) - Vector2.ONE * side * 0.5, x, y)
				if color.a > 0.0:
					cell.set_pixel(x, y, color)
		outline(cell)
		sheet.blit_rect(cell, Rect2i(0, 0, side, side), Vector2i(kind * side, 0))
	sheet.save_png("res://art/story/pieces.png")


func piece_of(kind: int, at: Vector2, x: int, y: int) -> Color:
	var none := Color.TRANSPARENT
	match kind:
		0:
			for spot: Array in [[Vector2(0, -4), RED], [Vector2(-4.5, 3.5), ["8a5a1c", "c8882c", "f0b83c", "ffe07a"]], [Vector2(4.5, 3.5), ["28603c", "3f8a44", "74b43c", "b8dc6c"]]]:
				var away: Vector2 = at - spot[0]
				if away.length() < 4.4:
					return step_of(spot[1], clampf(0.6 - (away.x + away.y) * 0.08, 0.0, 0.99), x, y)
			return none
		1:
			var far := at.length()
			if far < 8.6 and far > 6.4:
				return Color("8ffff2")
			return Color("3fd8dc") if (absf(at.x) < 0.6 or absf(at.y) < 0.6) and far < 6.4 and int(far) % 3 != 2 else none
		2:
			var along := at.x + at.y
			var across := absf(at.x - at.y)
			if absf(along) < 11.0 and across < 1.6:
				return Color("ffd76a")
			return Color("ffd76a") if absf(along) > 6.5 and absf(along) < 15.0 and across < (15.0 - absf(along)) * 0.9 else none
		3:
			# Half an apple, cut open.
			var far := at.length()
			if far < 8.8:
				if far > 7.3:
					return Color(RED[2])
				if absf(absf(at.x) - 1.8) < 0.9 and absf(at.y - 0.5) < 1.6:
					return Color("6a3c28")
				return Color("f0d490") if Vector2(at.x / 3.6, (at.y - 0.5) / 4.4).length() < 1.0 else Color("fff3cc")
			return none
	var wide := 6.4 if at.y > 1.5 else maxf(6.4 * (at.y + 9.5) / 11.0, 0.0)
	if (at.y > 1.5 and Vector2(at.x, at.y - 2.0).length() < 6.6) or (at.y <= 1.5 and at.y > -9.5 and absf(at.x) < wide):
		return step_of(WET, clampf(0.6 - at.x * 0.06 - at.y * 0.05, 0.0, 0.99), x, y)
	return none


const RELICS := "res://art/relics/relics.png"


## The drawings of the books of the valley, in the order of Gifts.ICONS: most are the very things of the game.
func gifts() -> void:
	var sheet := Image.create(32 * 13, 32, false, Image.FORMAT_RGBA8)
	var cells: Array[Image] = [
		cut("res://art/relics/time_eye.png", Rect2i(132, 0, 44, 30), Vector2i(32, 22)), cut("res://art/relics/time_eye.png", Rect2i(0, 0, 44, 30), Vector2i(32, 22)),
		cut("res://art/magnet/magnet.png", Rect2i(64, 0, 32, 32), Vector2i(32, 32)), cut("res://art/energy/energy.png", Rect2i(0, 0, 32, 32), Vector2i(32, 32)),
		cut("res://art/inventory/glove.png", Rect2i(0, 0, 32, 32), Vector2i(32, 32)), cut("res://art/story/apple_tree.png", Rect2i(), Vector2i(26, 31)),
		cut("res://art/story/apple.png", Rect2i(), Vector2i(24, 26)), cut(RELICS, Rect2i(0, 0, 48, 48), Vector2i(34, 34)), cut(RELICS, Rect2i(96, 0, 48, 48), Vector2i(34, 34)),
		drawn(bread), drawn(soup), drawn(ice_cube),
		cut("res://art/magnet/magnet.png", Rect2i(96, 0, 32, 32), Vector2i(32, 32))]
	for i in cells.size():
		var cell := cells[i]
		var from := Vector2i(maxi(cell.get_width() - 32, 0), maxi(cell.get_height() - 32, 0)) / 2
		var size := Vector2i(mini(cell.get_width(), 32), mini(cell.get_height(), 32))
		sheet.blit_rect(cell, Rect2i(from, size), Vector2i(i * 32, 0) + (Vector2i(32, 32) - size) / 2)
	sheet.save_png("res://art/story/gifts.png")


func cut(path: String, area: Rect2i, size: Vector2i) -> Image:
	var image := Image.load_from_file(ProjectSettings.globalize_path(path))
	image.convert(Image.FORMAT_RGBA8)
	if area.size != Vector2i.ZERO:
		image = image.get_region(area)
	image.resize(size.x, size.y, Image.INTERPOLATE_NEAREST)
	return image


func drawn(paint: Callable) -> Image:
	var image := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	for y in 32:
		for x in 32:
			var color: Color = paint.call(Vector2(x - 15.5, y - 15.5), x, y)
			if color.a > 0.0:
				image.set_pixel(x, y, color)
	outline(image)
	return image


func bread(at: Vector2, x: int, y: int) -> Color:
	if Vector2(at.x / 12.0, at.y / 7.0).length() > 1.0:
		return Color.TRANSPARENT
	if absf(fposmod(at.x + at.y * 0.6, 7.0) - 3.5) < 0.8 and at.y < 1.0:
		return Color("ffe6a8")
	return step_of(["8a4a24", "b86c30", "dc9444", "f0b860"], 0.55 - at.y * 0.06 - at.x * 0.012, x, y)


func soup(at: Vector2, x: int, y: int) -> Color:
	if Vector2(at.x / 12.0, (at.y + 1.0) / 3.6).length() < 1.0:
		return Color("e8a040") if Vector2(at.x / 10.0, (at.y + 1.0) / 2.4).length() < 1.0 else Color("f0dcb8")
	if at.y > -1.0 and Vector2(at.x / 12.0, (at.y + 1.0) / 10.0).length() < 1.0:
		return step_of(["6a3c50", "a05868", "c87c74", "e8a48c"], 0.6 - at.x * 0.03 - at.y * 0.04, x, y)
	if at.y < -5.0 and at.y > -12.0 and absf(absf(at.x) - 3.5 + sin(at.y * 1.1)) < 0.8:
		return Color("f4ecdc")
	return Color.TRANSPARENT


func ice_cube(at: Vector2, x: int, y: int) -> Color:
	if absf(at.x) > 9.0 or absf(at.y) > 9.0:
		return Color.TRANSPARENT
	if absf(at.x + at.y + 6.0) < 1.6:
		return Color("ffffff")
	return step_of(["5fa3cf", "93cfeb", "c4ecfb", "f4fdff"], 0.6 - (at.x + at.y) * 0.03, x, y)
