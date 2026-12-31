extends SceneTree
## Draws the neighbours from the very drawing of the traveler, so that they share his face, build, shading and
## outline; only the colors, the hair and what they wear change. One row each: calm, breathing, blinking, talking.
## Run it after make_garments_art.gd, whose hats it uses:  godot --headless --path . -s tools/make_people_art.gd

const SIZE := Vector2i(32, 46)
const FRAMES := 4
## Rows left over the head for hats.
const ROOM := 7
const LAYERS := "res://art/characters/layers/"
const HATS := {"straw": 1, "fur": 3, "turban": 4, "goggles": 6}
const HAT := Vector2i(32, 54)
const HEADROOM := 14
## The colors of the traveler, from dark to light, grouped by what they paint.
const HAIR := ["3c193f", "602640", "6d2c35", "8a524c", "8f4a38", "a56a4f", "bf7642", "cc8d57", "ecbc72", "f0c57d"]
const SKIN := ["823c57", "9c4a55", "af6b65", "b06a66", "db8b69", "c49688", "e29e76", "f8c799", "ffe6c0"]
const VEST := ["142c50", "435262", "175a70", "45767c", "209089", "4da290", "52c9a0", "75cfa2", "baeeb9"]
const SLEEVE := ["2c1e53", "202653", "25204f", "3d3b80", "514861", "3d488e", "646894", "899dc8"]
const SHIRT := ["774f6a", "8d6470", "a57b75", "cda27f", "d7b088", "f4dcb0", "f6deaf", "fff3d0", "fff6da"]
const PANTS := ["311d48", "4f3b62", "725e70", "957a8c"]
const EYE := Color("2a1534")
const MOUTH := Color("7a2440")
## Left arm of the traveler, where his bracelet is: here it is a plain sleeve with a hand.
const ARM := [["899dc8", "3d488e", "25204f"], ["899dc8", "3d488e", "2c1e53"], ["f8c799", "f8c799", "c49688"], ["f8c799", "e29e76", "af6b65"]]
## Same order as People.ROWS.
const LOOKS := [
	{"hair": "b4aac0", "style": "bun", "vest": "b03a58", "sleeve": "8a3a68", "shirt": "e8cfc0", "robe": "74488c", "apron": "f4e6cc", "glasses": true},
	{"hair": "d08a34", "style": "own", "vest": "4c9a48", "sleeve": "3c7a58", "shirt": "f0d890", "pants": "5a5a90", "cap": "d23a44", "child": true},
	{"hair": "b8401f", "style": "curls", "vest": "3f8a5c", "sleeve": "e0c8a0", "shirt": "f2e2c0", "robe": "356e58", "apron": "f4ead4"},
	{"hair": "cfc8d4", "style": "own", "vest": "3a6cae", "sleeve": "3f5a9c", "shirt": "e6dcc4", "pants": "54506c", "beard": true, "hat": "straw", "skin": "e8b088"},
	{"hair": "54386c", "style": "long", "vest": "e484a8", "sleeve": "b8649c", "shirt": "fae0e0", "robe": "8c4c94", "glasses": true},
	{"hair": "6c94c8", "style": "own", "vest": "4a78c8", "sleeve": "5a6cb4", "shirt": "dfe6f4", "pants": "46466c", "hat": "fur", "scarf": "f0a830"},
	{"hair": "3a2832", "style": "own", "vest": "c86a34", "sleeve": "e0c898", "shirt": "f0dcb0", "robe": "b85c38", "beard": true, "hat": "turban", "skin": "b87c54"},
	{"hair": "342638", "style": "tail", "vest": "b44c34", "sleeve": "8c3c40", "shirt": "d8a878", "pants": "4c4460", "apron": "80563a", "hat": "goggles", "skin": "a86c4a"},
	{"hair": "7c7890", "style": "own", "vest": "5a5880", "sleeve": "484670", "shirt": "a8a4b8", "robe": "444264", "hood": true, "scarf": "5cc8c0"},
	{"hair": "96582e", "style": "bun", "vest": "d8687c", "sleeve": "a84c68", "shirt": "fbeccb", "robe": "5a7ab0", "apron": "fff0d4"},
	{"hair": "6e3e28", "style": "own", "vest": "4a8a50", "sleeve": "c8a878", "shirt": "f0e0bc", "pants": "5a4a3c", "beard": true},
	{"grown": true},
	{"hair": "e4dcec", "style": "own", "vest": "4a5ca8", "sleeve": "3c4a88", "shirt": "e8e0d0", "robe": "3a4478", "beard": true, "glasses": true},
	{"hair": "2e2430", "style": "tail", "vest": "e0a038", "sleeve": "a86c30", "shirt": "f4dca8", "pants": "4a5a78", "apron": "8c5c3c", "skin": "c88c60"},
	{"hair": "f0c050", "style": "own", "vest": "58b0a0", "sleeve": "3c8890", "shirt": "fbeccb", "pants": "7a5a80", "child": true},
	{"hair": "c05838", "style": "curls", "vest": "8ab848", "sleeve": "e8d0a0", "shirt": "fff0cc", "robe": "4c8a54", "hat": "straw"},
]

var image: Image
var cell: Image
var layers := {}
var dyes := {}


func _init() -> void:
	image = Image.create(SIZE.x * FRAMES, SIZE.y * LOOKS.size(), false, Image.FORMAT_RGBA8)
	for id: String in ["head", "base", "scarf"]:
		layers[id] = picture(LAYERS + id + ".png")
	layers.hats = picture("res://art/wardrobe/hats.png")
	for row in LOOKS.size():
		mix(BROTHER if LOOKS[row].has("grown") else LOOKS[row])
		for frame in FRAMES:
			cell = Image.create(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8)
			if LOOKS[row].has("grown"):
				brother_talking(frame)
			else:
				person(LOOKS[row], frame)
			outline()
			image.blit_rect(cell, Rect2i(Vector2i.ZERO, SIZE), Vector2i(frame, row) * SIZE)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://art/people"))
	image.save_png("res://art/people/people.png")
	make_brother("brother", BRACELET)
	make_brother("brother_glove", GLOVE)
	make_warden()
	quit()


## The older brother has every frame of the traveler, with longer legs and body.
const BROTHER := {"hair": "96582e", "vest": "4c9ad0", "sleeve": "4a80c0", "shirt": "fbeccb", "pants": "5a6088"}
const GROWN_ROWS := [18, 21, 29, 33]
const BRACELET := {"6b48a0": "sleeve", "452c74": "sleeve", "ffd76a": "sleeve", "ffd35a": "sleeve", "c99f5b": "sleeve", "5ff2e4": "f8c799", "2fb4c8": "e29e76"}
const POSES := 21


## With the glove of abstraction on, which keeps its own violet, gold and light.
const GLOVE := {"6b48a0": "7a4cc0", "452c74": "4a2c86", "ffd76a": "ffd76a", "ffd35a": "ffd35a", "c99f5b": "c99f5b", "5ff2e4": "8ffff2", "2fb4c8": "3fd8dc"}
## Who looks after the pond where nobody may fish: a straw hat, a big moustache and a temper.
const WARDEN := {"hair": "a8a0ac", "vest": "4e7c3c", "sleeve": "7c5a3a", "shirt": "e8dab4", "pants": "5c4636", "skin": "eab08c"}
const MOUSTACHE := {
	0: [["d8d0d8", [13, 15, 14, 15, 15, 15, 16, 15, 17, 15, 12, 16, 13, 16, 17, 16, 18, 16]], ["8c8494", [14, 16, 15, 16, 16, 16, 12, 17, 18, 17]], ["6c5c68", [12, 12, 13, 13, 18, 12, 17, 13]]],
	2: [["d8d0d8", [18, 15, 19, 15, 20, 15, 21, 15, 18, 16]], ["8c8494", [17, 16, 19, 16, 20, 16, 17, 17]], ["6c5c68", [18, 12, 19, 12, 20, 13]]],
}


func make_brother(file: String, cuff: Dictionary) -> void:
	mix(BROTHER)
	for code: String in cuff:
		dyes[code] = tone(Color(BROTHER.sleeve), 0.35 if code == "452c74" else 0.55) if cuff[code] == "sleeve" else Color(cuff[code])
	every_pose(file, GROWN_ROWS, func(column: int, row: int, head: Image) -> void: be_kind(column, row, head))


## At home he is one more to talk to: calm, breathing, blinking and talking, as the neighbours.
func brother_talking(frame: int) -> void:
	for code: String in BRACELET:
		dyes[code] = tone(Color(BROTHER.sleeve), 0.35 if code == "452c74" else 0.55) if BRACELET[code] == "sleeve" else Color(BRACELET[code])
	var spot := Rect2i(Vector2i(32 if frame == 1 else 0, 0), Vector2i(32, 40))
	var head: Image = layers.head.get_region(spot)
	grow(layers.base.get_region(spot), head, GROWN_ROWS)
	be_kind(0, 0, head)
	if frame == 2:
		stamp([[FACE, [12, 13, 13, 13, 12, 14, 13, 14, 17, 13, 18, 13, 17, 14, 18, 14]], [EYE, [12, 15, 13, 15, 17, 15, 18, 15]]], Vector2i.ZERO)
	elif frame == 3:
		stamp([[MOUTH, [14, 17, 15, 17, 16, 17, 14, 18, 15, 18, 16, 18]]], Vector2i.ZERO)


func make_warden() -> void:
	mix(WARDEN)
	for code: String in BRACELET:
		dyes[code] = tone(Color(WARDEN.sleeve), 0.35 if code == "452c74" else 0.55) if BRACELET[code] == "sleeve" else dyes.get(BRACELET[code], Color(BRACELET[code]))
	every_pose("warden", [], func(column: int, row: int, head: Image) -> void:
		var move := head_move(row, head)
		stamp(MOUSTACHE.get(row, []), move + Vector2i(0, ROOM - 1))
		cell.blend_rect(layers.hats, Rect2i(row * HAT.x, HATS.straw * HAT.y, HAT.x, HAT.y), move + Vector2i(0, ROOM - HEADROOM)))


## Every drawing of the traveler, in the clothes that are mixed now. "finish" adds what goes over the face.
func every_pose(file: String, longer: Array, finish: Callable) -> void:
	var sheet := Image.create(SIZE.x * POSES, SIZE.y * 3, false, Image.FORMAT_RGBA8)
	for row in 3:
		for column in POSES:
			cell = Image.create(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8)
			var spot := Rect2i(Vector2i(column * 32, row * 40), Vector2i(32, 40))
			grow(layers.base.get_region(spot), layers.head.get_region(spot), longer)
			finish.call(column, row, layers.head.get_region(spot))
			outline()
			sheet.blit_rect(cell, Rect2i(Vector2i.ZERO, SIZE), Vector2i(column, row) * SIZE)
	sheet.save_png("res://art/people/%s.png" % file)


## How far the head is in this drawing from where it is when standing still.
func head_move(row: int, head: Image) -> Vector2i:
	var rest: Image = layers.head.get_region(Rect2i(0, row * 40, 32, 40))
	return head.get_used_rect().position - rest.get_used_rect().position


func stamp(paints: Array, move: Vector2i) -> void:
	for paint: Array in paints:
		for i in range(0, paint[1].size(), 2):
			dot(paint[1][i] + move.x, paint[1][i + 1] + move.y, Color(paint[0]))


## A kind face, in the drawing of someone standing still: big eyes with a spark, no frown, rosy cheeks, a smile and a
## yellow scarf at the neck. It is carried along with the head of every drawing. From behind only the scarf shows.
const SPARK := Color("ffffff")
const IRIS := Color("7a4426")
const ROSE := Color("f79c84")
const LIP := Color("a83c4c")
const FACE := Color("f8c799")
const PALE := Color("ffe0b8")
const KIND := {
	0: [[FACE, [12, 13, 18, 13, 14, 16, 15, 16, 16, 16]], [EYE, [12, 13, 13, 13, 12, 14, 13, 14, 12, 15, 17, 13, 18, 13, 17, 14, 18, 14, 18, 15]], [IRIS, [13, 15, 17, 15]], [SPARK, [13, 13, 17, 13]],
		[ROSE, [12, 16, 18, 16]], [LIP, [13, 16, 17, 16, 14, 17, 15, 17, 16, 17]]],
	2: [[FACE, [17, 12, 18, 12, 21, 12, 19, 15, 20, 15, 19, 16, 18, 17]], [PALE, [21, 13, 21, 14, 20, 11, 21, 11]], [EYE, [19, 12, 20, 12, 19, 13, 20, 13, 19, 14, 20, 14]], [IRIS, [19, 14]], [SPARK, [20, 12]],
		[ROSE, [17, 15, 18, 15, 17, 14]], [LIP, [19, 16, 20, 17, 21, 16]], [FACE, [16, 15]]],
}
const KERCHIEF := {
	0: [["f2b840", [10, 18, 11, 18, 12, 18, 18, 18, 19, 18, 11, 19, 12, 19, 13, 19, 14, 19, 16, 19, 17, 19, 18, 19, 14, 20, 15, 20]], ["c8802c", [13, 18, 14, 18, 15, 18, 16, 18, 17, 18, 15, 19, 19, 19, 16, 20, 15, 21]]],
	1: [["f2b840", [11, 18, 12, 18, 13, 18, 14, 18, 15, 18]], ["c8802c", [16, 18, 17, 18, 18, 18]]],
	2: [["f2b840", [13, 19, 14, 19, 15, 19, 16, 19, 18, 20, 17, 20]], ["c8802c", [17, 19, 18, 19, 19, 19, 18, 21]]],
}


func be_kind(_column: int, row: int, head: Image) -> void:
	stamp(KERCHIEF[row] + KIND.get(row, []), head_move(row, head))


## The bracelet of the traveler is as wide as a bucket: of it only the cuff around the wrist stays.
func trim_cuff(part: Image) -> void:
	var middle := Vector2.ZERO
	var count := 0
	for y in 40:
		for x in 32:
			if part.get_pixel(x, y).a > 0.5 and BRACELET.has(part.get_pixel(x, y).to_html(false)):
				middle += Vector2(x, y)
				count += 1
	if count < 30:
		return
	middle /= count
	for y in 40:
		for x in 32:
			if BRACELET.has(part.get_pixel(x, y).to_html(false)) and absf(y - middle.y) > 2.0:
				part.set_pixel(x, y, Color.TRANSPARENT)


func grow(body_part: Image, head_part: Image, longer: Array) -> void:
	trim_cuff(body_part)
	var extra := longer.size()
	var line := SIZE.y - 3
	for y in range(36, 0, -1):
		for copy in (2 if longer.has(y) else 1):
			for x in 32:
				if body_part.get_pixel(x, y).a > 0.5:
					dot(x, line, dye(body_part.get_pixel(x, y)))
			line -= 1
	for y in 20:
		for x in 32:
			if head_part.get_pixel(x, y).a > 0.5:
				dot(x, y + SIZE.y - 3 - 36 - extra, dye(head_part.get_pixel(x, y)))


func picture(path: String) -> Image:
	var sheet := Image.load_from_file(ProjectSettings.globalize_path(path))
	sheet.convert(Image.FORMAT_RGBA8)
	return sheet


## Moves a color to another cloth and keeps how light it was in its group: violet in the dark, warm in the light.
func tone(plain: Color, place: float) -> Color:
	if place < 0.55:
		return Color("26103a").lerp(plain, 0.28 + 0.72 * place / 0.55)
	return plain.lerp(Color("fff0b8"), (place - 0.55) / 0.45 * 0.62)


func mix(look: Dictionary) -> void:
	dyes = {}
	for part: Array in [[HAIR, look.hair], [VEST, look.vest], [SLEEVE, look.sleeve], [SHIRT, look.shirt], [PANTS, look.get("pants", "4f3b62")]]:
		var shades: Array = part[0]
		for i in shades.size():
			dyes[shades[i]] = tone(Color(part[1]), float(i) / (shades.size() - 1))
	if look.has("skin"):
		var base := Color("f8c799")
		var wanted := Color(look.skin)
		for code: String in SKIN:
			var before := Color(code)
			dyes[code] = Color(before.r * wanted.r / base.r, before.g * wanted.g / base.g, before.b * wanted.b / base.b)
	# One eye of the traveler glows amber; nobody else has that.
	dyes["ffa62e"] = Color.WHITE


func dye(color: Color) -> Color:
	return dyes.get(color.to_html(false), color)


func dot(x: int, y: int, color: Color) -> void:
	if x > 0 and y > 0 and x < SIZE.x - 1 and y < SIZE.y - 1:
		cell.set_pixel(x, y, color)


func box(x: int, y: int, wide: int, high: int, color: Color) -> void:
	for i in wide:
		for j in high:
			dot(x + i, y + j, color)


## Letter grids for hair: 0 is the darkest tone of HAIR and 9 the lightest.
func grid(rows: Array, x: int, y: int) -> void:
	for j in rows.size():
		for i in rows[j].length():
			if rows[j][i] != ".":
				dot(x + i, y + j, dye(Color(HAIR[int(rows[j][i])])))


func person(look: Dictionary, frame: int) -> void:
	var small: bool = look.get("child", false)
	var skip: Array = [20, 22, 29, 30, 34] if small else []
	var top := ROOM + skip.size()
	var head := top + (1 if frame == 1 else 0)
	if look.style == "long":
		grid(["34", "24", "234", "224", "124", "123", "124", "023", "123", "012", "012", "01"], 8, head + 11)
		grid(["32", "31", "321", "421", "321", "420", "321", "310", "210", "210", "10", "10"], 20, head + 11)
	elif look.style == "tail":
		grid(["34", "453", "4532", "3431", "3421", "2321", ".210", ".210", "..10"], 21, head + 6)
	body(look, skip)
	if look.has("robe"):
		robe(look, top)
	if look.has("apron"):
		apron(look, top)
	if look.has("scarf"):
		scarf(look, head)
	face(look, head, frame)
	if look.style == "bun":
		grid(["..5765..", ".578643.", ".467432.", "..3221.."], 12, head - 3)
	elif look.style == "curls":
		grid([".45", "565", "4753", "3642", ".353", "4642", "3531", ".242", "3421", ".310", "..1."], 6, head + 4)
		grid(["43.", "432", "3421", "4310", "321.", "4310", "3210", "321.", "2100", "210.", ".1.."], 21, head + 4)
		grid([".57.65.43.", "5786754332"], 11, head)
	if look.get("beard", false):
		beard(head, frame)
	if look.get("glasses", false):
		glasses(head)
	if look.has("hood"):
		hood(look, head)
	if look.has("cap"):
		cap(look, head)
	if look.has("hat"):
		cell.blend_rect(layers.hats, Rect2i(0, HATS[look.hat] * HAT.y, HAT.x, HAT.y), Vector2i(0, head - HEADROOM))


func body(look: Dictionary, skip: Array) -> void:
	var line := ROOM + skip.size()
	var gone := 0
	for y in range(16, 37):
		if skip.has(y):
			gone += 1
			continue
		for x in range(8, 25):
			var color: Color = layers.base.get_pixel(x, y)
			if x < 11 and y >= 23:
				if y > 26:
					continue
				color = Color(ARM[y - 23][x - 8])
			if color.a > 0.5 and not (look.has("robe") and y >= 27):
				dot(x, y + line - gone, dye(color))


## A long skirt instead of legs, with folds, a hem and the tips of the boots.
func robe(look: Dictionary, top: int) -> void:
	var plain := Color(look.robe)
	for x in [12, 17]:
		box(x, top + 36, 3, 1, Color("3d193a"))
	for j in 9:
		var half := 4 + (j + 2) / 3
		for x in range(-half, half):
			var across := (x + half + 0.5) / (half * 2.0)
			var place := 0.86 if across < 0.14 else (0.62 if across < 0.5 else (0.45 if across < 0.8 else 0.2))
			if (x == -2 - j / 5 or x == 2 + j / 4) and j > 1:
				place -= 0.24
			dot(16 + x, top + 27 + j, tone(plain, place))
		if j == 8:
			for x in range(-half, half):
				dot(16 + x, top + 35, Color("ffd76a") if x < 0 else (Color("e9a93c") if x < half - 2 else Color("b98045")))


func apron(look: Dictionary, top: int) -> void:
	var plain := Color(look.apron)
	box(13, top + 19, 1, 4, tone(plain, 0.7))
	box(18, top + 19, 1, 4, tone(plain, 0.35))
	for y in range(20, 32):
		var from := 13 if y < 24 else 12
		var to := 18 if y < 24 else 19
		for x in range(from, to + 1):
			var place := 0.8 if x == from else (0.58 if x < to - 1 else (0.44 if x < to else 0.3))
			if y == 23 or y == 31:
				place -= 0.2
			dot(x, top + y, tone(plain, place))
	box(14, top + 26, 4, 1, tone(plain, 0.25))
	dot(14, top + 27, tone(plain, 0.4))
	dot(17, top + 27, tone(plain, 0.4))


func scarf(look: Dictionary, head: int) -> void:
	for y in 40:
		for x in 32:
			var color: Color = layers.scarf.get_pixel(x, y)
			if color.a > 0.5:
				dot(x, y + head, tone(Color(look.scarf), clampf(inverse_lerp(0.15, 0.8, color.get_luminance()), 0.0, 1.0)))


func face(look: Dictionary, head: int, frame: int) -> void:
	for y in 16:
		for x in 32:
			var color: Color = layers.head.get_pixel(x, y)
			if color.a > 0.5 and not (look.has("scarf") and y == 15):
				dot(x, y + head, dye(color))
	var skin := dye(Color("f8c799"))
	if frame == 2:
		for x: int in [12, 18]:
			box(x, head + 10, 1, 2, skin)
			dot(x, head + 12, EYE)
		dot(13, head + 11, skin)
		dot(17, head + 11, skin)
		dot(13, head + 12, EYE)
		dot(17, head + 12, EYE)
	elif frame == 3:
		box(15, head + 13, 2, 2, MOUTH)


func beard(head: int, frame: int) -> void:
	grid(["5.......3", "56.....43", "4678776532", ".67877543", ".4676653.", "..46543..", "...343..."], 11, head + 11)
	dot(12, head + 12, EYE)
	dot(18, head + 12, EYE)
	if frame == 3:
		box(15, head + 14, 2, 2, MOUTH)
	else:
		box(14, head + 14, 3, 1, dye(Color(HAIR[2])))


func glasses(head: int) -> void:
	for x: int in [11, 16]:
		box(x, head + 9, 4, 1, Color("ffd76a"))
		box(x, head + 13, 4, 1, Color("e9a93c"))
		box(x if x == 11 else x + 3, head + 10, 1, 3, Color("e9a93c"))
	dot(15, head + 10, Color("b98045"))


func cap(look: Dictionary, head: int) -> void:
	var plain := Color(look.cap)
	for j in 5:
		var half: int = [4, 6, 7, 7, 8][j]
		for x in range(-half, half):
			var across := (x + half + 0.5) / (half * 2.0)
			dot(16 + x, head + j, tone(plain, 0.85 if across < 0.24 and j < 4 else (0.6 if across < 0.58 else (0.42 if across < 0.85 else 0.18))))
	box(7, head + 5, 12, 1, tone(plain, 0.7))
	box(7, head + 6, 11, 1, tone(plain, 0.25))
	box(15, head - 1, 2, 1, tone(plain, 0.75))


## It goes around the hair and leaves the fringe and the face to be seen.
func hood(look: Dictionary, head: int) -> void:
	var plain := Color(look.vest)
	for y in range(0, 17):
		var half: int = [4, 6, 7, 8, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 8, 8, 7][y]
		var inside: int = 0 if y < 4 else ([4, 5, 6][mini(y - 4, 2)] if y < 13 else 5)
		for x in range(-half, half):
			if inside > 0 and x >= -inside and x < inside:
				continue
			var across := (x + half + 0.5) / (half * 2.0)
			var place := 0.88 if across < 0.12 else (0.62 if across < 0.45 else (0.42 if across < 0.86 else 0.16))
			if inside > 0 and (x == -inside - 1 or x == inside):
				place = 0.1
			dot(16 + x, head + y, tone(plain, place))


## The same dark line that player.gdshader puts around the traveler.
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
