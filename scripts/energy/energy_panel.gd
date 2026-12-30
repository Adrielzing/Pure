extends PanelContainer

const TOP := 172.0
const GLOW := Color("ffc94d")

@export var above: Control

var line: HBoxContainer
var energy: Energy


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	line = UiKit.row(8)
	line.alignment = BoxContainer.ALIGNMENT_END
	add_child(line)
	visible = false
	energy = get_tree().get_first_node_in_group("player").get_node("Energy")
	energy.changed.connect(refresh)
	get_tree().get_first_node_in_group("controls").changed.connect(refresh)
	above.visibility_changed.connect(place)
	above.resized.connect(place)


func refresh() -> void:
	visible = energy.owned and energy.equipped
	UiKit.clear(line)
	line.add_child(Medallion.make(Energy.ICON, Vector2(64, 64), GLOW).badge(Controls.key("energy")))
	line.add_child(UiKit.space(16))
	reset_size()
	place()


func place() -> void:
	offset_top = above.offset_top + above.size.y + 4.0 if above.visible else TOP
	reset_size()
