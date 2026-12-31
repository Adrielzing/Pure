extends SceneTree
## The magnet of a time without horseshoe magnets: a lodestone set in gold, and the steel gauntlet that carries it.
## Also puts the same stone on the shield of the guardian, over the horseshoe of older sheets.
## godot --headless --path . --script tools/make_lodestone_art.gd, then --import.

const INK := Color("1c1430")
const GOLD := [Color("ffd35a"), Color("d8952c"), Color("fff0b0")]
const STEEL := [Color("c3cede"), Color("8a97b2"), Color("eef3fa")]
const ROCK := [Color("8a849c"), Color("625c78"), Color("b4aec2")]
## Body, shade and shine of each pole: the one that pulls and the one that pushes.
const POLES := [[Color("f0544c"), Color("b8343c"), Color("ffc0b0")], [Color("4a8cf0"), Color("2f62bc"), Color("c4e2ff")]]
const TINTS := [["c8923c", "ffe08a", "fff8d8"], ["c81e2c", "ff5a50", "ffd8c0"], ["2456d0", "5aa0ff", "dcf0ff"]]
const SETTING := Color("2a3052")
const EMBLEM := ["...k...", "..k3k..", ".k332k.", "k33222k", "k32222k", "k22221k", ".k221k.", "..k1k..", "...k..."]

var image: Image


func _initialize() -> void:
	var sheet := Image.create_empty(128, 32, false, Image.FORMAT_RGBA8)
	for i in 4:
		image = Image.create_empty(32, 32, false, Image.FORMAT_RGBA8)
		if i < 2:
			gauntlet(POLES[i])
		else:
			lodestone(POLES[i - 2])
		outline()
		sheet.blit_rect(image, Rect2i(0, 0, 32, 32), Vector2i(i * 32, 0))
	sheet.save_png("res://art/magnet/magnet.png")
	for id: String in ["guardian", "guardian_shield"]:
		var path := ProjectSettings.globalize_path("res://art/combat/%s.png" % id)
		image = Image.load_from_file(path)
		image.convert(Image.FORMAT_RGBA8)
		var count := emblems()
		if count > 0:
			image.save_png(path)
		print(id, ": ", count, " emblems")
	quit()


func box(x1: int, y1: int, x2: int, y2: int, color: Color) -> void:
	image.fill_rect(Rect2i(x1, y1, x2 - x1 + 1, y2 - y1 + 1), color)


func shape(points: PackedVector2Array, color: Color) -> void:
	for y in 32:
		for x in 32:
			if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), points):
				image.set_pixel(x, y, color)


func gem(cx: float, cy: float, wide: float, high: float, pole: Array) -> void:
	for y in 32:
		for x in 32:
			var u := (x + 0.5 - cx) / wide
			var v := (y + 0.5 - cy) / high
			var d := absf(u) + absf(v)
			if d <= 1.0:
				image.set_pixel(x, y, pole[1] if u + v > 0.45 else pole[2] if u + v < -0.45 and d < 0.85 else pole[0])


func lodestone(pole: Array) -> void:
	# Ring of the pendant.
	box(13, 1, 18, 6, GOLD[0])
	box(15, 3, 16, 4, Color.TRANSPARENT)
	box(18, 2, 18, 6, GOLD[1])
	for corner: Vector2i in [Vector2i(13, 1), Vector2i(18, 1)]:
		image.set_pixelv(corner, Color.TRANSPARENT)
	# Rough stone: whole, lit side and dark side.
	shape([Vector2(9, 8), Vector2(22, 7), Vector2(28, 14), Vector2(27, 23), Vector2(20, 30), Vector2(10, 29), Vector2(4, 22), Vector2(5, 13)], ROCK[0])
	shape([Vector2(9, 8), Vector2(18, 7.4), Vector2(11, 15), Vector2(4.6, 18), Vector2(5, 13)], ROCK[2])
	shape([Vector2(28, 14), Vector2(27, 23), Vector2(20, 30), Vector2(12, 29.4), Vector2(20, 23)], ROCK[1])
	# Gold cap and claws that hold it.
	box(11, 6, 20, 8, GOLD[0])
	box(11, 6, 17, 6, GOLD[2])
	box(18, 7, 20, 8, GOLD[1])
	box(4, 17, 8, 19, GOLD[0])
	box(23, 17, 27, 19, GOLD[1])
	box(14, 26, 17, 29, GOLD[1])
	# The heart of the stone shows the pole.
	gem(16, 18, 9.2, 9.6, [INK, INK, INK])
	gem(16, 18, 7.4, 7.8, pole)


func gauntlet(pole: Array) -> void:
	for i in 4:
		var x := 10 + i * 4
		var top: int = [7, 4, 4, 7][i]
		box(x, top, x + 2, 14, STEEL[0])
		box(x, top, x + 2, top, STEEL[2])
		box(x + 2, top + 1, x + 2, 14, STEEL[1])
		box(x, top + 4, x + 2, top + 4, STEEL[1])
	box(10, 13, 24, 22, STEEL[0])
	box(22, 13, 24, 22, STEEL[1])
	box(6, 13, 9, 15, STEEL[0])
	box(7, 15, 9, 18, STEEL[0])
	box(6, 13, 9, 13, STEEL[2])
	box(11, 21, 23, 22, STEEL[1])
	# Flared cuff with a gold hem.
	box(10, 23, 24, 25, STEEL[0])
	box(21, 23, 24, 25, STEEL[1])
	box(9, 26, 25, 27, GOLD[0])
	box(21, 26, 25, 27, GOLD[1])
	gem(16, 18, 6.2, 6.2, [INK, INK, INK])
	gem(16, 18, 4.7, 4.7, pole)


func outline() -> void:
	var before := image.duplicate() as Image
	for y in 32:
		for x in 32:
			if before.get_pixel(x, y).a > 0.0:
				continue
			for way: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var near := Vector2i(x, y) + way
				if Rect2i(0, 0, 32, 32).has_point(near) and before.get_pixelv(near).a > 0.0:
					image.set_pixel(x, y, INK)
					break


## Every pixel of the old horseshoe around the middle of the shield, with its tone.
func horseshoe() -> Dictionary:
	var marks := {}
	for y in range(-5, 2):
		for x: int in [-3, -2, 2, 3]:
			marks[Vector2i(x, y)] = 2 if y < -3 else 1
	for x in range(-2, 3):
		marks[Vector2i(x, 2)] = 1
		marks[Vector2i(x, 3)] = 1
	for x in range(-1, 2):
		marks[Vector2i(x, 4)] = 0
	marks[Vector2i(-3, -1)] = 2
	return marks


func emblems() -> int:
	var marks := horseshoe()
	var count := 0
	for cy in range(6, image.get_height() - 6):
		for cx in range(5, image.get_width() - 5):
			var middle := Vector2i(cx, cy)
			for tint: Array in TINTS:
				if marks.keys().all(func(at: Vector2i) -> bool: return image.get_pixelv(middle + at).to_html(false) == tint[marks[at]]):
					replace(middle, marks, tint)
					count += 1
	return count


func replace(middle: Vector2i, marks: Dictionary, tint: Array) -> void:
	for at: Vector2i in marks:
		image.set_pixelv(middle + at, image.get_pixelv(middle + Vector2i(-4 if at.x < 0 else 4, at.y)))
	for y in EMBLEM.size():
		for x in 7:
			var mark: String = EMBLEM[y][x]
			if mark != ".":
				image.set_pixelv(middle + Vector2i(x - 3, y - 5), SETTING if mark == "k" else Color(tint[int(mark) - 1]))
