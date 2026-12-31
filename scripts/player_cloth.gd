class_name PlayerCloth
extends Sprite3D

const PIXEL := 1.0 / 24.0
const FRAME := Vector2i(32, 40)
const CANVAS := Vector2i(80, 60)
const ORIGIN := Vector2i(24, 14)
const TOP := 37.5
## The hanging arm in the idle frame. It is wiped while a weapon is swung, because TimeEye draws the moving one.
const IDLE_ARM := {"down": Rect2i(21, 21, 5, 9), "up": Rect2i(6, 18, 5, 12)}
## The same arm while the legs move: it swings, so a little more has to go.
const MOVING_ARM := {"down": Rect2i(21, 20, 5, 11), "up": Rect2i(6, 17, 6, 13)}
## Rows left out to draw the traveler as a child, and what his bracelet turns into: a sleeve and a hand.
const CHILD_ROWS := [19, 21, 22, 28, 30, 32, 34]
const SEAT_ROWS := [27, 29, 31, 33]
const PLAIN := {"6b48a0": "3d488e", "452c74": "25204f", "5ff2e4": "f8c799", "2fb4c8": "e29e76", "ffd76a": "899dc8", "ffd35a": "899dc8", "c99f5b": "3d488e"}
const LAYERS := "res://art/characters/layers/"

const COLUMNS := 6
const ROWS := 7
const LENGTH := 0.66
const SHOULDER_HEIGHT := 20.5
const SHOULDER := Vector2(0.24, 0.13)
const SPREAD := 1.75
const BODY_RADIUS := 0.17
const GRAVITY := 12.0
const DRAG := 0.34
const HAIR_DRAG := 0.42
const NEAR_TILT := 0.6
const FAR_TILT := 0.22

## Hues of the shoulders, which belong to the cape, and how low they reach in the drawing.
const SHOULDER_HUES := Vector2(0.4, 0.56)
const SHOULDER_END := 22
## Where the head is in the drawing of someone standing still.
const HEAD := Vector2i(9, 2)
const HAIR := Color("8f4a38")
const HAIR_LIGHT := Color("bf7642")
const HAIR_DARK := Color("6d2c35")

const JOINTS := 4
const LOCKS := [
	{"angle": -75.0, "high": 26.5, "out": 5.8, "way": Vector2(0.45, -1.0), "size": 3.5},
	{"angle": 75.0, "high": 26.5, "out": 5.8, "way": Vector2(0.45, -1.0), "size": 3.5},
	{"angle": -35.0, "high": 26.0, "out": 5.4, "way": Vector2(0.7, -1.0), "size": 4.3},
	{"angle": 35.0, "high": 26.0, "out": 5.4, "way": Vector2(0.7, -1.0), "size": 4.3},
	{"angle": 0.0, "high": 28.5, "out": 5.6, "way": Vector2(1.0, -0.7), "size": 4.3},
	{"angle": -55.0, "high": 31.5, "out": 5.6, "way": Vector2(1.0, -0.4), "size": 3.1},
	{"angle": 50.0, "high": 32.5, "out": 5.2, "way": Vector2(1.0, -0.2), "size": 3.1},
	{"angle": 5.0, "high": 34.0, "out": 3.6, "way": Vector2(1.0, 0.45), "size": 3.5},
	{"angle": 150.0, "high": 32.0, "out": 7.6, "way": Vector2(0.1, -1.0), "size": 3.0, "front": true},
	{"angle": -145.0, "high": 32.0, "out": 7.6, "way": Vector2(0.1, -1.0), "size": 3.0, "front": true},
	{"angle": -9.0, "high": 29.5, "out": 7.0, "way": Vector2(0.55, -1.0), "size": 8.0, "ribbon": true},
	{"angle": 10.0, "high": 29.0, "out": 7.0, "way": Vector2(0.35, -1.0), "size": 6.0, "ribbon": true},
]
const RIBBON := [Color("d23a44"), Color("a82c4c")]

var body: Sprite3D
var player: Player
var points := PackedVector3Array()
var before := PackedVector3Array()
var strands := PackedVector3Array()
var strands_before := PackedVector3Array()
var heading := 0.0
var last_origin := Vector3.ZERO
var time := 0.0
var canvas: Image
var glow: Image
var picture: ImageTexture
var glow_picture: ImageTexture
var painted := -1
var sheets := {}
var frames := {}
var hat := HatSway.new()
var face := Face.new()


func _ready() -> void:
	name = "Cloth"
	Wardrobe.prepare()
	body = get_parent()
	player = body.get_parent()
	body.layers = 0
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	canvas = Image.create_empty(CANVAS.x, CANVAS.y, false, Image.FORMAT_RGBA8)
	glow = Image.create_empty(CANVAS.x, CANVAS.y, false, Image.FORMAT_RGBA8)
	picture = ImageTexture.create_from_image(canvas)
	glow_picture = ImageTexture.create_from_image(glow)
	texture = picture
	pixel_size = PIXEL
	offset = Vector2(0, TOP + ORIGIN.y - CANVAS.y * 0.5)
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	var look := ShaderMaterial.new()
	look.shader = preload("res://shaders/player.gdshader")
	look.set_shader_parameter("albedo_texture", picture)
	look.set_shader_parameter("glow_texture", glow_picture)
	look.set_shader_parameter("glow_energy", 1.4)
	material_override = look
	heading = wanted_heading()
	reset.call_deferred()


func wears(slot: String) -> String:
	if player.asleep and slot == "head":
		return ""
	if player.small:
		return Wardrobe.START.scarf if slot == "scarf" else ""
	return Wardrobe.worn[slot]


func reset() -> void:
	last_origin = body.global_position
	points.resize(COLUMNS * ROWS)
	for row in ROWS:
		for column in COLUMNS:
			points[row * COLUMNS + column] = shoulder(column) + Vector3.DOWN * row * LENGTH / (ROWS - 1)
	before = points.duplicate()
	strands.resize(LOCKS.size() * JOINTS)
	for lock in LOCKS.size():
		for joint in JOINTS:
			strands[lock * JOINTS + joint] = strand_rest(lock, joint)
	strands_before = strands.duplicate()


func _physics_process(delta: float) -> void:
	if points.is_empty():
		return
	time += delta
	heading = lerp_angle(heading, wanted_heading(), 1.0 - exp(-14.0 * delta))
	var origin := body.global_position
	if origin.distance_to(last_origin) > 0.7:
		shift(origin - last_origin)
	last_origin = origin
	move_cape(delta)
	move_hair(delta)
	hat.move(self, delta)
	face.feel(player, delta)
	if Engine.get_physics_frames() % 2 == 0 or body.frame != painted:
		painted = body.frame
		paint()


func shift(jump: Vector3) -> void:
	for list: PackedVector3Array in [points, before]:
		for i in list.size():
			list[i] += jump
	for list: PackedVector3Array in [strands, strands_before]:
		for i in list.size():
			list[i] += jump


func wanted_heading() -> float:
	var look := player.look_direction()
	return atan2(-look.x, -look.z)


func around(degrees: float) -> Vector3:
	var angle := heading + deg_to_rad(degrees)
	return Vector3(sin(angle), 0, cos(angle))


func bob() -> float:
	return Player.bob(body.frame % Player.COLUMNS)


## The body leans into the run; seen from the side it leans more.
func lean(pixels: float) -> Vector3:
	if not Player.is_running(body.frame % Player.COLUMNS):
		return Vector3.ZERO
	return around(180.0) * pixels * (1.0 if player.facing == "side" else 0.4) * PIXEL


func head_bob() -> float:
	return -1.0 if body.frame % Player.COLUMNS == 1 else bob()


func shoulder(column: int) -> Vector3:
	var angle := deg_to_rad(lerpf(-82.0, 82.0, float(column) / (COLUMNS - 1)))
	var back := around(0.0)
	var side := around(90.0)
	var local := back * cos(angle) * SHOULDER.y + side * sin(angle) * SHOULDER.x
	local.y = (SHOULDER_HEIGHT + bob()) * PIXEL
	local += lean(2.0)
	return body.global_transform * local


func breeze(at: Vector3) -> Vector3:
	return Vector3(sin(time * 1.3 + at.z) * 0.5 + sin(time * 2.9 + at.x * 2.0) * 0.25, 0, cos(time * 1.1 + at.x) * 0.3)


func move_cape(delta: float) -> void:
	var speed := Vector2(player.velocity.x, player.velocity.z).length()
	var side := around(90.0)
	var back := around(0.0)
	var axis := body.global_position
	var fall := LENGTH / (ROWS - 1)
	for i in range(COLUMNS, points.size()):
		var row := i / COLUMNS
		var point := points[i]
		var travel := (point - before[i]).limit_length(0.35)
		var air := travel / delta - breeze(point)
		var push := -air * air.length() * DRAG
		push.y -= GRAVITY
		var wave := sin(time * 15.0 - row * 1.15 + (i % COLUMNS) * 0.5) * speed * 0.08 * row
		push += (side + Vector3.UP * 0.35) * wave * 3.0
		before[i] = point
		points[i] = point + travel * 0.97 + push * delta * delta
	for column in COLUMNS:
		points[column] = shoulder(column)
		before[column] = points[column]
	var gap := PI * (SHOULDER.x + SHOULDER.y) * 0.5 / (COLUMNS - 1)
	for pass_index in 4:
		for row in range(1, ROWS):
			var width := gap * lerpf(1.0, SPREAD, float(row) / (ROWS - 1))
			for column in COLUMNS:
				var i := row * COLUMNS + column
				link(points, i - COLUMNS, i, fall, row == 1, 1.0)
				if column > 0:
					link(points, i - 1, i, width, false, 0.85)
		for i in range(COLUMNS, points.size()):
			var away := points[i] - axis
			var flat := Vector3(away.x, 0, away.z)
			if flat.length() < BODY_RADIUS:
				flat = flat.normalized() * BODY_RADIUS if flat.length() > 0.01 else back * BODY_RADIUS
			var behind := flat.dot(back)
			if behind < -0.02:
				flat += back * (-0.02 - behind)
			points[i] = Vector3(axis.x + flat.x, maxf(points[i].y, axis.y + 0.04), axis.z + flat.z)


func link(list: PackedVector3Array, a: int, b: int, length: float, pinned: bool, strength: float) -> void:
	var way := list[b] - list[a]
	var distance := way.length()
	if distance < 0.0001:
		return
	var fix := way * ((distance - length) / distance) * strength
	if pinned:
		list[b] -= fix
	else:
		list[a] += fix * 0.5
		list[b] -= fix * 0.5


func strand_rest(lock: int, joint: int) -> Vector3:
	var data: Dictionary = LOCKS[lock]
	var out := around(data.angle)
	var way: Vector2 = data.way.normalized()
	var reach: float = data.size * joint / (JOINTS - 1)
	var local: Vector3 = out * (data.out + way.x * reach) * PIXEL
	local.y = (data.high + head_bob() + way.y * reach) * PIXEL
	local += lean(3.0)
	return body.global_transform * local


func move_hair(delta: float) -> void:
	for lock in LOCKS.size():
		var length: float = LOCKS[lock].size * PIXEL / (JOINTS - 1)
		var first := lock * JOINTS
		strands[first] = strand_rest(lock, 0)
		for joint in range(1, JOINTS):
			var i := first + joint
			var point := strands[i]
			var travel := (point - strands_before[i]).limit_length(0.3)
			var air := travel / delta - breeze(point) * 1.4
			var push := -air * air.length() * HAIR_DRAG
			push += (strand_rest(lock, joint) - point) * lerpf(260.0, 110.0, float(joint) / (JOINTS - 1))
			push.y += sin(time * 17.0 + lock * 1.7 - joint) * minf(air.length(), 8.0) * 1.1
			strands_before[i] = point
			strands[i] = point + travel * 0.9 + push * delta * delta
			for pass_index in 2:
				link(strands, i - 1, i, length, true, 1.0)


func place(world: Vector3, back_to_local: Transform3D) -> Vector2:
	var local := back_to_local * world
	var tilt := NEAR_TILT if local.z > 0.0 else FAR_TILT
	return Vector2(local.x / PIXEL + FRAME.x * 0.5 + ORIGIN.x, TOP - local.y / PIXEL + local.z / PIXEL * tilt + ORIGIN.y)


func paint() -> void:
	canvas.fill(Color.TRANSPARENT)
	glow.fill(Color(0, 0, 0, 0))
	var suffix := ""
	if body.texture.resource_path.contains("_north"):
		suffix = "_north"
	elif body.texture.resource_path.contains("_south"):
		suffix = "_south"
	var to_local := body.global_transform.affine_inverse()
	var up := player.facing == "up"
	if up:
		paint_back()
		stamp("base" + suffix)
		paint_cape(to_local)
	else:
		paint_cape(to_local)
		stamp("base" + suffix)
	stamp("scarf")
	paint_hair(to_local, false)
	if not up:
		paint_ribbons(to_local)
	stamp("head")
	if not up:
		paint_hair(to_local, true)
		face.paint(self)
	paint_hat()
	if up:
		paint_ribbons(to_local)
	if player.small:
		shorten(CHILD_ROWS)
	if player.seated:
		shorten(SEAT_ROWS)
	picture.update(canvas)
	glow_picture.update(glow)


func stamp(layer: String) -> void:
	var armless := player.swinging and layer.begins_with("base") and IDLE_ARM.has(player.facing)
	var dyed: String = wears("scarf") if layer == "scarf" else (wears("cape") if layer.begins_with("base") else "")
	var key := "%s:%d:%s:%s:%s:%s:%s" % [layer, body.frame, body.flip_h, armless, dyed, player.small, player.lent]
	if not frames.has(key):
		var cell := Rect2i(Vector2i(body.frame % Player.COLUMNS, body.frame / Player.COLUMNS) * FRAME, FRAME)
		var pair: Array[Image] = [sheet(layer).get_region(cell), sheet(layer + "_glow").get_region(cell)]
		for image in pair:
			if armless:
				var arms := IDLE_ARM if body.frame % Player.COLUMNS < Player.IDLE_FRAMES else MOVING_ARM
				image.fill_rect(arms[player.facing], Color.TRANSPARENT)
			if body.flip_h:
				image.flip_x()
		if player.small and not player.lent and layer.begins_with("base"):
			take_bracelet(pair)
		if layer == "scarf":
			dye_scarf(pair[0])
		elif dyed != "":
			dye_shoulders(pair[0])
		frames[key] = pair
	var whole := Rect2i(Vector2i.ZERO, FRAME)
	canvas.blend_rect(frames[key][0], whole, ORIGIN)
	glow.blend_rect(frames[key][1], whole, ORIGIN)


func take_bracelet(pair: Array[Image]) -> void:
	pair[1].fill(Color.TRANSPARENT)
	for y in FRAME.y:
		for x in FRAME.x:
			var code := pair[0].get_pixel(x, y).to_html(false)
			if PLAIN.has(code) and pair[0].get_pixel(x, y).a > 0.5:
				pair[0].set_pixel(x, y, Color(PLAIN[code]))


## Takes rows out of the body and legs: everything above comes down, and the head keeps its size.
func shorten(rows: Array) -> void:
	for row: int in rows:
		var above := Rect2i(0, 0, CANVAS.x, ORIGIN.y + row)
		for image: Image in [canvas, glow]:
			image.blit_rect(image.get_region(above), Rect2i(Vector2i.ZERO, above.size), Vector2i.DOWN)


func dye_scarf(image: Image) -> void:
	var tones := Garments.colors(wears("scarf"))
	for y in FRAME.y:
		for x in FRAME.x:
			var before := image.get_pixel(x, y)
			if before.a > 0.5:
				var light := clampf(inverse_lerp(0.18, 0.78, before.get_luminance()), 0.0, 1.0) * (tones.size() - 1)
				image.set_pixel(x, y, tones[roundi(light)])


func dye_shoulders(image: Image) -> void:
	var tones := Garments.colors(wears("cape"))
	for y in SHOULDER_END:
		for x in FRAME.x:
			var before := image.get_pixel(x, y)
			if before.a > 0.5 and before.s > 0.2 and before.h > SHOULDER_HUES.x and before.h < SHOULDER_HUES.y:
				var light := before.get_luminance()
				image.set_pixel(x, y, tones[2] if light > 0.5 else (tones[0] if light > 0.36 else tones[1]))


## The drawing seen from behind has no body, since a cape always hid it. This is what shows without one.
func paint_back() -> void:
	var tones := Garments.colors(wears("cape") if wears("cape") else Wardrobe.START.cape)
	var from := ORIGIN + head_shift()
	for y in range(16, 28):
		var half := 4 if y == 16 else (5 if y < 23 else 4)
		for x in range(-half, half):
			var shade := 0 if x < -half + 2 else (1 if x < half - 2 else 2)
			var color: Color = [Color("fff3d0"), Color("f4dcb0"), Color("cda27f")][shade]
			if y < 21:
				color = tones[[2, 0, 1][shade]]
			elif y == 23:
				color = Color("6b2f2c")
			elif y == 27:
				color = Color("b98045")
			dot(from.x + 16 + x, from.y + y, color)


func head_shift() -> Vector2i:
	var where := "head:%d" % body.frame
	if not frames.has(where):
		var cell := Rect2i(Vector2i(body.frame % Player.COLUMNS, body.frame / Player.COLUMNS) * FRAME, FRAME)
		frames[where] = sheet("head").get_region(cell).get_used_rect().position - HEAD
	var moved: Vector2i = frames[where]
	return Vector2i(-moved.x, moved.y) if body.flip_h else moved


## The hat follows the head, and on top of that it sways: rows slide for the lean and columns for the slope,
## which turns it without ever breaking a pixel.
func paint_hat() -> void:
	var id: String = wears("head")
	if id == "":
		return
	var at := ORIGIN + head_shift() - Vector2i(0, Garments.HEADROOM)
	var pivot := Vector2(15.5 if not body.flip_h else 16.5, 20.0)
	var covered := {}
	for one: Array in hat_pixels(id):
		var spot: Vector2i = one[0]
		var above := pivot.y - spot.y
		var tip := maxf(above, 0.0) / 18.0
		var x := spot.x + roundi(above * hat.lean + tip * tip * hat.tip)
		var y := spot.y + roundi((x - pivot.x) * hat.lean - hat.lift)
		var place_on := at + Vector2i(x, y)
		dot(place_on.x, place_on.y, one[1])
		covered[place_on] = true
	# A thin shade under the edge, so that it looks worn and not glued on.
	for spot: Vector2i in covered:
		var under := spot + Vector2i.DOWN
		if not covered.has(under) and under.y < CANVAS.y and canvas.get_pixelv(under).a > 0.5:
			canvas.set_pixelv(under, canvas.get_pixelv(under).lerp(Color("2a1538"), 0.38))


func hat_pixels(id: String) -> Array:
	var view: int = {"down": 0, "up": 1, "side": 2}[player.facing]
	var key := "hat:%s:%d:%s" % [id, view, body.flip_h]
	if not frames.has(key):
		var image := sheet_of_hats().get_region(Rect2i(Vector2i(view, Garments.HATS.find(id)) * Garments.HAT, Garments.HAT))
		if body.flip_h:
			image.flip_x()
		var list := []
		for y in Garments.HAT.y:
			for x in Garments.HAT.x:
				if image.get_pixel(x, y).a > 0.5:
					list.append([Vector2i(x, y), image.get_pixel(x, y)])
		frames[key] = list
	return frames[key]


## The loose ends of the headband.
func paint_ribbons(to_local: Transform3D) -> void:
	if wears("head") != "banda":
		return
	for lock in LOCKS.size():
		if not LOCKS[lock].has("ribbon"):
			continue
		var first := lock * JOINTS
		for joint in JOINTS - 1:
			stroke(place(strands[first + joint], to_local), place(strands[first + joint + 1], to_local), RIBBON[lock % 2], RIBBON[lock % 2], 2)


func sheet_of_hats() -> Image:
	if not sheets.has("hats"):
		var image: Image = Garments.SHEET.get_image()
		image.convert(Image.FORMAT_RGBA8)
		sheets["hats"] = image
	return sheets["hats"]


func sheet(id: String) -> Image:
	if not sheets.has(id):
		var image: Image = (load(LAYERS + id + ".png") as Texture2D).get_image()
		image.convert(Image.FORMAT_RGBA8)
		sheets[id] = image
	return sheets[id]


func dot(x: int, y: int, color: Color, shine := Color.BLACK) -> void:
	if x > 0 and y > 0 and x < CANVAS.x - 1 and y < CANVAS.y - 1:
		canvas.set_pixel(x, y, color)
		glow.set_pixel(x, y, shine)


func paint_cape(to_local: Transform3D) -> void:
	if wears("cape") == "":
		return
	var tones := Garments.colors(wears("cape"))
	var pattern: String = Garments.ALL[wears("cape")].get("pattern", "")
	var spots := PackedVector2Array()
	for point in points:
		spots.append(place(point, to_local))
	var outside := player.facing != "down"
	for row in ROWS - 1:
		for column in COLUMNS - 1:
			var i := row * COLUMNS + column
			var normal := (points[i + 1] - points[i]).cross(points[i + COLUMNS] - points[i]).normalized()
			var shine := absf(normal.x * 0.75 - normal.z * 0.45) + absf(normal.y) * 0.25
			var color := tones[3] if not outside else tones[0]
			if outside and (column == 1 or column == 3) and row > 0:
				color = tones[4] if pattern == "stripes" and row % 2 == 0 else tones[1]
			elif outside and shine > 0.86:
				color = tones[2]
			elif not outside and (column == 0 or column == COLUMNS - 2):
				color = tones[0]
			if outside and pattern == "waves" and (row + column % 2) % 3 == 2:
				color = tones[2]
			if pattern == "torn" and row == ROWS - 2 and column % 2 == 0:
				continue
			fill(spots[i], spots[i + 1], spots[i + COLUMNS], color)
			fill(spots[i + 1], spots[i + COLUMNS + 1], spots[i + COLUMNS], color)
	var last := (ROWS - 1) * COLUMNS
	for column in COLUMNS - 1:
		if pattern != "torn":
			stroke(spots[last + column], spots[last + column + 1], tones[4], tones[4], 1)
	if outside or pattern == "embers":
		decorate(spots, pattern, tones)


## Small things sewn on the cloth: they move with it.
func decorate(spots: PackedVector2Array, pattern: String, tones: Array[Color]) -> void:
	if pattern == "embers":
		var last := (ROWS - 1) * COLUMNS
		for column in COLUMNS * 2:
			var at := spots[last + column / 2].lerp(spots[last + mini(column / 2 + 1, COLUMNS - 1)], 0.5 * (column % 2))
			var heat := 0.5 + 0.5 * sin(time * 5.0 + column * 1.9)
			dot(int(at.x), int(at.y), tones[4], tones[4] * (0.4 + heat * 0.6))
			if heat > 0.55:
				dot(int(at.x), int(at.y) - 1, tones[4].darkened(0.25), tones[4] * 0.4)
	elif pattern in ["stars", "petals"]:
		for i in range(COLUMNS, spots.size() - COLUMNS):
			var column := i % COLUMNS
			if (i * 7 + i / COLUMNS) % 3 or column == 0 or column == COLUMNS - 1:
				continue
			var at := Vector2i(spots[i])
			if pattern == "petals":
				dot(at.x, at.y, tones[4])
				dot(at.x + 1, at.y, tones[2])
			else:
				var twinkle := 0.5 + 0.5 * sin(time * 2.6 + i * 2.3)
				dot(at.x, at.y, Color("fff4c0"), Color("fff4c0") * twinkle * 0.7)


func fill(a: Vector2, b: Vector2, c: Vector2, color: Color) -> void:
	var area := (b - a).cross(c - a)
	if absf(area) < 0.02:
		stroke(a, c, color, color, 1)
		return
	var way := signf(area)
	var low := a.min(b).min(c).floor()
	var high := a.max(b).max(c).ceil()
	for y in range(int(low.y), int(high.y) + 1):
		for x in range(int(low.x), int(high.x) + 1):
			var p := Vector2(x + 0.5, y + 0.5)
			if (b - a).cross(p - a) * way >= -0.3 and (c - b).cross(p - b) * way >= -0.3 and (a - c).cross(p - c) * way >= -0.3:
				dot(x, y, color)


func stroke(a: Vector2, b: Vector2, from: Color, to: Color, width: int) -> void:
	var steps := maxi(int(ceilf(maxf(absf(b.x - a.x), absf(b.y - a.y)))), 1)
	for i in steps + 1:
		var t := float(i) / steps
		var p := a.lerp(b, t)
		for w in width:
			dot(floori(p.x - (width - 1) * 0.5) + w, floori(p.y), from if t < 0.5 else to)


func paint_hair(to_local: Transform3D, front: bool) -> void:
	for lock in LOCKS.size():
		if LOCKS[lock].has("front") != front or LOCKS[lock].has("ribbon"):
			continue
		var first := lock * JOINTS
		if front and player.facing == "side" and (to_local.basis * (strands[first] - body.global_position)).z < 0.0:
			continue
		for joint in JOINTS - 1:
			var a := place(strands[first + joint], to_local)
			var b := place(strands[first + joint + 1], to_local)
			var tone := HAIR_LIGHT if joint == 0 and lock % 3 == 0 else HAIR
			stroke(a, b, tone, HAIR_DARK if joint == JOINTS - 2 else HAIR, 3 - joint)
