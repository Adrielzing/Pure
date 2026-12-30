extends Control

const SHEET := preload("res://art/relics/relics.png")
const LOGOS := preload("res://art/relics/eras.png")
const EYE := preload("res://art/relics/time_eye.png")
const LOGO := Vector2(32, 32)

var card: VBoxContainer
var eye_picture: AtlasTexture
var eye_line: Control
var hint: HBoxContainer
var era_name: Label
var slots: HBoxContainer
var holding: HBoxContainer
var toast: PanelContainer
var toast_icon: TextureRect
var toast_name: Label
var toast_custom: Label
var motion: Tween
var shown_era := -1


func _ready() -> void:
	card = UiKit.column(4)
	card.position = Vector2(18, 14)
	slots = UiKit.row(-8)
	card.add_child(slots)
	eye_line = UiKit.row(10)
	card.add_child(eye_line)
	eye_line.add_child(UiKit.space(2))
	eye_picture = AtlasTexture.new()
	eye_picture.atlas = EYE
	eye_line.add_child(UiKit.picture(Vector2(44, 30), eye_picture))
	hint = UiKit.row(8)
	eye_line.add_child(hint)
	era_name = UiKit.outlined("", 30, UiKit.PAPER)
	era_name.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	eye_line.add_child(era_name)
	holding = UiKit.row(2)
	card.add_child(holding)
	add_child(card)
	toast = UiKit.box(UiKit.band(70, 14))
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
	toast_name = UiKit.outlined("", 38, UiKit.GOLD)
	words.add_child(toast_name)
	toast_custom = UiKit.outlined("", 26, UiKit.PAPER)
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
	era_name.text = Relic.ERAS[prepared].name
	era_name.add_theme_color_override("font_color", Relic.ERAS[prepared].color)
	UiKit.clear(slots)
	for era: int in Relic.CHOICES:
		slots.add_child(make_slot(era, era == prepared, prepared != shown_era))
	shown_era = prepared
	UiKit.clear(holding)
	for pair: Array in [[weapon, "attack"], [shield, "defend"]]:
		var relic: Relic = pair[0]
		if relic:
			holding.add_child(Medallion.make(picture_of(relic.kind, relic.era), Vector2(48, 48)).badge(Controls.key(pair[1])))
	holding.visible = holding.get_child_count() > 0
	card.reset_size()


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


func make_slot(era: int, active: bool, changed: bool) -> Medallion:
	var logo := AtlasTexture.new()
	logo.atlas = LOGOS
	logo.region = Rect2(Vector2(Relic.CHOICES.find(era) * LOGO.x, 0), LOGO)
	var medal := Medallion.make(logo, LOGO * 2.0, Relic.ERAS[era].color if active else Color.TRANSPARENT)
	medal.disc = false
	medal.tint = Color.WHITE if active else Color(0.5, 0.48, 0.62)
	if active and changed:
		medal.flash.call_deferred()
	return medal
