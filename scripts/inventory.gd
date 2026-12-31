class_name Inventory
extends Overlay

const GLOVE_ICON := preload("res://art/inventory/glove.png")
const EYE_ICON := preload("res://art/relics/time_eye.png")
const SLOTS := 10
const CARRIED := 7
const WEAR := ["head", "cape", "scarf"]
const ABILITIES := 5
const WIDTH := 580.0
const FADE := 0.25
const PLACES := {"aldea": "Aldea", "lago": "Lago", "cerezo": "Cerezos", "nevado": "Nieve", "desierto": "Desierto", "fragua": "Fragua", "ruinas": "Ruinas"}
## Where the camera goes for each piece: height, zoom and the side the traveler shows.
const GAZE := {"head": [1.5, 0.27, Vector2.DOWN], "cape": [0.95, 0.36, Vector2.UP], "scarf": [1.12, 0.27, Vector2.DOWN]}
const DIM := Color(0.42, 0.4, 0.55, 0.8)

var items: Array[Dictionary] = []
var medals: Array[Medallion] = []
var selected := 0
var item_name: Label
var item_state: Label
var details: Label
var ages: HBoxContainer
var posed := ""
var old_way := Vector2.DOWN
var bounce: Tween

@onready var glove: Node3D = player.get_node("Glove")
@onready var eye: Node3D = player.get_node("TimeEye")
@onready var magnet: Magnet = player.get_node("Magnet")
@onready var energy: Energy = player.get_node("Energy")
@onready var fishing: Fishing = player.get_node("Fishing")
@onready var timeline: Control = get_tree().get_first_node_in_group("timeline_panel")


func _ready() -> void:
	visible = false
	dress()
	place(UiKit.text("Inventario", 92, UiKit.GOLD), Vector2(LEFT, 96))
	var groups := UiKit.row(34)
	place(groups, Vector2(LEFT - 10, 245))
	groups.add_child(make_group("Habilidades", 0, ABILITIES))
	groups.add_child(make_group("Equipo", ABILITIES, CARRIED))
	groups.add_child(make_group("Ropa", CARRIED, SLOTS))
	var words := UiKit.column(10)
	words.custom_minimum_size.x = WIDTH
	place(words, Vector2(LEFT, 410))
	item_name = UiKit.text("", 50, UiKit.GOLD)
	words.add_child(item_name)
	item_state = UiKit.text("", 28, UiKit.CYAN)
	words.add_child(item_state)
	details = UiKit.text("", 30, UiKit.PAPER)
	details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.add_child(details)
	ages = UiKit.row(8)
	words.add_child(ages)
	get_tree().get_first_node_in_group("controls").changed.connect(refresh)


func _input(event: InputEvent) -> void:
	if closing or event.is_echo():
		return
	if visible:
		if event.is_action_pressed("inventory") or event.is_action_pressed("cancel"):
			close()
	elif event.is_action_pressed("inventory") and not get_tree().paused and not player.small and not player.touching and not player.travelling and not player.swinging:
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
	elif items[selected].has("slot") and (Input.is_action_just_pressed("move_up") or Input.is_action_just_pressed("move_down")):
		Wardrobe.change(items[selected].slot, 1 if Input.is_action_just_pressed("move_down") else -1)
		Sfx.ui("ui_accept")
		show_off()
		refresh()


func gaze() -> Vector2:
	var slot := worn_slot()
	return Vector2(GAZE[slot][0], GAZE[slot][1]) if slot else super()


func worn_slot() -> String:
	return items[selected].get("slot", "") if not closing and selected < items.size() else ""


## The traveler turns to show the chosen piece and goes back to how he was on leaving it.
func pose() -> void:
	var slot := worn_slot()
	if not staged or slot == posed:
		return
	if posed == "":
		var way := player.look_direction()
		old_way = Vector2(way.x, way.z)
	posed = slot
	player.turn(GAZE[slot][2] if slot else old_way)
	player.sprite.frame = Player.ROWS[player.facing] * Player.COLUMNS


## A small hop of the drawing when something is put on.
func show_off() -> void:
	if not staged:
		return
	if bounce:
		bounce.kill()
	var cloth: Node3D = player.sprite.get_node("Cloth")
	cloth.scale = Vector3(1.07, 0.94, 1.0)
	bounce = create_tween()
	bounce.tween_property(cloth, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func open() -> void:
	enter(FADE)
	refresh()


func close() -> void:
	if closing:
		return
	closing = true
	pose()
	await leave(FADE)
	get_tree().paused = false
	closing = false


func select(index: int) -> void:
	if index != selected:
		Sfx.ui("ui_move")
	selected = index
	refresh()


func use_item() -> void:
	var action: Callable = items[selected].action
	if action.is_valid():
		action.call()
		if items[selected].has("slot"):
			show_off()
		Sfx.ui("ui_accept")
		Controls.rumble(0.3, 0.1, 0.08)
		refresh()
		medals[selected].flash()


func collect_items() -> void:
	var eye_picture := AtlasTexture.new()
	eye_picture.atlas = EYE_ICON
	eye_picture.region = Rect2(132, 0, 44, 30)
	eye_picture.margin = Rect2(2, 9, 4, 18)
	items = [
		ability("Guante de abstracción", "Toca un objeto con %s para cambiar sus propiedades." % Controls.key("touch"), GLOVE_ICON, glove),
		ability("Ojo del tiempo", "Ábrelo con %s: las reliquias que mires viajan a otra época." % Controls.key("eye"), eye_picture, eye),
	]
	if magnet.owned:
		items.append(ability("Guante magnético", "%s: atraer o repeler metal.   %s: cambiar polo.\nCon una tabla, %s la vuelve patineta." % [Controls.key("magnet"), Controls.key("pole"), Controls.key("ride")], magnet.icon(), magnet))
	else:
		items.append({"name": "???", "details": "Aún no has encontrado este objeto.", "icon": magnet.icon(), "state": "Falta", "on": false, "hidden": true, "verb": "", "action": Callable()})
	if energy.owned:
		items.append(ability("Esfera de energía", "Mantén %s para absorber la luz cercana y suelta para lanzarla.\nMás luces, más fuerza." % Controls.key("energy"), Energy.ICON, energy))
	else:
		items.append({"name": "???", "details": "Aún no has encontrado este objeto.", "icon": Energy.ICON, "state": "Falta", "on": false, "hidden": true, "verb": "", "action": Callable()})
	items.append(ability("Pesca", "Frente al agua, mantén %s para apuntar y suelta para lanzar.\nLa herramienta cambia con la época." % Controls.key("fish"), fishing.icon(), fishing))
	items[-1].fish = true
	items.append(carried(eye.held, "Arma", "attack"))
	items.append(carried(eye.shield, "Escudo", "defend"))
	for slot: String in WEAR:
		items.append(clothing(slot))


func clothing(slot: String) -> Dictionary:
	var id: String = Wardrobe.worn[slot]
	var many := Wardrobe.choices(slot).size() > 1
	return {"name": Garments.ALL[id].name if id else "Sin nada", "details": Garments.ALL[id].about if id else "Abre cofres por los pueblos para encontrar ropa.",
		"icon": Garments.icon(id) if id else null, "state": Garments.SLOTS[slot], "on": id != "", "hidden": false, "slot": slot,
		"verb": "cambiar" if many else "", "action": Wardrobe.change.bind(slot, 1) if many else Callable()}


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
	pose()
	for i in SLOTS:
		var item := items[i]
		var medal := medals[i]
		medal.icon = item.icon
		medal.icon_size = icon_size(item)
		medal.tint = shade_of(item)
		medal.ring = UiKit.GOLD if i == selected else Color.TRANSPARENT
		medal.queue_redraw()
	var current := items[selected]
	var relic: Relic = current.get("relic")
	item_name.text = current.name
	item_name.add_theme_color_override("font_color", Relic.ERAS[relic.era].color if relic else UiKit.GOLD)
	item_state.text = current.state
	item_state.add_theme_color_override("font_color", UiKit.CYAN if current.on else Color(UiKit.PAPER, 0.5))
	details.text = current.details
	UiKit.clear(ages)
	ages.visible = relic != null or current.has("fish") or current.has("slot")
	if current.has("slot"):
		ages.add_child(make_closet(current.slot))
	if current.has("fish"):
		ages.add_child(make_collection())
	if relic:
		for era in Relic.ERAS.size():
			ages.add_child(make_age(relic, era))
	UiKit.clear(hint)
	if current.verb:
		add_hint(Controls.key("touch"), current.verb.capitalize())
	add_hint(Controls.key("inventory"), "Cerrar")


## Everything that goes in that place; what is still missing is an outline, and says in which town it is.
func make_closet(slot: String) -> VBoxContainer:
	var all := Garments.of_slot(slot)
	var column := UiKit.column(6)
	var have := all.filter(func(id: String) -> bool: return Wardrobe.found.has(id)).size()
	column.add_child(UiKit.text("Encontradas: %d de %d" % [have, all.size()], 28, UiKit.GOLD))
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 6)
	column.add_child(grid)
	for id: String in all:
		var owned: bool = Wardrobe.found.has(id)
		var cell := UiKit.column(0)
		cell.custom_minimum_size.x = 132
		var medal := Medallion.make(Garments.icon(id), Vector2(64, 64), UiKit.GOLD if Wardrobe.worn[slot] == id else Color.TRANSPARENT)
		medal.tint = Color.WHITE if owned else Color(0, 0, 0, 0.6)
		cell.add_child(medal)
		var where: String = "" if owned else PLACES[Garments.ALL[id].town]
		var label := UiKit.text(where, 20, Color(UiKit.PAPER, 0.7))
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cell.add_child(label)
		grid.add_child(cell)
	return column


func icon_size(item: Dictionary) -> Vector2:
	if item.icon == null:
		return Vector2.ZERO
	return Vector2(48, 48) if item.has("relic") else Vector2(64, 64) if item.icon != items[1].icon else Vector2(50, 48)


func shade_of(item: Dictionary) -> Color:
	if item.hidden:
		return Color(0, 0, 0, 0.6)
	return Color.WHITE if item.on else DIM


func make_group(title: String, from: int, to: int) -> VBoxContainer:
	var column := UiKit.column(4)
	var label := UiKit.text("  " + title, 26, Color(UiKit.PAPER, 0.6))
	column.add_child(label)
	var row := UiKit.row(6)
	column.add_child(row)
	for i in range(from, to):
		var medal := Medallion.make(null, Vector2.ZERO)
		medal.mouse_filter = Control.MOUSE_FILTER_STOP
		medal.gui_input.connect(on_slot.bind(i))
		medals.append(medal)
		row.add_child(medal)
	return column


func on_slot(event: InputEvent, index: int) -> void:
	if event is InputEventMouseMotion and event.relative != Vector2.ZERO and selected != index:
		select(index)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and not closing:
		select(index)
		use_item()


func make_age(relic: Relic, era: int) -> VBoxContainer:
	var active := era == relic.era
	var color: Color = Relic.ERAS[era].color
	var column := UiKit.column(2)
	column.custom_minimum_size.x = 104
	var medal := Medallion.make(timeline.picture_of(relic.kind, era), Vector2(48, 48), color if active else Color.TRANSPARENT)
	medal.tint = Color.WHITE if active else DIM
	column.add_child(medal)
	var label := UiKit.text(Relic.ERAS[era].name, 24, color if active else Color(UiKit.PAPER, 0.5))
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(label)
	return column


## Every kind of fish; the ones not caught yet are only an outline.
func make_collection() -> VBoxContainer:
	var column := UiKit.column(6)
	column.add_child(UiKit.text("Colección: %d de %d" % [fishing.caught.size(), Fish.SPECIES.size()], 28, UiKit.GOLD))
	var grid := GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 4)
	column.add_child(grid)
	for id: String in Fish.SPECIES:
		var cell := UiKit.column(0)
		cell.custom_minimum_size.x = 100
		var picture := UiKit.picture(Vector2(64, 64), Fish.icon(id))
		picture.modulate = Color.WHITE if fishing.caught.has(id) else Color(0, 0, 0, 0.6)
		cell.add_child(picture)
		var count := UiKit.text("x%d" % fishing.caught[id] if fishing.caught.has(id) else "?", 22, Color(UiKit.PAPER, 0.8))
		count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cell.add_child(count)
		grid.add_child(cell)
	return column
