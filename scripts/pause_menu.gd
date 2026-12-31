class_name PauseMenu
extends GameMenu

const FADE := 0.25

var saved := false


func _ready() -> void:
	visible = false
	build()
	place(UiKit.text("Pausa", 110, UiKit.GOLD), Vector2(LEFT, 270))


func main_entries() -> Array[Dictionary]:
	var list: Array[Dictionary] = [named("Continuar", resume)]
	if Saves.slot != "":
		list.append(line(func() -> String: return "Partida guardada" if saved else "Guardar partida", keep))
	list.append_array([named("Opciones", show_page.bind("options")), named("Menú de inicio", to_title), named("Salir", quit)] as Array[Dictionary])
	return list


func keep() -> void:
	saved = Saves.save()
	refresh()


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
	saved = false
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
	to_title_of(get_tree())
