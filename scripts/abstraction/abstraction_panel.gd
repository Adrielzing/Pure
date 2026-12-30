extends Control

const INK := Color("1c1430")
const PAPER := Color("f3e3c0")
const CYAN := Color("6ff5e8")
const GOLD := Color("ffd35a")

var card: PanelContainer
var title: Label
var rows: VBoxContainer
var help: Label
var prompt: PanelContainer
var prompt_key: Control
var prompt_line: HBoxContainer
var prompt_text: Label
var shown_prompt := ""
var motion: Tween


func _ready() -> void:
	card = framed(Color(INK, 0.93), GOLD, 22)
	card.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	card.custom_minimum_size = Vector2(470, 0)
	card.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	card.grow_vertical = Control.GROW_DIRECTION_BOTH
	card.offset_right = -56
	card.offset_left = -56
	card.visible = false
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	card.add_child(column)
	column.add_child(text("ABSTRACCIÓN", 24, CYAN))
	title = text("", 46, GOLD)
	column.add_child(title)
	var bar := ColorRect.new()
	bar.color = GOLD
	bar.custom_minimum_size.y = 2
	column.add_child(bar)
	rows = VBoxContainer.new()
	rows.add_theme_constant_override("separation", 6)
	column.add_child(rows)
	help = text("", 22, Color(PAPER, 0.7))
	column.add_child(help)
	update_help()
	get_tree().get_first_node_in_group("controls").changed.connect(update_help)
	add_child(card)
	prompt = UiKit.box(UiKit.band(60, 10))
	prompt.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	prompt.grow_horizontal = Control.GROW_DIRECTION_BOTH
	prompt.grow_vertical = Control.GROW_DIRECTION_BEGIN
	prompt.offset_bottom = -110
	prompt.offset_top = -110
	prompt_line = UiKit.row(12)
	prompt.add_child(prompt_line)
	prompt_text = UiKit.outlined("", 28, PAPER)
	prompt_line.add_child(prompt_text)
	prompt.visible = false
	add_child(prompt)


func update_help() -> void:
	help.text = "Arriba / abajo: elegir      Izq. / der.: cambiar\n%s: original      %s: soltar" % [Controls.key("restore"), Controls.key("touch")]


func framed(fill: Color, border: Color, margin: int) -> PanelContainer:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(3)
	style.set_content_margin_all(margin)
	style.shadow_color = Color(0, 0, 0, 0.35)
	style.shadow_size = 6
	style.anti_aliasing = false
	var box := PanelContainer.new()
	box.add_theme_stylebox_override("panel", style)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return box


func text(content: String, size_px: int, color: Color) -> Label:
	var label := Label.new()
	label.text = content
	label.add_theme_font_size_override("font_size", size_px)
	label.add_theme_color_override("font_color", color)
	return label


func show_prompt(message: String) -> void:
	prompt.visible = message != ""
	if prompt.visible and message != shown_prompt:
		var parts := message.split("   ", false, 1)
		if prompt_key:
			prompt_key.free()
		prompt_key = UiKit.key(parts[0])
		prompt_line.add_child(prompt_key)
		prompt_line.move_child(prompt_key, 0)
		prompt_text.text = parts[1] if parts.size() > 1 else ""
		prompt.reset_size()
	shown_prompt = message


func open(target: Abstractable, selected: int) -> void:
	title.text = target.title
	refresh(target, selected)
	card.visible = true
	card.modulate.a = 0.0
	animate(1.0)


func close() -> void:
	animate(0.0)
	motion.tween_callback(card.hide)


func animate(alpha: float) -> void:
	if motion:
		motion.kill()
	motion = create_tween()
	motion.tween_property(card, "modulate:a", alpha, 0.18)


func refresh(target: Abstractable, selected: int) -> void:
	for row in rows.get_children():
		rows.remove_child(row)
		row.queue_free()
	var list := target.active_properties()
	for i in list.size():
		rows.add_child(make_row(list[i], i == selected))


func make_row(property: Dictionary, active: bool) -> PanelContainer:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(CYAN, 0.16) if active else Color(1, 1, 1, 0.03)
	style.border_color = CYAN
	style.border_width_left = 4 if active else 0
	style.set_content_margin_all(9)
	style.content_margin_left = 14
	var box := PanelContainer.new()
	box.add_theme_stylebox_override("panel", style)
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 10)
	box.add_child(line)
	var label := text(property.label, 28, PAPER)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(label)
	var choice: Dictionary = property.options[property.index]
	line.add_child(text("<", 30, CYAN if active else Color(PAPER, 0.25)))
	if choice.has("swatch"):
		var swatch := ColorRect.new()
		swatch.color = choice.swatch
		swatch.custom_minimum_size = Vector2(20, 20)
		swatch.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		line.add_child(swatch)
	var current := text(choice.label, 30, GOLD if active else PAPER)
	current.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	current.custom_minimum_size.x = 112 if choice.has("swatch") else 142
	line.add_child(current)
	line.add_child(text(">", 30, CYAN if active else Color(PAPER, 0.25)))
	return box
