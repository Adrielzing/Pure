class_name PlayerCloth
extends Sprite3D

const PIXEL := 1.0 / 24.0
const FRAME := Vector2i(32, 40)
const CANVAS := Vector2i(80, 60)
const ORIGIN := Vector2i(24, 14)
const TOP := 37.5
## The hanging arm in the idle frame. It is wiped while a weapon is swung, because TimeEye draws the moving one.
const IDLE_ARM := {"down": Rect2i(21, 21, 5, 9), "up": Rect2i(6, 18, 5, 12)}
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

const CAPE := Color("209089")
const CAPE_DARK := Color("175a70")
const CAPE_LIGHT := Color("52c9a0")
const CAPE_INSIDE := Color("153f61")
const HEM := Color("f2bd52")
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
]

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


func _ready() -> void:
	name = "Cloth"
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
		stamp("base" + suffix)
		paint_cape(to_local)
	else:
		paint_cape(to_local)
		stamp("base" + suffix)
	stamp("scarf")
	paint_hair(to_local, false)
	stamp("head")
	if not up:
		paint_hair(to_local, true)
	picture.update(canvas)
	glow_picture.update(glow)


func stamp(layer: String) -> void:
	var armless := player.swinging and layer.begins_with("base") and IDLE_ARM.has(player.facing)
	var key := "%s:%d:%s:%s" % [layer, body.frame, body.flip_h, armless]
	if not frames.has(key):
		var cell := Rect2i(Vector2i(body.frame % Player.COLUMNS, body.frame / Player.COLUMNS) * FRAME, FRAME)
		var pair: Array[Image] = [sheet(layer).get_region(cell), sheet(layer + "_glow").get_region(cell)]
		for image in pair:
			if armless:
				image.fill_rect(IDLE_ARM[player.facing], Color.TRANSPARENT)
			if body.flip_h:
				image.flip_x()
		frames[key] = pair
	var whole := Rect2i(Vector2i.ZERO, FRAME)
	canvas.blend_rect(frames[key][0], whole, ORIGIN)
	glow.blend_rect(frames[key][1], whole, ORIGIN)


func sheet(id: String) -> Image:
	if not sheets.has(id):
		var image: Image = (load(LAYERS + id + ".png") as Texture2D).get_image()
		image.convert(Image.FORMAT_RGBA8)
		sheets[id] = image
	return sheets[id]


func dot(x: int, y: int, color: Color) -> void:
	if x > 0 and y > 0 and x < CANVAS.x - 1 and y < CANVAS.y - 1:
		canvas.set_pixel(x, y, color)
		glow.set_pixel(x, y, Color.BLACK)


func paint_cape(to_local: Transform3D) -> void:
	var spots := PackedVector2Array()
	for point in points:
		spots.append(place(point, to_local))
	var outside := player.facing != "down"
	for row in ROWS - 1:
		for column in COLUMNS - 1:
			var i := row * COLUMNS + column
			var normal := (points[i + 1] - points[i]).cross(points[i + COLUMNS] - points[i]).normalized()
			var shine := absf(normal.x * 0.75 - normal.z * 0.45) + absf(normal.y) * 0.25
			var color := CAPE_INSIDE if not outside else CAPE
			if outside and (column == 1 or column == 3) and row > 0:
				color = CAPE_DARK
			elif outside and shine > 0.86:
				color = CAPE_LIGHT
			elif not outside and (column == 0 or column == COLUMNS - 2):
				color = CAPE
			fill(spots[i], spots[i + 1], spots[i + COLUMNS], color)
			fill(spots[i + 1], spots[i + COLUMNS + 1], spots[i + COLUMNS], color)
	var last := (ROWS - 1) * COLUMNS
	for column in COLUMNS - 1:
		stroke(spots[last + column], spots[last + column + 1], HEM, HEM, 1)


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
		if LOCKS[lock].has("front") != front:
			continue
		var first := lock * JOINTS
		if front and player.facing == "side" and (to_local.basis * (strands[first] - body.global_position)).z < 0.0:
			continue
		for joint in JOINTS - 1:
			var a := place(strands[first + joint], to_local)
			var b := place(strands[first + joint + 1], to_local)
			var tone := HAIR_LIGHT if joint == 0 and lock % 3 == 0 else HAIR
			stroke(a, b, tone, HAIR_DARK if joint == JOINTS - 2 else HAIR, 3 - joint)
