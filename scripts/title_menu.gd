class_name TitleMenu
extends GameMenu

const TITLE := preload("res://art/ui/title.png")
const EYE := preload("res://art/ui/title_eye.png")
const SCALE := 6
const TITLE_SCALE := 11
const OPENING := 1.1

var eye: AtlasTexture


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
	if get_tree().get_script() != null:
		return not OS.get_cmdline_user_args().has("--title")
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--town="):
			return true
	return false


func main_entries() -> Array[Dictionary]:
	return [named("Jugar", play), named("Controles", show_page.bind("keys")), named("Opciones", show_page.bind("options")), named("Salir", quit)]


func _input(event: InputEvent) -> void:
	if listening() and page != "main" and event.is_action_pressed("cancel") and not event.is_echo():
		show_page("main")


func _process(delta: float) -> void:
	super(delta)
	var blink := fmod(clock, 4.6)
	eye.region.position.x = 24 * (2 if blink > 4.42 and blink < 4.52 else 1 if blink > 4.35 else 0)


func play() -> void:
	if closing:
		return
	closing = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	await leave(OPENING)
	get_tree().paused = false
	queue_free()
