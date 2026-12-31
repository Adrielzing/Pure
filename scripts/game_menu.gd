class_name GameMenu
extends Overlay

const MARK := preload("res://art/ui/title_mark.png")
const KEYS := [
	["Mover", "WASD", ""], ["Correr", "Shift", "run"], ["Tocar o agarrar", "", "touch"], ["Atacar", "", "attack"], ["Defender", "", "defend"], ["Inventario", "", "inventory"], ["Soltar", "G", "inventory"],
	["Ojo del tiempo", "", "eye"], ["Cambiar época", "1-3", "era_next"], ["Imán", "", "magnet"], ["Cambiar polo", "", "pole"], ["Patineta", "", "ride"], ["Energía", "", "energy"], ["Pescar", "", "fish"], ["Pausa", "", "pause"],
]

var entries: Array[Dictionary] = []
var buttons: Array[Button] = []
var selected := 0
var page := "main"
var stack: VBoxContainer
var sheet: GridContainer
var mark: TextureRect


func main_entries() -> Array[Dictionary]:
	return []


func listening() -> bool:
	return visible and not closing


func build() -> void:
	dress()
	stack = UiKit.column(8)
	place(stack, Vector2(LEFT, 460))
	sheet = GridContainer.new()
	sheet.columns = 4
	sheet.add_theme_constant_override("h_separation", 18)
	sheet.add_theme_constant_override("v_separation", 10)
	place(sheet, Vector2(LEFT, 420))
	mark = UiKit.picture(MARK.get_size() * 3, MARK)
	place(mark, Vector2(LEFT - 46, 460))
	show_page("main")
	get_tree().get_first_node_in_group("controls").changed.connect(refresh)


func line(caption: Callable, action: Callable) -> Dictionary:
	return {"text": caption, "action": action}


func named(caption: String, action: Callable) -> Dictionary:
	return line(func() -> String: return caption, action)


func entries_of(id: String) -> Array[Dictionary]:
	match id:
		"options":
			return [
				line(func() -> String: return "Vibración: " + yes(Controls.vibration), toggle_vibration),
				line(func() -> String: return "Pantalla completa: " + yes(is_fullscreen()), toggle_fullscreen),
				named("Controles", show_page.bind("keys")),
				named("Volver", show_page.bind("main")),
			]
		"keys":
			return [named("Volver", show_page.bind("options"))]
	return main_entries()


func show_page(id: String) -> void:
	page = id
	selected = 0
	entries = entries_of(id)
	UiKit.clear(stack)
	buttons.clear()
	for entry in entries:
		var button := Button.new()
		button.focus_mode = Control.FOCUS_NONE
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.add_theme_font_size_override("font_size", 46)
		for state: String in ["normal", "hover", "pressed", "focus"]:
			button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
		button.pressed.connect(entry.action)
		button.pressed.connect(Sfx.ui.bind("ui_accept"))
		button.gui_input.connect(on_hover.bind(buttons.size()))
		buttons.append(button)
		stack.add_child(button)
	stack.position.y = 762.0 if id == "keys" else 445.0
	sheet.visible = id == "keys"
	refresh()


func refresh() -> void:
	for i in buttons.size():
		buttons[i].text = entries[i].text.call()
		for state: String in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
			buttons[i].add_theme_color_override(state, UiKit.GOLD if i == selected else UiKit.PAPER)
	UiKit.clear(sheet)
	var half := ceili(KEYS.size() * 0.5)
	for row in half:
		for index: int in [row, row + half]:
			if index < KEYS.size():
				sheet.add_child(UiKit.key(caption_of(KEYS[index])))
				var label := UiKit.text(KEYS[index][0], 30, UiKit.PAPER)
				label.custom_minimum_size.x = 210
				sheet.add_child(label)
	UiKit.clear(hint)
	add_hint(Controls.key("touch"), "Aceptar")
	if page != "main":
		add_hint(Controls.key("cancel") if Controls.on_pad() else "Esc", "Volver")


func caption_of(entry: Array) -> String:
	if Controls.on_pad():
		return Controls.key(entry[2]) if entry[2] != "" else "Stick"
	return entry[1] if entry[1] != "" else Controls.key(entry[2])


func yes(on: bool) -> String:
	return "Sí" if on else "No"


func on_hover(event: InputEvent, index: int) -> void:
	if event is InputEventMouseMotion and event.relative != Vector2.ZERO and index != selected:
		select(index)


func select(index: int) -> void:
	if index != selected:
		Sfx.ui("ui_move")
	selected = index
	refresh()


func _process(delta: float) -> void:
	super(delta)
	if visible and selected < buttons.size():
		var button := buttons[selected]
		var height := stack.position.y + button.position.y + (button.size.y - mark.size.y) * 0.5
		mark.position = Vector2(LEFT - 46 + sin(clock * 4.0) * 3.0, height)


func _physics_process(_delta: float) -> void:
	if not listening():
		return
	if Input.is_action_just_pressed("move_up"):
		select(wrapi(selected - 1, 0, buttons.size()))
	elif Input.is_action_just_pressed("move_down"):
		select(wrapi(selected + 1, 0, buttons.size()))
	elif Input.is_action_just_pressed("touch"):
		buttons[selected].pressed.emit()


func toggle_vibration() -> void:
	Controls.set_vibration(not Controls.vibration)
	Controls.rumble(0.5, 0.4, 0.2)
	refresh()


func is_fullscreen() -> bool:
	return DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN


func stored_fullscreen() -> bool:
	var settings := ConfigFile.new()
	settings.load(Controls.SETTINGS)
	return settings.get_value("display", "fullscreen", false)


func set_fullscreen(on: bool) -> void:
	if is_fullscreen() != on:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if on else DisplayServer.WINDOW_MODE_WINDOWED)


func toggle_fullscreen() -> void:
	var on := not is_fullscreen()
	set_fullscreen(on)
	var settings := ConfigFile.new()
	settings.load(Controls.SETTINGS)
	settings.set_value("display", "fullscreen", on)
	settings.save(Controls.SETTINGS)
	refresh.call_deferred()


## Leaves the game that was open and shows the title again.
static func to_title_of(tree: SceneTree) -> void:
	Controls.stop_rumble()
	Saves.save()
	Saves.close()
	tree.paused = false
	tree.reload_current_scene()


func quit() -> void:
	Saves.save()
	Controls.stop_rumble()
	get_tree().quit()
