class_name ClockFace
extends PanelContainer
## A small window to the sky, with the sun or the moon on its way, and the hour under it.

const SIZE := Vector2i(36, 20)
const SCALE := 4.0
const HILL := 15
const SKY := [[0.0, "101838", "1e2a5c"], [5.0, "1c2450", "4a4484"], [6.3, "6a68b0", "ffb08c"], [8.0, "6cb8e8", "c8ecf4"], [16.0, "64b0e8", "d4ecec"], [18.8, "7c5ca4", "ff9c5c"], [20.3, "2c2860", "8c4c84"], [21.5, "101838", "1e2a5c"], [24.0, "101838", "1e2a5c"]]
const STARS := [Vector2i(5, 4), Vector2i(12, 7), Vector2i(17, 3), Vector2i(24, 6), Vector2i(31, 4), Vector2i(8, 11), Vector2i(28, 10)]
const RISE := 6.0
const SET := 20.0

var image := Image.create(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8)
var picture := ImageTexture.create_from_image(image)
var words := UiKit.text("", 26, UiKit.PAPER)
var painted := -1


func _ready() -> void:
	name = "Clock"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_stylebox_override("panel", UiKit.slot(false, UiKit.GOLD, 8))
	set_anchors_preset(Control.PRESET_TOP_RIGHT)
	grow_horizontal = Control.GROW_DIRECTION_BEGIN
	offset_left = -172
	offset_right = -172
	offset_top = 26
	var stack := UiKit.column(0)
	add_child(stack)
	stack.add_child(UiKit.picture(Vector2(SIZE) * SCALE, picture))
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stack.add_child(words)


func _process(_delta: float) -> void:
	var now := int(Daytime.minutes / 5.0)
	if now == painted:
		return
	painted = now
	words.text = "%s  %d:%02d" % [Daytime.phase(), now / 12, now % 12 * 5]
	paint()


func paint() -> void:
	var hour := Daytime.hour()
	var after := 1
	while SKY[after][0] < hour:
		after += 1
	var part := inverse_lerp(SKY[after - 1][0], SKY[after][0], hour)
	var high := Color(SKY[after - 1][1]).lerp(Color(SKY[after][1]), part)
	var low := Color(SKY[after - 1][2]).lerp(Color(SKY[after][2]), part)
	for y in SIZE.y:
		for x in SIZE.x:
			image.set_pixel(x, y, high.lerp(low, floorf(y / 3.0) * 3.0 / HILL))
	var by_day := hour >= RISE and hour < SET
	if hour >= 20.5 or hour < 5.5:
		for star: Vector2i in STARS:
			image.set_pixelv(star, Color("e8ecff"))
	var way := (hour - RISE) / (SET - RISE) if by_day else fposmod(hour - SET, 24.0) / (24.0 - SET + RISE)
	disc(Vector2(lerpf(3.0, SIZE.x - 4.0, way), HILL + 1.0 - sin(way * PI) * 11.0), by_day)
	var grass := Color("6aa84c").lerp(Color("1c3048"), 1.0 - high.get_luminance() * 1.4)
	for x in SIZE.x:
		for y in range(HILL + roundi(sin(x * 0.28) * 1.3), SIZE.y):
			image.set_pixel(x, y, grass if y > HILL + roundi(sin(x * 0.28) * 1.3) else grass.lightened(0.25))
	picture.update(image)


func disc(at: Vector2, is_sun: bool) -> void:
	for y in range(int(at.y) - 4, int(at.y) + 5):
		for x in range(int(at.x) - 4, int(at.x) + 5):
			if not Rect2i(Vector2i.ZERO, SIZE).has_point(Vector2i(x, y)):
				continue
			var away := Vector2(x, y).distance_to(at.round())
			if is_sun and away < 3.4:
				image.set_pixel(x, y, Color("fff6c0") if away < 2.0 else Color("ffc848"))
			elif not is_sun and away < 3.4 and Vector2(x, y).distance_to(at.round() + Vector2(2, -1)) > 2.6:
				image.set_pixel(x, y, Color("f4f0d8"))
