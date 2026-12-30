extends SceneTree
## Recolors existing tiles for the other towns. Run it before build_levels.gd and then import.

const RAMPS := {
	"snow": ["grass", ["9fb4dc", "c9d8f0", "e6eefb", "ffffff"]],
	"sand": ["grass", ["b98548", "d6a35c", "e6bb74", "f4d596"]],
	"ash": ["grass", ["2b2430", "3a313d", "4a3e48", "63515a"]],
	"lava": ["water", ["8a1c10", "d8401a", "ff8a2a", "ffe27a"]],
}


func _initialize() -> void:
	for id: String in RAMPS:
		var image := Image.load_from_file("res://art/tiles/%s.png" % RAMPS[id][0])
		image.convert(Image.FORMAT_RGBA8)
		var ramp: Array = RAMPS[id][1]
		var levels: Array[float] = []
		for y in image.get_height():
			for x in image.get_width():
				levels.append(image.get_pixel(x, y).get_luminance())
		var sorted := levels.duplicate()
		sorted.sort()
		for i in levels.size():
			var rank := float(sorted.bsearch(levels[i])) / sorted.size()
			var step := 0 if rank < 0.12 else 1 if rank < 0.5 else 2 if rank < 0.88 else 3
			image.set_pixel(i % image.get_width(), i / image.get_width(), Color(ramp[step]))
		image.save_png("res://art/tiles/%s.png" % id)
	quit()
