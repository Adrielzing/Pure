extends CanvasLayer
## Life of the boss, one piece per armour, and what breaks the one it wears.

const WIDTH := 560.0

var pieces: Array[ProgressBar] = []
var title: Label
var help: Label
var frame: VBoxContainer

@onready var boss: Boss = get_tree().get_first_node_in_group("boss")


func _ready() -> void:
	layer = 2
	process_mode = Node.PROCESS_MODE_ALWAYS
	frame = UiKit.column(6)
	frame.set_anchors_preset(Control.PRESET_CENTER_TOP)
	frame.offset_left = -WIDTH * 0.5
	frame.offset_right = WIDTH * 0.5
	frame.offset_top = 22
	add_child(frame)
	title = UiKit.outlined(Boss.NAME, 34, UiKit.GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	frame.add_child(title)
	var row := UiKit.row(6)
	frame.add_child(row)
	for i in Boss.ARMOURS.size():
		var piece := ProgressBar.new()
		piece.show_percentage = false
		piece.max_value = Boss.SHARE
		piece.custom_minimum_size = Vector2(0, 16)
		piece.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		piece.add_theme_stylebox_override("background", flat(UiKit.INK))
		piece.add_theme_stylebox_override("fill", flat(Boss.ARMOURS[i].color))
		row.add_child(piece)
		pieces.append(piece)
	help = UiKit.outlined("", 24, UiKit.PAPER)
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	frame.add_child(help)
	boss.changed.connect(refresh)
	get_tree().get_first_node_in_group("controls").changed.connect(refresh)
	refresh()


func flat(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = UiKit.INK
	style.set_border_width_all(3)
	return style


func _process(_delta: float) -> void:
	visible = not get_tree().paused and boss.mode != Boss.Mode.ASLEEP


func refresh() -> void:
	for i in pieces.size():
		pieces[i].value = clampi(boss.health - Boss.SHARE * (pieces.size() - 1 - i), 0, Boss.SHARE)
	help.text = advice()


func advice() -> String:
	if boss.mode == Boss.Mode.DEAD:
		return "¡Lo venciste! Las eras vuelven a estar en calma."
	if boss.mode == Boss.Mode.OPEN:
		return "¡Se rompió! Golpéalo con tu arma: %s" % Controls.key("attack")
	var ways := [
		"Toca una caja (%s) y hazla de hierro. Con el polo azul (%s), lánzasela con el imán (%s)." % [Controls.key("touch"), Controls.key("pole"), Controls.key("magnet")],
		"Con una tabla, elige la época Futuro (%s), abre el ojo (%s) y defiende (%s) para devolverle el disparo." % [Controls.key("era_next") if Controls.on_pad() else "3", Controls.key("eye"), Controls.key("defend")],
		"Mantén %s cerca de los faroles hasta juntar %d luces o más, y suéltala hacia él." % [Controls.key("energy"), Boss.LIGHTS],
		"Con una tabla y el polo azul (%s), sube a la patineta (%s), cruza la lava y embístelo." % [Controls.key("pole"), Controls.key("ride")],
	]
	return "%s: %s" % [boss.armour().name, ways[boss.stage]]
