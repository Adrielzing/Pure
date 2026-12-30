class_name Medallion
extends Control

const DISC := preload("res://art/ui/medallion.png")
const RING := preload("res://art/ui/medallion_ring.png")
const EDGE := preload("res://art/ui/medallion_edge.png")
const CELL := 42.0

var icon: Texture2D
var icon_size := Vector2.ZERO
var ring := Color.TRANSPARENT
var tint := Color.WHITE
var disc := true


static func make(picture: Texture2D, side: Vector2, ring_color := Color.TRANSPARENT, pixels := 2) -> Medallion:
	var medal := Medallion.new()
	medal.icon = picture
	medal.icon_size = side
	medal.ring = ring_color
	medal.custom_minimum_size = Vector2.ONE * CELL * pixels
	medal.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	medal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	medal.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	medal.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	return medal


func _draw() -> void:
	var whole := Rect2(Vector2.ZERO, custom_minimum_size)
	if ring.a > 0.0:
		draw_texture_rect(EDGE, whole, false)
		draw_texture_rect(RING, whole, false, ring)
	if disc:
		draw_texture_rect(DISC, whole, false)
	if icon:
		draw_texture_rect(icon, Rect2(((custom_minimum_size - icon_size) * 0.5).round(), icon_size), false, tint)


func badge(caption: String) -> Medallion:
	var cap := UiKit.key(caption)
	cap.resized.connect(hang.bind(cap))
	add_child(cap)
	hang(cap)
	return self


func hang(cap: Control) -> void:
	var short := cap.size.x < custom_minimum_size.x * 0.6
	cap.position.x = custom_minimum_size.x - cap.size.x + 4 if short else (custom_minimum_size.x - cap.size.x) * 0.5
	cap.position.y = custom_minimum_size.y - cap.size.y + 2


func flash() -> void:
	modulate = Color(2.2, 2.2, 2.2)
	create_tween().tween_property(self, "modulate", Color.WHITE, 0.35)
