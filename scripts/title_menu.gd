class_name TitleMenu
extends GameMenu

const TITLE := preload("res://art/ui/title.png")
const EYE := preload("res://art/ui/title_eye.png")
const SCALE := 6
const TITLE_SCALE := 11
const LEAVING := 0.4

var eye: AtlasTexture
## The game that a new one would erase.
var doomed := ""


func _ready() -> void:
	if skipped():
		set_process(false)
		set_physics_process(false)
		set_process_input(false)
		queue_free()
		return
	get_tree().paused = true
	if stored_fullscreen():
		set_fullscreen(true)
	build()
	eye = AtlasTexture.new()
	eye.atlas = EYE
	eye.region = Rect2(0, 0, 24, 12)
	place(UiKit.picture(eye.region.size * SCALE, eye), Vector2(LEFT - SCALE, 110))
	place(UiKit.picture(TITLE.get_size() * TITLE_SCALE, TITLE), Vector2(LEFT - TITLE_SCALE, 200))
	for item: CanvasItem in get_parent().get_children():
		if not item is Overlay and not WORLD.has(String(item.name)):
			item.modulate.a = 0.0
	await get_tree().process_frame
	stage()
	blend = 1.0
	super._process(0.0)
	camera.focus = camera.wanted_focus()
	camera.place()


func skipped() -> bool:
	if Saves.slot != "":
		return true
	if get_tree().get_script() != null:
		return not OS.get_cmdline_user_args().has("--title")
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--town="):
			return true
	return false


func main_entries() -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	var last := Saves.latest()
	if last != "":
		list.append(named("Continuar", resume.bind(last)))
	list.append(named("Nueva partida", show_page.bind("new")))
	if not taken().is_empty():
		list.append(named("Cargar partida", show_page.bind("load")))
	list.append_array([named("Mundo de prueba", play_test), named("Opciones", show_page.bind("options")), named("Salir", quit)] as Array[Dictionary])
	return list


func entries_of(id: String) -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	match id:
		"new":
			for slot in Saves.SLOTS:
				list.append(named(Saves.summary(slot), pick.bind(slot)))
		"load":
			for slot in taken():
				list.append(named(Saves.summary(slot), resume.bind(slot)))
		"erase":
			list.append(named("Volver", show_page.bind("new")))
			list.append(named("Borrar %s y empezar de cero" % Saves.title(doomed), begin.bind(doomed, "infancia")))
			return list
		_:
			return super(id)
	list.append(named("Volver", show_page.bind("main")))
	return list


func taken() -> Array:
	return Saves.SLOTS.filter(func(slot: String) -> bool: return not Saves.peek(slot).is_empty())


func pick(slot: String) -> void:
	if Saves.peek(slot).is_empty():
		begin(slot, "infancia")
	else:
		doomed = slot
		show_page("erase")


## The world with every town and every mechanic, to try things out.
func play_test() -> void:
	if Saves.peek(Saves.TEST).is_empty():
		begin(Saves.TEST, "mundo")
	else:
		resume(Saves.TEST)


func begin(slot: String, chapter: String) -> void:
	if not closing:
		Saves.start(slot, chapter)
		enter_game()


func resume(slot: String) -> void:
	if not closing:
		Saves.open(slot)
		enter_game()


func _input(event: InputEvent) -> void:
	if listening() and page != "main" and event.is_action_pressed("cancel") and not event.is_echo():
		show_page("main")


func _process(delta: float) -> void:
	super(delta)
	var blink := fmod(clock, 4.6)
	eye.region.position.x = 24 * (2 if blink > 4.42 and blink < 4.52 else 1 if blink > 4.35 else 0)


func enter_game() -> void:
	closing = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var curtain := Levels.main.curtain
	var tween := create_tween()
	tween.tween_property(curtain, "color:a", 1.0, LEAVING)
	await tween.finished
	get_tree().paused = false
	get_tree().reload_current_scene()
