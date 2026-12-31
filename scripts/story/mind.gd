class_name Mind
extends Control
## What is seen on touching a thing with the glove: the pieces that make it up, around the reason that holds them.

const ICONS := preload("res://art/story/pieces.png")
const APPLE := preload("res://art/story/apple_big.png")
const FONT := preload("res://art/fonts/Jersey15.ttf")
const SIDE := 22
const BIG := 5.0
const NAMES := ["Color", "Forma", "Tamaño", "Materia"]
const SPOTS := [Vector2(-430, -120), Vector2(430, -120), Vector2(-430, 110), Vector2(430, 110)]
const WATER := 4
const CYAN := Color("8ffff2")

## 0 is the whole thing, 1 its pieces in order and more than that, pieces that go away.
var spread := 0.0
## How well the reason holds them.
var bond := 1.0
var trembling := 0.0
var values := ["rojo", "redonda", "pequeño", "fruta"]
var wet := false
var clock := 0.0
var stars: Array[Vector3] = []


static func open(parent: Node) -> Mind:
	var mind := Mind.new()
	mind.name = "Mind"
	mind.set_anchors_preset(Control.PRESET_FULL_RECT)
	mind.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mind.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mind.modulate.a = 0.0
	parent.add_child(mind)
	parent.move_child(mind, 0)
	mind.create_tween().tween_property(mind, "modulate:a", 1.0, 0.5)
	return mind


func _ready() -> void:
	for i in 110:
		stars.append(Vector3(randf(), randf(), randf()))


func close() -> void:
	name = "OldMind"
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.4)
	tween.tween_callback(queue_free)


func to(new_spread: float, new_bond: float, time: float) -> void:
	var tween := create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "spread", new_spread, time)
	tween.tween_property(self, "bond", new_bond, time)


func _process(delta: float) -> void:
	clock += delta
	queue_redraw()


func middle() -> Vector2:
	return Vector2(size.x * 0.5, size.y * 0.34)


func place_of(i: int) -> Vector2:
	var sway := Vector2(sin(clock * 0.9 + i * 1.7), cos(clock * 1.1 + i * 2.3)) * lerpf(5.0, 13.0, clampf(spread - 1.0, 0.0, 1.0))
	var shake := Vector2(randf_range(-1, 1), randf_range(-1, 1)) * trembling * 9.0
	return middle() + SPOTS[i] * spread + (sway * minf(spread, 1.0) + shake).snappedf(BIG * 0.5)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.055, 0.035, 0.12, 0.93))
	for star in stars:
		var shine := 0.25 + 0.5 * absf(sin(clock * (0.4 + star.z) + star.x * 40.0))
		draw_rect(Rect2((Vector2(star.x, star.y) * size).snappedf(4.0), Vector2.ONE * (4.0 if star.z < 0.85 else 8.0)), Color(UiKit.PAPER if star.z < 0.6 else CYAN, shine))
	var shown := smoothstep(0.12, 0.6, spread)
	for i in 4:
		link(middle(), place_of(i), shown * bond)
	core(shown)
	for i in 4:
		piece(i, shown)
	if shown < 1.0:
		var wide := Vector2(APPLE.get_size()) * BIG * (1.0 + sin(clock * 2.0) * 0.015)
		draw_texture_rect(APPLE, Rect2(middle() - wide * 0.5, wide), false, Color(1, 1, 1, 1.0 - shown))


## Beads of light that run from the reason to each piece.
func link(from: Vector2, to_point: Vector2, strength: float) -> void:
	if strength < 0.02:
		return
	var count := int(from.distance_to(to_point) / 18.0)
	for i in range(3, count - 3):
		var run := fposmod(float(i) / count - clock * 0.35, 0.25) * 4.0
		draw_rect(Rect2(from.lerp(to_point, float(i) / count).snappedf(4.0) - Vector2.ONE * 4.0, Vector2.ONE * 8.0), Color(CYAN, strength * (0.25 + 0.75 * run)))


func core(shown: float) -> void:
	if shown <= 0.0:
		return
	var tone := Color("6a6480").lerp(UiKit.GOLD, bond)
	var beat := 1.0 + sin(clock * 3.0) * 0.08 * bond
	for ring: Array in [[13, 0.16], [10, 0.4], [7, 1.0]]:
		diamond(middle(), int(ring[0] * beat), Color(tone, ring[1] * shown))
	words("?", middle() + Vector2(0, 17), 54, Color(UiKit.INK, shown))
	words("Razón", middle() + Vector2(0, 112), 36, Color(tone, smoothstep(0.55, 0.85, spread)))


## A rhombus of square steps.
func diamond(at: Vector2, reach: int, color: Color) -> void:
	for row in range(-reach, reach + 1):
		var half := (reach - absi(row)) * 5.0 + 2.5
		draw_rect(Rect2(at + Vector2(-half, row * 5.0 - 2.5), Vector2(half * 2.0, 5.0)), color)


func piece(i: int, shown: float) -> void:
	if shown <= 0.0:
		return
	var at := place_of(i)
	var column := WATER if i == 3 and wet else i
	var wide := Vector2.ONE * SIDE * BIG
	draw_texture_rect_region(ICONS, Rect2(at - wide * 0.5, wide), Rect2(column * SIDE, 0, SIDE, SIDE), Color(1, 1, 1, shown))
	words("%s: %s" % [NAMES[i], "agua" if i == 3 and wet else values[i]], at + Vector2(0, 88), 34, Color(UiKit.PAPER, smoothstep(0.55, 0.85, spread)))


func words(what: String, at: Vector2, tall: int, color: Color) -> void:
	var wide := FONT.get_string_size(what, HORIZONTAL_ALIGNMENT_LEFT, -1, tall).x
	draw_string(FONT, at - Vector2(wide * 0.5, 0), what, HORIZONTAL_ALIGNMENT_LEFT, -1, tall, color)
