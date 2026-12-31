class_name TalkBox
extends PanelContainer
## What a neighbour says, letter by letter, and what can be asked.

const WIDE := 1080.0
const HIGH := 212.0
const FOOT := 92.0

var title := UiKit.text("", 34, UiKit.GOLD)
var words := UiKit.text("", 32, UiKit.PAPER)
var list := UiKit.column(0)


func _ready() -> void:
	name = "TalkBox"
	add_theme_stylebox_override("panel", UiKit.panel(26))
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	offset_left = -WIDE * 0.5
	offset_right = WIDE * 0.5
	offset_top = -FOOT - HIGH
	offset_bottom = -FOOT
	var line := UiKit.row(24)
	var column := UiKit.column(6)
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	column.add_child(title)
	column.add_child(words)
	line.add_child(column)
	line.add_child(list)
	add_child(line)
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.2)


func show_name(who: String) -> void:
	title.text = who


func write(what: String) -> void:
	words.text = what
	words.visible_characters = 0


## -1 shows it all.
func reveal(count: int) -> void:
	words.visible_characters = count


## Every choice keeps its place; the ones already heard are dimmer.
func offer(names: Array, chosen: int, heard: Dictionary) -> void:
	UiKit.clear(list)
	for i in names.size():
		var color := UiKit.GOLD if i == chosen else Color(UiKit.PAPER, 0.5 if heard.has(i) else 0.9)
		var label := UiKit.text(("> " if i == chosen else "   ") + names[i], 30, color)
		label.custom_minimum_size.x = 330
		list.add_child(label)
