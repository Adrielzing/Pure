extends Node
## macOS lists GameSir pads through its GameController layer but never delivers their input.
## Godot can only read them directly when SDL_JOYSTICK_MFI=0 is set before it starts, so the game restarts once with it.

const VARIABLE := "SDL_JOYSTICK_MFI"
const START_WINDOW := 5000
const LAYOUT := "a:b0,b:b1,x:b3,y:b4,leftshoulder:b6,rightshoulder:b7,back:b10,start:b11,guide:b12,leftstick:b13,rightstick:b14,dpup:h0.1,dpright:h0.2,dpdown:h0.4,dpleft:h0.8,leftx:a0,lefty:a1,rightx:a2,righty:a3,lefttrigger:a5,righttrigger:a4,platform:Mac OS X,"

var restarting := false


func _ready() -> void:
	if OS.get_name() != "macOS":
		return
	Input.joy_connection_changed.connect(on_connection)
	for id in Input.get_connected_joypads():
		on_connection(id, true)


func on_connection(id: int, connected: bool) -> void:
	if not connected or not Input.get_joy_name(id).containsn("gamesir"):
		return
	var guid := Input.get_joy_guid(id)
	if guid.substr(28, 2) == "6d":
		restart()
	elif not Input.is_joy_known(id):
		Input.add_joy_mapping("%s,%s,%s" % [guid, Input.get_joy_name(id), LAYOUT], true)


func restart() -> void:
	var scripted := get_tree().get_script() != null or DisplayServer.get_name() == "headless"
	if restarting or scripted or OS.get_environment(VARIABLE) == "0":
		return
	if Time.get_ticks_msec() > START_WINDOW:
		OS.alert("Reinicia el juego para poder usar este mando.", "Mando conectado")
		return
	restarting = true
	OS.set_environment(VARIABLE, "0")
	var arguments := PackedStringArray()
	if OS.has_feature("editor"):
		arguments = ["--path", ProjectSettings.globalize_path("res://")]
	if OS.create_process(OS.get_executable_path(), arguments) > 0:
		get_tree().quit()
