extends PanelContainer

const POLES := [Color("ff5a4d"), Color("5aa2ff")]

var line: HBoxContainer
var magnet: Magnet


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	line = UiKit.row(8)
	add_child(line)
	visible = false
	magnet = get_tree().get_first_node_in_group("player").get_node("Magnet")
	magnet.changed.connect(refresh)
	get_tree().get_first_node_in_group("controls").changed.connect(refresh)


func refresh() -> void:
	visible = magnet.owned and magnet.equipped
	UiKit.clear(line)
	var actions := UiKit.column(6)
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	line.add_child(actions)
	add_action(actions, "pole", "Polo")
	add_action(actions, "ride", "Bajar" if magnet.player.riding else "Patineta")
	var pole: Color = POLES[0 if magnet.pole == Magnet.ATTRACT else 1]
	line.add_child(Medallion.make(magnet.icon(), Vector2(64, 64), pole).badge(Controls.key("magnet")))
	line.add_child(UiKit.space(16))
	reset_size()


func add_action(column: VBoxContainer, action: String, what: String) -> void:
	var row := UiKit.row(8)
	row.alignment = BoxContainer.ALIGNMENT_END
	row.add_child(UiKit.outlined(what, 26, UiKit.PAPER))
	row.add_child(UiKit.key(Controls.key(action)))
	column.add_child(row)
