class_name Pond
extends Node2D
## Depth goes down from the surface, at 0, to the sand. The carp is placed by its mouth, which is what the hook holds.

signal tick

const CARP := preload("res://art/story/carp.png")
const HOOK := preload("res://art/story/hook.png")
const FIN := preload("res://art/story/carp_fin.png")
const SMALL := preload("res://art/fishing/fish.png")
const SEA := preload("res://shaders/underwater.gdshader")
const SIZE := Vector2i(100, 68)
const MOUTH := Vector2(92, 35)
const EYE := Vector2(80, 28)
## Root of the side fin, in the drawing of the carp and in its own.
const ARM := Vector2(62, 39)
const ARM_ROOT := Vector2(20, 5)
## Where the point of the hook is in its drawing, from the knot of the line.
const POINT := Vector2(4, 12)
const FLOOR := 330.0
const INK := Color("2a1534")
## What grows at the bottom: drawing, place along the picture from 0 to 1, how deep in the sand, and if it is mirrored.
const GARDEN := [
	["rock_0", 0.02, 3, false], ["coral_2", 0.1, 2, false], ["coral_dome", 0.17, 6, false], ["coral_tubes", 0.3, 4, false], ["rock_1", 0.43, 5, false],
	["coral_1", 0.5, 4, true], ["rock_0", 0.74, 2, true], ["coral_0", 0.7, 6, false], ["coral_dome", 0.86, 8, true], ["coral_1", 0.93, 5, false], ["star", 0.37, 14, false], ["star", 0.62, 18, true],
]
const FRIENDS := ["ffd84a", "3a58c8"]
const PALE := Color("e6fbff")

var window: Control
var clock := 0.0
## Height of the water at the top of the picture.
var top := 0.0
var fish := Vector2(-90, 262)
var way := 1.0
var lean := 0.0
var beat := 6.0
var speed := 0.0
var gape := false
var hook := Vector2(0, -40)
var hook_shown := false
var caught := false
var tight := 0.0
## White that covers it all when it breaks the surface.
var foam := 0.0
var skipped := false
var bubbles: Array[Vector3] = []
var hum := Sfx.hum("reel")
var sea := ColorRect.new()
## Where the carp looks, and what is left of a blink.
var gaze := Vector2.ZERO
var blink := 0.0
var garden := {}


func _ready() -> void:
	add_child(hum)
	var paint := ShaderMaterial.new()
	paint.shader = SEA
	paint.set_shader_parameter("bed", FLOOR)
	sea.material = paint
	sea.show_behind_parent = true
	add_child(sea)
	for piece: Array in GARDEN:
		garden[piece[0]] = load("res://art/story/%s.png" % piece[0])
	top = floor_top()


func wide() -> float:
	return get_viewport_rect().size.x


func floor_top() -> float:
	return FLOOR + 24.0 - get_viewport_rect().size.y


func _physics_process(delta: float) -> void:
	clock += delta
	for i in range(bubbles.size() - 1, -1, -1):
		bubbles[i] += Vector3(sin(clock * 4.0 + i) * 0.25, -(16.0 + bubbles[i].z * 7.0) * delta, 0)
		if bubbles[i].y < 3.0:
			bubbles.remove_at(i)
	if randf() < delta * 0.7:
		breathe(1)
	look_around(delta)
	var paint: ShaderMaterial = sea.material
	sea.size = get_viewport_rect().size
	paint.set_shader_parameter("size", sea.size)
	paint.set_shader_parameter("top", roundf(top))
	paint.set_shader_parameter("clock", clock)
	queue_redraw()
	tick.emit()


## Its eye goes to the bait as soon as there is one.
func look_around(delta: float) -> void:
	var wanted := Vector2(cos(clock * 0.7), sin(clock * 0.9) * 0.6)
	if hook_shown and not caught:
		wanted = (bait() - fish).normalized() * Vector2(way, 1)
	gaze = gaze.lerp(wanted * 1.6, 1.0 - exp(-6.0 * delta))
	blink = maxf(blink - delta, 0.0)
	if blink <= 0.0 and not caught and randf() < delta * 0.35:
		blink = 0.14


func breathe(count: int) -> void:
	for i in count:
		bubbles.append(Vector3(fish.x + randf_range(-3, 5), fish.y + randf_range(-4, 3), randf_range(0.5, 2.6)))


# What happens


## From the calm swim to the surface. Pressing the button goes straight to the bite.
func play() -> void:
	await swim(Vector2(wide() * 0.62, 250), 62.0)
	await swim(Vector2(wide() * 0.8, 272), 40.0)
	await swim(Vector2(wide() * 0.3, 284), 46.0)
	await linger(0.7)
	await lower_hook()
	await doubt()
	await bite()
	await rise()


func still_calm() -> bool:
	if Input.is_action_just_pressed("touch"):
		skipped = true
	return not skipped


func swim(to: Vector2, pace: float) -> void:
	way = signf(to.x - fish.x)
	while still_calm() and fish.distance_to(to) > 3.0:
		await tick
		var delta := get_physics_process_delta_time()
		speed = move_toward(speed, minf(pace, fish.distance_to(to) * 1.6 + 8.0), 90.0 * delta)
		var step := fish.direction_to(to) * speed * delta
		fish += step
		lean = lerp_angle(lean, clampf(step.y / maxf(absf(step.x), 0.01), -0.45, 0.45) * way, 0.08)
		beat = 4.0 + speed * 0.13


func linger(seconds: float) -> void:
	beat = 3.5
	speed = 0.0
	while still_calm() and seconds > 0.0:
		await tick
		seconds -= get_physics_process_delta_time()
		lean = lerpf(lean, 0.0, 0.06)
		fish.y += sin(clock * 2.0) * 0.06


func lower_hook() -> void:
	hook_shown = true
	hook = Vector2(wide() * 0.64, top - 20.0)
	Sfx.ui("plop")
	var rest := 246.0
	while still_calm() and hook.y < rest - 1.0:
		await tick
		hook.y = lerpf(hook.y, rest, 0.035)
		hook.x = wide() * 0.64 + sin(clock * 1.6) * 4.0
		if hook.y > top + 30.0:
			way = 1.0
	hook.y = rest


## It comes near, backs away, and in the end hunger wins.
func doubt() -> void:
	await linger(0.6)
	await swim(bait() + Vector2(-40, 6), 38.0)
	await linger(0.8)
	var from := fish
	var clock_back := 0.0
	while still_calm() and clock_back < 0.7:
		await tick
		clock_back += get_physics_process_delta_time()
		fish = from.lerp(from + Vector2(-22, 5), smoothstep(0.0, 0.7, clock_back))
	await linger(0.9)


func bait() -> Vector2:
	return hook + POINT


func bite() -> void:
	way = 1.0
	gape = true
	beat = 14.0
	while fish.distance_to(bait()) > 4.0:
		await tick
		fish = fish.move_toward(bait(), 170.0 * get_physics_process_delta_time())
	caught = true
	gape = false
	Sfx.ui("bite")
	Controls.rumble(0.7, 0.5, 0.2)
	breathe(12)
	var hold := 0.0
	var spot := fish
	while hold < 0.55:
		await tick
		hold += get_physics_process_delta_time()
		tight = minf(hold * 3.0, 1.0)
		beat = 5.0
		fish = spot + Vector2(sin(clock * 40.0), cos(clock * 33.0)) * (1.0 - hold)


## The line pulls and the carp pulls back, less and less.
func rise() -> void:
	var middle := fish.x
	var time := 0.0
	var pull := 0.0
	beat = 20.0
	while fish.y > -14.0:
		await tick
		var delta := get_physics_process_delta_time()
		time += delta
		var fight := maxf(sin(time * 5.2), 0.0) * maxf(1.0 - time * 0.2, 0.0)
		pull = move_toward(pull, 128.0 * (1.0 - fight * 1.25), 420.0 * delta)
		fish.y -= pull * delta
		fish.x = middle + sin(time * 3.4) * 20.0 * minf(time, 1.0)
		lean = lerp_angle(lean, -PI * 0.5 + sin(time * 9.0) * 0.4, 0.14)
		top = lerpf(top, minf(floor_top(), fish.y - get_viewport_rect().size.y * 0.42), 0.09)
		Sfx.sustain(hum, true, 0.3, 0.9 + pull * 0.004)
		if randf() < 0.3:
			breathe(1)
		foam = smoothstep(46.0, -14.0, fish.y)
	hum.stop()


func leave() -> void:
	foam = 1.0
	var tween := window.create_tween()
	tween.tween_property(window, "modulate:a", 0.0, 0.28)
	tween.tween_callback(window.queue_free)


# How it looks


func _draw() -> void:
	var size := get_viewport_rect().size
	paint_shoal(size)
	paint_garden(size)
	for i in 10:
		paint_weed(size.x * fposmod(i * 0.173 + 0.05, 1.0), 40.0 + (i * 37) % 64, i)
	paint_friends(size)
	paint_line()
	paint_fish()
	paint_bubbles()
	paint_specks(size)
	paint_front(size)
	paint_foam(size)


## A school far away turns all at once, as one.
func paint_shoal(size: Vector2) -> void:
	for group in 2:
		var side := 1.0 if group == 0 else -1.0
		var pace := 11.0 + group * 6.0
		var middle := fposmod(clock * pace + group * 190.0, size.x + 160.0) - 80.0
		if side < 0.0:
			middle = size.x - middle
		for i in 11:
			var place := Vector2((i % 4) * 15.0 - 26.0 + (i * 7) % 9, (i / 4) * 10.0 + (i * 5) % 7)
			var spot := Vector2(middle, 168.0 + group * 44.0) + place + Vector2(0, sin(clock * 1.4 + place.x * 0.05) * 5.0)
			small_fish(spot - Vector2(0, top), side, Color("2f78a8") if group == 0 else Color("24608f"), Color("62b4cc"), clock * 9.0 + i, 0)


## Two neighbours with colors that come and go between the corals.
func paint_friends(size: Vector2) -> void:
	for i in 3:
		var turn := clock * 0.22 + i * 2.1
		var spot := Vector2(size.x * (0.5 + 0.44 * sin(turn)), 292.0 + sin(clock * 0.9 + i * 2.0) * 9.0 - i * 8.0 - top)
		small_fish(spot, signf(cos(turn) + 0.001), Color(FRIENDS[0]) if i != 1 else Color("f06a8a"), Color(FRIENDS[1]), clock * 11.0 + i, 1)


func small_fish(at: Vector2, side: float, color: Color, shine: Color, beating: float, detail: int) -> void:
	var spot := at.round()
	var half := 4 + detail
	for x in range(-half, half + 1):
		var high := roundf(sqrt(1.0 - pow(x / (half + 0.6), 2.0)) * (2.0 + detail))
		draw_rect(Rect2(spot + Vector2(x * side, -high), Vector2(1, high * 2.0)), color)
		draw_rect(Rect2(spot + Vector2(x * side, -high), Vector2(1, 1)), shine if detail == 0 else color.lightened(0.35))
		if detail == 1 and (x == 0 or x == 3):
			draw_rect(Rect2(spot + Vector2(x * side, -high), Vector2(1, high * 2.0)), shine)
	var flick := roundf(sin(beating))
	for x in 3 + detail:
		draw_rect(Rect2(spot + Vector2((-half - x) * side, -x + (flick if x > 1 else 0.0)), Vector2(1, x * 2 + 1)), shine if detail == 1 else color)
	if detail == 1:
		draw_rect(Rect2(spot + Vector2((half - 1) * side, -1), Vector2.ONE), INK)


func paint_garden(size: Vector2) -> void:
	for piece: Array in GARDEN:
		var picture: Texture2D = garden[piece[0]]
		var wide := picture.get_width()
		var spot := Vector2(size.x * piece[1] - wide * 0.5, FLOOR - 4.0 + piece[2] - picture.get_height() - top).round()
		if spot.y < size.y:
			draw_texture_rect(picture, Rect2(spot, Vector2(-wide if piece[3] else wide, picture.get_height())), false, Color(0.86, 0.95, 1.0))


## Ribbons of kelp: a stem that sways, with leaves by turns that catch the light on the upper side.
func paint_weed(x: float, high: float, kind: int) -> void:
	var dark := Color("1f6a5c") if kind % 3 else Color("5a4a7c")
	var light := Color("4cb87a") if kind % 3 else Color("9a7cc0")
	for y in range(0, int(high)):
		var sway := sin(clock * 1.2 + kind * 1.9 - y * 0.05) * y * 0.09
		var spot := Vector2(x + sway, FLOOR - 2.0 - y - top).round()
		draw_rect(Rect2(spot, Vector2(2, 1)), dark)
		if y % 9 == 5 and y < high - 4:
			var side := 1.0 if y % 18 == 5 else -1.0
			var long := lerpf(13.0, 5.0, y / high)
			for i in int(long):
				var rise := roundf(sin(i / long * 2.4) * 3.0 + sin(clock * 1.6 + y + i * 0.3))
				var thick := 1.0 + roundf(sin(i / long * PI) * 2.6)
				var leaf := spot + Vector2((i + 1) * side + (1.0 if side > 0.0 else 0.0), -rise)
				draw_rect(Rect2(leaf, Vector2(1, thick)), dark)
				draw_rect(Rect2(leaf, Vector2.ONE), light)


func paint_line() -> void:
	if not hook_shown:
		return
	var knot := hook - Vector2(5, 0) if not caught else fish + Vector2(-9, -11)
	var end := knot + Vector2(5, 0) if not caught else fish
	var start := Vector2(end.x + (18.0 if caught else 0.0) * tight, -4.0)
	var slack := (1.0 - tight) * 7.0
	var last := Vector2.INF
	for i in 25:
		var t := i / 24.0
		var spot := start.lerp(end, t) + Vector2(sin(t * PI) * slack * sin(clock * 0.9), -top)
		if last != Vector2.INF:
			draw_line(last, spot, Color(PALE, 0.95), 1.0)
		last = spot
	if not caught:
		draw_texture(HOOK, (knot - Vector2(0, top)).round())


## Cut in thin slices: the head stays and the body follows in a wave that grows towards the tail.
func paint_fish() -> void:
	var base := (fish - Vector2(0, top)).round()
	draw_set_transform(base, lean, Vector2(way, 1))
	var from := SIZE.x if gape else 0
	for x in SIZE.x:
		draw_texture_rect_region(CARP, Rect2(x - MOUTH.x, roundf(wave_at(x)) - MOUTH.y, 1, SIZE.y), Rect2(from + x, 0, 1, SIZE.y))
	paint_eye()
	var row := sin(clock * beat * 0.6) * 0.45 - 0.35
	draw_set_transform_matrix(Transform2D(lean, Vector2(way, 1), 0.0, base) * Transform2D(row * 1.0, ARM - MOUTH + Vector2(0, roundf(wave_at(ARM.x)))))
	draw_texture(FIN, -ARM_ROOT)
	draw_set_transform(Vector2.ZERO)


func wave_at(x: float) -> float:
	var loose := pow(1.0 - minf(x / MOUTH.x, 1.0), 1.5)
	return sin(clock * beat + x * 0.055) * loose * (9.0 if caught else 6.5)


## Big and round, with a golden rim. The fright of the hook leaves a tiny pupil.
func paint_eye() -> void:
	var at := EYE - MOUTH + Vector2(0, roundf(wave_at(EYE.x)))
	if blink > 0.0:
		draw_circle(at, 6.0, Color("ffba4e"))
		draw_rect(Rect2(at + Vector2(-5, 0), Vector2(10, 2)), INK)
		return
	draw_circle(at, 6.6, INK)
	draw_circle(at, 5.6, Color("fffaf0"))
	var pupil := at + gaze.round()
	if caught:
		draw_circle(at, 1.8, INK)
		return
	draw_circle(pupil, 4.0, Color("7a3a20"))
	draw_circle(pupil, 3.1, INK)
	draw_rect(Rect2(pupil + Vector2(0, -3), Vector2(2, 2)), Color.WHITE)
	draw_rect(Rect2(pupil + Vector2(-2, 1), Vector2.ONE), Color("ffd8a0"))


func paint_bubbles() -> void:
	for bubble in bubbles:
		var spot := Vector2(bubble.x, bubble.y - top).round()
		if bubble.z < 1.4:
			draw_rect(Rect2(spot, Vector2.ONE * 2), Color(PALE, 0.8))
			continue
		var side := roundf(bubble.z + 2.0)
		draw_rect(Rect2(spot + Vector2(1, 0), Vector2(side - 1, side + 1)), Color(PALE, 0.35))
		draw_rect(Rect2(spot + Vector2(0, 1), Vector2(side + 1, side - 1)), Color(PALE, 0.35))
		draw_rect(Rect2(spot + Vector2.ONE, Vector2.ONE), Color.WHITE)


func paint_specks(size: Vector2) -> void:
	for i in 40:
		var spot := Vector2(fposmod(i * 53.0 + clock * (2.0 + i % 3), size.x), fposmod(i * 31.0 - clock * 1.5 - top, size.y)).round()
		draw_rect(Rect2(spot, Vector2.ONE), Color(PALE, 0.18 + 0.2 * (i % 3)))


## Dark leaves and rocks close to the eye, that go down faster than the rest.
func paint_front(size: Vector2) -> void:
	var foot := size.y + (floor_top() - top) * 1.5
	if foot > size.y + 130.0:
		return
	var tone := Color("0e2a52")
	for i in 9:
		var left := i < 5
		var x := i * 11.0 - 6.0 if left else size.x - (i - 5) * 14.0 + 2.0
		var high := (118.0 - i * 17.0 if left else 104.0 - (i - 5) * 20.0) + (i * 13) % 17
		for y in range(0, int(high), 2):
			var sway := sin(clock * 0.9 + i * 1.3 - y * 0.035) * y * 0.1
			var thick := roundf(1.0 + 8.0 * sin(clampf(y / high, 0.0, 1.0) * 2.7 + 0.35))
			draw_rect(Rect2(Vector2(x + sway - thick * 0.5, foot - y).round(), Vector2(thick, 2)), tone)
			draw_rect(Rect2(Vector2(x + sway + thick * 0.5 - 1.0, foot - y).round(), Vector2(1, 2)), Color("1d4a7a"))


func paint_foam(size: Vector2) -> void:
	if foam <= 0.0:
		return
	for i in 60:
		var spot := Vector2(fposmod(i * 47.0, size.x), size.y * (1.2 - foam * 1.1) + (i * 29) % int(size.y))
		var round_ := foam * (9.0 + (i * 7) % 22)
		draw_circle(spot.round(), round_, Color("a8e4ec"))
		draw_circle(spot.round() - Vector2(1, 1), round_ - 1.5, Color.WHITE if i % 3 else PALE)
	if foam > 0.82:
		draw_rect(Rect2(Vector2.ZERO, size), Color(1, 1, 1, (foam - 0.82) / 0.18))
