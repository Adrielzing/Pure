class_name Gifts
extends HBoxContainer
## The four gifts of the old families, and a small row that shows which ones have been read about.

const SHEET := preload("res://art/story/gifts.png")
## Same order as the sheet drawn by tools/make_story_art.gd.
const ICONS := ["ojo", "ojo_cerrado", "iman", "destello", "guante", "arbol", "manzana", "espada", "rama", "pan", "sopa", "hielo", "iman_azul"]
## By the book that tells of each one.
const ALL := {
	"abuela": {"icon": "guante", "name": "El guante", "state": "En nuestra casa"},
	"ojo": {"icon": "ojo", "name": "El Ojo del Tiempo", "state": "Perdido"},
	"iman": {"icon": "iman", "name": "Las piedras", "state": "Perdidas"},
	"destello": {"icon": "destello", "name": "El Destello", "state": "Perdido"},
}
const SIDE := 64.0

var slots := {}


static func icon(id: String) -> AtlasTexture:
	var atlas := AtlasTexture.new()
	atlas.atlas = SHEET
	atlas.region = Rect2(ICONS.find(id) * 32, 0, 32, 32)
	return atlas


func _ready() -> void:
	name = "Gifts"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", 10)
	position = Vector2(26, 22)
	for id: String in ALL:
		var frame := UiKit.box(UiKit.slot(false, UiKit.GOLD, 8))
		var picture := UiKit.picture(Vector2.ONE * SIDE, icon(ALL[id].icon))
		picture.modulate = Color(0.05, 0.03, 0.1, 0.75)
		picture.pivot_offset = Vector2.ONE * SIDE * 0.5
		frame.add_child(picture)
		add_child(frame)
		slots[id] = picture


func reveal(id: String, sudden := false) -> void:
	var picture: TextureRect = slots[id]
	picture.modulate = Color.WHITE
	if sudden:
		return
	Sfx.ui("pickup_big")
	picture.scale = Vector2.ONE * 1.7
	picture.create_tween().tween_property(picture, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
