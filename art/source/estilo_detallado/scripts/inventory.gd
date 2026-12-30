class_name Inventory
extends Control

const GLOVE_ICON := preload("res://art/inventory/glove.png")
const EYE_ICON := preload("res://art/relics/time_eye.png")
const SLOTS := 5

var items: Array[Dictionary] = []
var slots: Array[Dictionary] = []
var selected := 0
var closing := false
var item_name: Label
var details: Label
var help: HBoxContainer
var showcase: PanelContainer
var portrait: TextureRect
var ages: HBoxContainer

@onready var player: Player = get_tree().get_first_node_in_group("player")
@onready var glove: Node3D = player.get_node("Glove")
@onready var eye: Node3D = player.get_node("TimeEye")
@onready var magnet: Magnet = player.get_node("Magnet")
@onready var timeline: Control = get_tree().get_first_node_in_group("timeline_panel")


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	var shade := ColorRect.new()
	shade.color = Color(UiKit.INK, 0.7)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	var card := UiKit.box(UiKit.panel(36))
	center.add_child(card)
	var column := UiKit.column(16)
	card.add_child(column)
	var title := UiKit.row(18)
	title.add_child(UiKit.rule(Color("7c4c22")))
	title.add_child(UiKit.text("INVENTARIO", 34, UiKit.GOLD))
	title.add_child(UiKit.rule(Color("7c4c22")))
	column.add_child(title)
	var row := UiKit.row(12)
	column.add_child(row)
	for i in SLOTS:
		row.add_child(make_slot(i))
	column.add_child(make_details())
	help = UiKit.row(8)
	help.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(help)
	get_tree().get_first_node_in_group("controls").changed.connect(refresh)


func _input(event: InputEvent) -> void:
	if closing or event.is_echo():
		return
	if visible:
		if event.is_action_pressed("inventory") or event.is_action_pressed("cancel"):
			close()
	elif event.is_action_pressed("inventory") and not get_tree().paused and not player.touching and not player.travelling and not player.swinging:
		open()


func _physics_process(_delta: float) -> void:
	if not visible or closing:
		return
	if Input.is_action_just_pressed("move_left"):
		select(wrapi(selected - 1, 0, SLOTS))
	elif Input.is_action_just_pressed("move_right"):
		select(wrapi(selected + 1, 0, SLOTS))
	elif Input.is_action_just_pressed("touch"):
		use_item()


func open() -> void:
	get_tree().paused = true
	Controls.stop_rumble()
	visible = true
	refresh()


func close() -> void:
	if closing:
		return
	closing = true
	visible = false
	# Let the closing press expire so the player does not also act on it.
	for i in 2:
		await get_tree().physics_frame
	get_tree().paused = false
	closing = false


func select(index: int) -> void:
	selected = index
	refresh()


func use_item() -> void:
	var action: Callable = items[selected].action
	if action.is_valid():
		action.call()
		Controls.rumble(0.3, 0.1, 0.08)
		refresh()


func collect_items() -> void:
	var eye_picture := AtlasTexture.new()
	eye_picture.atlas = EYE_ICON
	eye_picture.region = Rect2(132, 0, 44, 30)
	items = [
		ability("Guante de abstracción", "Toca un objeto con %s para cambiar sus propiedades." % Controls.key("touch"), GLOVE_ICON, glove),
		ability("Ojo del tiempo", "Ábrelo con %s: las reliquias que mires viajan a otra época." % Controls.key("eye"), eye_picture, eye),
	]
	if magnet.owned:
		items.append(ability("Guante magnético", "%s: atraer o repeler metal.   %s: cambiar polo.\nCon una tabla, %s la vuelve patineta." % [Controls.key("magnet"), Controls.key("pole"), Controls.key("ride")], magnet.icon(), magnet))
	else:
		items.append({"name": "???", "details": "Aún no has encontrado este objeto.", "icon": magnet.icon(), "state": "Falta", "on": false, "hidden": true, "verb": "", "action": Callable()})
	items.append(carried(eye.held, "Arma", "attack"))
	items.append(carried(eye.shield, "Escudo", "defend"))


func ability(title: String, about: String, picture: Texture2D, owner_node: Node) -> Dictionary:
	var on: bool = owner_node.equipped
	return {"name": title, "details": about, "icon": picture, "state": "Puesto" if on else "Guardado", "on": on, "hidden": false,
		"verb": "guardar" if on else "ponerse", "action": owner_node.equip.bind(not on)}


func carried(relic: Relic, title: String, action: String) -> Dictionary:
	if relic == null:
		return {"name": title, "details": "No llevas nada. Agarra una reliquia con %s." % Controls.key("touch"), "icon": null, "state": "Vacío", "on": false, "hidden": false, "verb": "", "action": Callable()}
	return {"name": relic.form().name, "details": "%s\n%s: %s" % [relic.form().custom, Controls.key(action), "atacar" if action == "attack" else "defender"],
		"relic": relic, "icon": timeline.picture_of(relic.kind, relic.era), "state": title, "on": true, "hidden": false, "verb": "soltar", "action": eye.drop_relic.bind(relic)}


func refresh() -> void:
	if not visible:
		return
	collect_items()
	for i in SLOTS:
		var item := items[i]
		var slot := slots[i]
		slot.box.add_theme_stylebox_override("panel", UiKit.slot(i == selected, UiKit.CYAN, 14))
		slot.icon.texture = item.icon
		slot.icon.modulate = shade_of(item)
		slot.state.text = item.state
		slot.state.add_theme_color_override("font_color", UiKit.CYAN if item.on else Color(UiKit.PAPER, 0.5))
	var current := items[selected]
	var relic: Relic = current.get("relic")
	var tint: Color = Relic.ERAS[relic.era].color if relic else UiKit.GOLD
	showcase.add_theme_stylebox_override("panel", UiKit.slot(current.on, tint, 12))
	portrait.texture = current.icon
	portrait.modulate = shade_of(current)
	item_name.text = current.name
	item_name.add_theme_color_override("font_color", tint)
	details.text = current.details
	UiKit.clear(ages)
	ages.visible = relic != null
	if relic:
		for era in Relic.ERAS.size():
			ages.add_child(make_age(relic, era))
	UiKit.clear(help)
	add_help(["Izq.", "Der."], "elegir")
	if current.verb:
		add_help([Controls.key("touch")], current.verb)
	add_help([Controls.key("inventory")], "cerrar")


func shade_of(item: Dictionary) -> Color:
	if item.hidden:
		return Color(0, 0, 0, 0.7)
	return Color.WHITE if item.on else Color(0.5, 0.5, 0.6, 0.6)


func add_help(keys: Array, what: String) -> void:
	for caption: String in keys:
		help.add_child(UiKit.key(caption))
	var label := UiKit.text(what, 16, Color(UiKit.PAPER, 0.8))
	label.custom_minimum_size.x = 84
	help.add_child(label)


func make_slot(index: int) -> PanelContainer:
	var box := UiKit.box(UiKit.slot(false, Color.WHITE, 14))
	box.mouse_filter = Control.MOUSE_FILTER_STOP
	box.custom_minimum_size.x = 150
	box.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseMotion and event.relative != Vector2.ZERO and selected != index:
			select(index)
		elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			select(index)
			use_item())
	var column := UiKit.column(4)
	box.add_child(column)
	var picture := UiKit.picture(Vector2(96, 96))
	column.add_child(picture)
	var state := UiKit.text("", 16, UiKit.PAPER)
	state.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(state)
	slots.append({"box": box, "icon": picture, "state": state})
	return box


func make_details() -> HBoxContainer:
	var line := UiKit.row(20)
	line.custom_minimum_size.y = 262
	showcase = UiKit.box(UiKit.slot(false, Color.WHITE, 12))
	showcase.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	portrait = UiKit.picture(Vector2(192, 192))
	showcase.add_child(portrait)
	line.add_child(showcase)
	var words := UiKit.column(8)
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(words)
	item_name = UiKit.text("", 28, UiKit.GOLD)
	words.add_child(item_name)
	details = UiKit.text("", 18, UiKit.PAPER)
	details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.add_child(details)
	ages = UiKit.row(8)
	words.add_child(ages)
	return line


func make_age(relic: Relic, era: int) -> PanelContainer:
	var active := era == relic.era
	var color: Color = Relic.ERAS[era].color
	var box := UiKit.box(UiKit.slot(active, color, 9))
	var column := UiKit.column(0)
	box.add_child(column)
	var picture := UiKit.picture(Vector2(96, 96), timeline.picture_of(relic.kind, era))
	picture.modulate = Color.WHITE if active else Color(0.45, 0.43, 0.58)
	column.add_child(picture)
	var label := UiKit.text(Relic.ERAS[era].name, 14, color if active else Color(UiKit.PAPER, 0.5))
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(label)
	return box
