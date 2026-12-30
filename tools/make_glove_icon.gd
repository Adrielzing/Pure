extends SceneTree
## Abstraction glove icon: the magnet glove recoloured, with a crystal in place of the magnet emblem.

const CRYSTAL := ["..##..", ".#oo#.", "#oooo#", "#oooo#", ".#oo#.", "..##.."]


func _initialize() -> void:
	var sheet := Image.load_from_file(ProjectSettings.globalize_path("res://art/magnet/magnet.png"))
	sheet.convert(Image.FORMAT_RGBA8)
	var icon := sheet.get_region(Rect2i(0, 0, 32, 32))
	for y in 32:
		for x in 32:
			var c := icon.get_pixel(x, y)
			if c.a > 0.0 and c.s > 0.45 and c.v > 0.4:
				icon.set_pixel(x, y, Color.from_hsv(0.48, c.s * 0.85, c.v * 0.9, c.a))
	var cloth := icon.get_pixel(12, 21)
	for y in 6:
		for x in 6:
			var mark: String = CRYSTAL[y][x]
			icon.set_pixel(13 + x, 14 + y, {".": cloth, "#": Color("fff3c0"), "o": Color("ffd35a")}[mark])
	icon.save_png(ProjectSettings.globalize_path("res://art/inventory/glove.png"))
	quit()
