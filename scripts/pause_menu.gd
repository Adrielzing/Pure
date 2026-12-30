class_name PauseMenu
extends GameMenu

const FADE := 0.25


func _ready() -> void:
	visible = false
	build()
	place(UiKit.text("Pausa", 110, UiKit.GOLD), Vector2(LEFT, 270))


func main_entries() -> Array[Dictionary]:
	return [named("Continuar", resume), named("Controles", show_page.bind("keys")), named("Opciones", show_page.bind("options")), named("Menú de inicio", to_title), named("Salir", quit)]


func _input(event: InputEvent) -> void:
	if closing or event.is_echo():
		return
	var toggled := event.is_action_pressed("pause")
	if visible:
		if toggled or (event.is_action_pressed("cancel") and page == "main"):
			resume()
		elif event.is_action_pressed("cancel"):
			show_page("main")
	elif get_tree().paused:
		return
	elif toggled or (event is InputEventKey and event.is_action_pressed("cancel") and not player.touching and not player.seeing):
		open()


func open() -> void:
	show_page("main")
	enter(FADE)


func resume() -> void:
	if closing:
		return
	closing = true
	await leave(FADE)
	get_tree().paused = false
	closing = false


func to_title() -> void:
	closing = true
	Controls.stop_rumble()
	get_tree().paused = false
	get_tree().reload_current_scene()
