class_name CrateFaces
## Paints one crate face per material and size, so pixels stay the same size and the pattern always fits the edges.

const TEXELS := 24.0

static var cache := {}


static func material(matter: String, edge: float) -> StandardMaterial3D:
	var n := maxi(roundi(edge * TEXELS), 8)
	var id := "%s:%d" % [matter, n]
	if not cache.has(id):
		var look := StandardMaterial3D.new()
		look.albedo_texture = ImageTexture.create_from_image(paint(matter, n))
		look.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		look.uv1_scale = Vector3(3, 2, 1)
		match matter:
			"ice":
				look.roughness = 0.12
				look.metallic_specular = 0.8
			"gold":
				look.metallic = 0.45
				look.roughness = 0.35
			"iron_plate":
				look.metallic = 0.35
				look.roughness = 0.45
			_:
				look.roughness = 0.95
				look.metallic_specular = 0.2
		cache[id] = look
	return cache[id]


## Same faces for a crate cut in two: each half keeps its side of the drawing.
static func half_material(matter: String, edge: float, side: Vector3) -> StandardMaterial3D:
	var look: StandardMaterial3D = material(matter, edge).duplicate()
	look.uv1_triplanar = true
	look.uv1_triplanar_sharpness = 60.0
	look.uv1_scale = Vector3.ONE / edge
	look.uv1_offset = Vector3.ONE * 0.5 + side * 0.25
	return look


static func paint(matter: String, n: int) -> Image:
	var face := Image.create(n, n, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	match matter:
		"crate":
			wood(face, n, rng)
		"stone_wall":
			bricks(face, n, rng)
		"ice":
			ice(face, n, rng)
		"gold":
			plate(face, n, rng, [Color("fff2a8"), Color("ffd95e"), Color("f5b732"), Color("c9812a"), Color("7f4722")], false)
		"iron_plate":
			plate(face, n, rng, [Color("eef3fa"), Color("b9c3d4"), Color("8792a8"), Color("5f6a80"), Color("3e4658")], true)
	return face


static func box(face: Image, x: int, y: int, w: int, h: int, color: Color) -> void:
	face.fill_rect(Rect2i(x, y, w, h), color)


## Splits a length into equal-looking parts that add up exactly.
static func cuts(length: int, size: float) -> Array[int]:
	var count := maxi(roundi(length / size), 1)
	var list: Array[int] = []
	for i in count + 1:
		list.append(roundi(float(length) * i / count))
	return list


static func wood(face: Image, n: int, rng: RandomNumberGenerator) -> void:
	var light := Color("a87a4c")
	var mid := Color("8a5f3e")
	var base := Color("7a5034")
	var dark := Color("4a3028")
	var rim := 2 if n < 16 else 3
	var inner := n - rim * 2
	var rows := cuts(inner, 5.0)
	for i in rows.size() - 1:
		var y := rim + rows[i]
		var h := rows[i + 1] - rows[i]
		box(face, rim, y, inner, h, base)
		box(face, rim, y, inner, 1, mid)
		box(face, rim, y + h - 1, inner, 1, dark)
		for k in inner / 7:
			box(face, rim + rng.randi_range(0, inner - 3), y + rng.randi_range(1, maxi(h - 2, 1)), 2, 1, Color("6e472f"))
	var wide := 1 if n < 16 else 2
	for x in range(rim, n - rim):
		var y := n - 1 - x
		for k in range(-wide, wide + 1):
			var at := y + k
			if at >= rim and at < n - rim:
				face.set_pixel(x, at, light if k == -wide else dark if k == wide else mid)
	box(face, 0, 0, rim, n, mid)
	box(face, n - rim, 0, rim, n, mid)
	box(face, 0, 0, n, rim, mid)
	box(face, 0, n - rim, n, rim, mid)
	box(face, 0, 0, n, 1, light)
	box(face, 0, 0, 1, n, light)
	box(face, 0, n - 1, n, 1, dark)
	box(face, n - 1, 1, 1, n - 1, Color("6e472f"))
	box(face, rim, rim, inner, 1, dark)
	box(face, rim, rim, 1, inner, dark)
	if rim == 3:
		for x: int in [1, n - 2]:
			for y: int in [1, n - 2]:
				face.set_pixel(x, y, Color("2f2a30"))


static func bricks(face: Image, n: int, rng: RandomNumberGenerator) -> void:
	var tones := [[Color("8f8a94"), Color("706c78"), Color("54525e")], [Color("a89a92"), Color("877876"), Color("665a5a")], [Color("9b9296"), Color("7a727a"), Color("5c5660")]]
	face.fill(Color("3a343c"))
	var rows := cuts(n, 7.0)
	var columns := cuts(n, 12.0)
	for i in rows.size() - 1:
		var joints: Array[int] = columns.duplicate()
		if i % 2 == 1:
			joints = [0]
			for k in columns.size() - 1:
				joints.append((columns[k] + columns[k + 1]) / 2)
			joints.append(n)
		for k in joints.size() - 1:
			var tone: Array = tones[rng.randi() % 3]
			var x := joints[k]
			var y := rows[i]
			var w := joints[k + 1] - x - (1 if joints[k + 1] < n else 0)
			var h := rows[i + 1] - y - (1 if rows[i + 1] < n else 0)
			box(face, x, y, w, h, tone[1])
			box(face, x, y, w, 1, tone[0])
			box(face, x, y, 1, h, tone[0])
			box(face, x, y + h - 1, w, 1, tone[2])
			box(face, x + w - 1, y + 1, 1, h - 1, tone[2])
			for speck in w * h / 22:
				face.set_pixel(x + rng.randi_range(1, maxi(w - 2, 1)), y + rng.randi_range(1, maxi(h - 2, 1)), tone[rng.randi() % 2 * 2])


static func ice(face: Image, n: int, rng: RandomNumberGenerator) -> void:
	face.fill(Color("a9dcee"))
	for y in n:
		for x in n:
			var band := posmod(x + y, 18)
			if band < 3 or band == 5:
				face.set_pixel(x, y, Color("c9eef8"))
			elif rng.randf() < 0.05:
				face.set_pixel(x, y, Color("86c0dc"))
	for crack in maxi(n / 11, 1):
		var x := rng.randi_range(n / 4, n * 3 / 4)
		var y := rng.randi_range(2, n / 3) + crack * n / 4
		var lean := 1 if crack % 2 == 0 else -1
		for step in n / 3:
			if x < 2 or x > n - 3 or y > n - 3:
				break
			face.set_pixel(x, y, Color("5f9cc4"))
			face.set_pixel(x + 1, y, Color("e4fbff"))
			y += 1
			if rng.randf() < 0.6:
				x += lean
	box(face, 0, 0, n, 1, Color("eefdff"))
	box(face, 0, 0, 1, n, Color("eefdff"))
	box(face, 1, 1, n - 2, 1, Color("dcf7ff"))
	box(face, 0, n - 1, n, 1, Color("5f9cc4"))
	box(face, n - 1, 1, 1, n - 1, Color("78b0d4"))


## tones go from the brightest to the darkest
static func plate(face: Image, n: int, rng: RandomNumberGenerator, tones: Array, scratched: bool) -> void:
	var rim := 1 if n < 16 else 2
	face.fill(tones[2])
	for y in n:
		for x in n:
			var band := x + y - n
			if (band >= -n / 5 and band < 0) or band == 2:
				face.set_pixel(x, y, tones[2].lerp(tones[1], 0.55))
			elif scratched and rng.randf() < 0.04:
				face.set_pixel(x, y, tones[2].lerp(tones[3], 0.4))
	box(face, 0, 0, n, rim, tones[1])
	box(face, 0, 0, rim, n, tones[1])
	box(face, 0, n - rim, n, rim, tones[3])
	box(face, n - rim, rim, rim, n - rim, tones[3])
	box(face, 0, 0, n, 1, tones[0] if not scratched else tones[1])
	box(face, 0, n - 1, n, 1, tones[4])
	box(face, n - 1, 1, 1, n - 1, tones[4])
	box(face, rim, rim, n - rim * 2, 1, tones[3])
	box(face, rim, rim, 1, n - rim * 2, tones[3])
	if not scratched:
		if n >= 16:
			var inset := rim + 3
			var side := n - inset * 2
			box(face, inset, inset, side, 1, tones[3])
			box(face, inset, inset, 1, side, tones[3])
			box(face, inset, inset + side - 1, side, 1, tones[0])
			box(face, inset + side - 1, inset, 1, side, tones[0])
		return
	# rivets every ~14 texels along the frame, always reaching the corners
	var margin := rim + 1
	var span := n - margin * 2 - 2
	var stops := cuts(span, 14.0)
	for a in stops:
		for b in stops:
			if a in [0, span] or b in [0, span]:
				box(face, margin + a, margin + b, 2, 2, tones[3])
				face.set_pixel(margin + a, margin + b, tones[0])
