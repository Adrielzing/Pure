class_name Controls
extends Label

signal changed

const KEYBOARD := {"cancel": "Esc", "energy": "L", "fish": "T", "magnet": "F", "pole": "C", "ride": "V", "touch": "E", "restore": "R", "run": "Shift", "eye": "Q", "attack": "J", "defend": "K", "drop": "G", "inventory": "I", "pause": "Esc"}
const XBOX := {"energy": "B", "fish": "B", "magnet": "LT", "pole": "R3", "ride": "L3", "touch": "A", "cancel": "B", "run": "X", "restore": "Y", "era_next": "Y", "eye": "LB", "attack": "RB", "defend": "RT", "inventory": "View", "pause": "Menu"}
const PLAYSTATION := {"energy": "Círculo", "fish": "Círculo", "magnet": "L2", "pole": "R3", "ride": "L3", "touch": "Cruz", "cancel": "Círculo", "run": "Cuadrado", "restore": "Triángulo", "era_next": "Triángulo", "eye": "L1", "attack": "R1", "defend": "R2", "inventory": "Create", "pause": "Options"}
const NINTENDO := {"energy": "A", "fish": "A", "magnet": "ZL", "pole": "R3", "ride": "L3", "touch": "B", "cancel": "A", "run": "Y", "restore": "X", "era_next": "X", "eye": "L", "attack": "R", "defend": "ZR", "inventory": "-", "pause": "+"}
const STICK_THRESHOLD := 0.5
const SETTINGS := "user://settings.cfg"

static var names: Dictionary = KEYBOARD
static var device := -1
static var vibration := true


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var settings := ConfigFile.new()
	if settings.load(SETTINGS) == OK:
		vibration = settings.get_value("controls", "vibration", true)
	Input.joy_connection_changed.connect(on_connection)
	var pads := Input.get_connected_joypads()
	if pads.is_empty():
		use(KEYBOARD, -1)
	else:
		use(names_for(Input.get_joy_name(pads[0])), pads[0])


func _input(event: InputEvent) -> void:
	if event is InputEventKey or event is InputEventMouseButton:
		use(KEYBOARD, -1)
	elif event is InputEventJoypadButton or (event is InputEventJoypadMotion and absf(event.axis_value) > STICK_THRESHOLD):
		if event.device != device:
			use(names_for(Input.get_joy_name(event.device)), event.device)


func on_connection(id: int, connected: bool) -> void:
	if connected:
		use(names_for(Input.get_joy_name(id)), id)
	elif id == device:
		use(KEYBOARD, -1)


func use(wanted: Dictionary, id: int) -> void:
	device = id
	if wanted == names and text != "":
		return
	names = wanted
	text = summary()
	changed.emit.call_deferred()


static func rumble(weak: float, strong: float, duration: float) -> void:
	if vibration and device >= 0:
		Input.start_joy_vibration(device, weak, strong, duration)


static func stop_rumble() -> void:
	if device >= 0:
		Input.stop_joy_vibration(device)


static func set_vibration(on: bool) -> void:
	vibration = on
	if not on:
		stop_rumble()
	var settings := ConfigFile.new()
	settings.load(SETTINGS)
	settings.set_value("controls", "vibration", on)
	settings.save(SETTINGS)


static func key(action: String) -> String:
	return names[action]


static func on_pad() -> bool:
	return names != KEYBOARD


static func names_for(pad: String) -> Dictionary:
	var id := pad.to_lower()
	if id.contains("xbox"):
		return XBOX
	for word: String in ["dualsense", "dualshock", "playstation", "sony", "ps3", "ps4", "ps5", "wireless controller"]:
		if id.contains(word):
			return PLAYSTATION
	for word: String in ["nintendo", "switch", "joy-con", "joycon"]:
		if id.contains(word):
			return NINTENDO
	return XBOX


static func summary() -> String:
	if not on_pad():
		return "Flechas o WASD: mover     Shift: correr     E: tocar o agarrar     1-3: época     Q: ojo     J / clic: atacar     K / clic der.: defender     I: inventario     Esc: pausa"
	return "Stick izq.: mover     %s: correr     %s: tocar o agarrar     %s: época     %s: ojo     %s: atacar     %s: defender     %s: inventario     %s: pausa" % [
		key("run"), key("touch"), key("era_next"), key("eye"), key("attack"), key("defend"), key("inventory"), key("pause")]
