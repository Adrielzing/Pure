extends Control

const SHEET := preload("res://art/relics/relics.png")
const LANDSCAPES := preload("res://art/relics/eras.png")
const EYE := preload("res://art/relics/time_eye.png")
const POSTCARD := Vector2(56, 44)
const AMBER := Color("ffa62e")

var card: PanelContainer
var eye_picture: AtlasTexture
var eye_line: Control
var hint: HBoxContainer
var slots: HBoxContainer
var holding: VBoxContainer
var toast: PanelContainer
var toast_icon: TextureRect
var toast_name: Label
var toast_custom: Label
var motion: Tween
var shown_era := -1


func _ready() -> void:
	card = UiKit.box(UiKit.panel(24))
	card.position = Vector2(20, 20)
	var column := UiKit.column(10)
	card.add_child(column)
	eye_line = UiKit.row(10)
	column.add_child(eye_line)
	eye_picture = AtlasTexture.new()
	eye_picture.atlas = EYE
	eye_line.add_child(UiKit.picture(Vector2(44, 30), eye_picture))
	var heading := UiKit.text("OJO DEL TIEMPO", 19, AMBER)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	eye_line.add_child(heading)
	hint = UiKit.row(8)
	eye_line.add_child(hint)
	slots = UiKit.row(8)
	column.add_child(slots)
	holding = UiKit.column(4)
	column.add_child(holding)
	add_child(card)
	toast = UiKit.box(UiKit.panel(26))
	toast.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	toast.grow_horizontal = Control.GROW_DIRECTION_BOTH
	toast.grow_vertical = Control.GROW_DIRECTION_BEGIN
	toast.offset_bottom = -76
	toast.offset_top = -76
	var line := UiKit.row(18)
	toast.add_child(line)
	toast_icon = UiKit.picture(Vector2(96, 96))
	line.add_child(toast_icon)
	var words := UiKit.column(4)
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	line.add_child(words)
	toast_name = UiKit.text("", 26, UiKit.GOLD)
	words.add_child(toast_name)
	toast_custom = UiKit.text("", 17, UiKit.PAPER)
	words.add_child(toast_custom)
	toast.visible = false
	add_child(toast)


func picture_of(kind: String, era: int) -> AtlasTexture:
	var atlas := AtlasTexture.new()
	atlas.atlas = SHEET
	atlas.region = Rect2(era * Relic.CELL, Relic.ROWS[kind] * Relic.CELL, Relic.CELL, Relic.CELL)
	return atlas


func show_state(prepared: int, weapon: Relic, shield: Relic, open: bool, equipped: bool) -> void:
	eye_line.visible = equipped
	slots.visible = equipped
	card.visible = equipped or weapon != null or shield != null
	eye_picture.region = Rect2(132 if open else 44, 0, 44, 30)
	UiKit.clear(hint)
	hint.add_child(UiKit.key(Controls.key("eye")))
	hint.add_child(UiKit.text("cerrar" if open else "abrir", 16, UiKit.PAPER))
	UiKit.clear(slots)
	for era: int in Relic.CHOICES:
		slots.add_child(make_slot(era, era == prepared, prepared != shown_era))
	shown_era = prepared
	UiKit.clear(holding)
	if weapon:
		holding.add_child(held_line(weapon, "attack", "Atacar"))
	if shield:
		holding.add_child(held_line(shield, "defend", "Defender"))
	if weapon or shield:
		var drop := UiKit.row(10)
		drop.add_child(UiKit.key(Controls.key("inventory" if Controls.on_pad() else "drop")))
		drop.add_child(UiKit.text("Inventario (soltar)" if Controls.on_pad() else "Soltar", 15, Color(UiKit.PAPER, 0.7)))
		holding.add_child(drop)
	holding.visible = holding.get_child_count() > 0
	card.reset_size()


func held_line(relic: Relic, action: String, verb: String) -> PanelContainer:
	var box := UiKit.box(UiKit.slot(false, Color.WHITE, 6))
	var line := UiKit.row(12)
	box.add_child(line)
	line.add_child(UiKit.picture(Vector2(48, 48), picture_of(relic.kind, relic.era)))
	var words := UiKit.column(0)
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.add_child(UiKit.text(relic.form().name, 17, Relic.ERAS[relic.era].color))
	words.add_child(UiKit.text(verb, 14, Color(UiKit.PAPER, 0.7)))
	line.add_child(words)
	line.add_child(UiKit.key(Controls.key(action)))
	return box


func announce(relic: Relic) -> void:
	show_toast(picture_of(relic.kind, relic.era), relic.form().name, relic.form().custom)


func show_toast(picture: Texture2D, heading_text: String, details: String) -> void:
	toast_icon.texture = picture
	toast_name.text = heading_text
	toast_custom.text = details
	toast.reset_size()
	toast.visible = true
	toast.modulate.a = 1.0
	if motion:
		motion.kill()
	motion = create_tween()
	motion.tween_interval(3.0)
	motion.tween_property(toast, "modulate:a", 0.0, 0.4)
	motion.tween_callback(toast.hide)


func make_slot(era: int, active: bool, changed: bool) -> PanelContainer:
	var data: Dictionary = Relic.ERAS[era]
	var place: int = Relic.CHOICES.find(era)
	var box := UiKit.box(UiKit.slot(active, data.color, 9))
	var column := UiKit.column(4)
	box.add_child(column)
	var landscape := AtlasTexture.new()
	landscape.atlas = LANDSCAPES
	landscape.region = Rect2(Vector2(place * POSTCARD.x, 0), POSTCARD)
	var picture := UiKit.picture(POSTCARD * 2.0, landscape)
	picture.modulate = Color.WHITE if active else Color(0.5, 0.48, 0.62)
	column.add_child(picture)
	var line := UiKit.row(6)
	line.alignment = BoxContainer.ALIGNMENT_CENTER
	if not Controls.on_pad():
		line.add_child(UiKit.key(str(place + 1)))
	var words := UiKit.column(-4)
	words.add_child(UiKit.text(data.name, 16, data.color if active else Color(UiKit.PAPER, 0.6)))
	words.add_child(UiKit.text(data.year, 13, Color(UiKit.PAPER, 0.8 if active else 0.4)))
	for label: Label in words.get_children():
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	line.add_child(words)
	column.add_child(line)
	if active and changed:
		picture.modulate = Color(2.2, 2.2, 2.2)
		picture.create_tween().tween_property(picture, "modulate", Color.WHITE, 0.35)
	return box
