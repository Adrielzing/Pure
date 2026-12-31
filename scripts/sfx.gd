class_name Sfx
## Sounds from res://audio, drawn by tools/make_sounds.gd.

const NEAR := 4.0
const FAR := 15.0
const FADE := 1.6
const REPEAT := 50
const LOUDNESS := {
	"hop": -18.0, "spit": -10.0, "pop": -14.0, "grass": -14.0, "leaves": -10.0, "dig": -12.0,
	"swing": -12.0, "swing_light": -13.0, "swing_heavy": -9.0, "laser_swing": -13.0, "laser": -13.0,
	"hit": -4.0, "ice_hit": -5.0, "hurt": -4.0, "quake": -3.0, "boom": -5.0, "freeze": -5.0, "steam": -10.0, "sizzle": -8.0,
	"stun": -14.0, "touch": -12.0, "touch_end": -14.0, "change": -12.0, "switch": -8.0,
	"flint": -14.0, "ignite": -11.0, "crunch": -8.0,
	"sheep": -15.0, "cow": -13.0, "hen": -17.0, "pig": -14.0,
	"gulp": -7.0, "cup_down": -11.0,
	"page": -13.0, "book_open": -9.0, "book_close": -9.0,
	"cast": -13.0, "plop": -13.0, "bite": -7.0, "snap": -6.0,
	"ui_move": -16.0, "ui_accept": -13.0, "ui_open": -14.0, "ui_close": -14.0,
}
const USUAL := -9.0
const STEP := -20.0
const STEP_TAKES := 4

static var last := {}
static var last_take := 0


## A sound that belongs to a place: it pans, and fades as the player walks away.
static func at(id: String, where: Vector3, volume := 0.0) -> void:
	var tree: SceneTree = Engine.get_main_loop()
	var player: Node3D = tree.get_first_node_in_group("player")
	var distance := where.distance_to(player.global_position) if player else 0.0
	if distance > FAR or repeated(id):
		return
	var sound := AudioStreamPlayer3D.new()
	sound.attenuation_model = AudioStreamPlayer3D.ATTENUATION_DISABLED
	sound.attenuation_filter_cutoff_hz = 20500
	sound.position = where
	sound.volume_db = loudness(id) + volume - maxf(distance - NEAR, 0.0) * FADE
	start(sound, id, randf_range(0.93, 1.07))


## Never the same take twice in a row. Running steps come faster, so each one is quieter.
static func step(id: String, where: Vector3, running: bool) -> void:
	last_take = (last_take + randi_range(1, STEP_TAKES - 1)) % STEP_TAKES
	at(id if last_take == 0 else "%s_%d" % [id, last_take + 1], where, randf_range(-2.0, 0.0) - (2.0 if running else 0.0))


## A sound for the interface: it has no place and keeps going while the game is paused.
static func ui(id: String) -> void:
	if repeated(id):
		return
	var sound := AudioStreamPlayer.new()
	sound.process_mode = Node.PROCESS_MODE_ALWAYS
	sound.volume_db = loudness(id)
	start(sound, id, 1.0)


static func start(sound: Node, id: String, pitch: float) -> void:
	sound.stream = stream(id)
	sound.pitch_scale = pitch
	sound.autoplay = true
	sound.finished.connect(sound.queue_free)
	Engine.get_main_loop().root.add_child.call_deferred(sound)


static func hum(id: String) -> AudioStreamPlayer:
	var wave: AudioStreamWAV = stream(id).duplicate()
	wave.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wave.loop_end = int(wave.get_length() * wave.mix_rate)
	var sound := AudioStreamPlayer.new()
	sound.stream = wave
	sound.volume_linear = 0.0
	return sound


## Call it every physics frame: the hum swells and fades instead of clicking on and off.
static func sustain(sound: AudioStreamPlayer, on: bool, volume: float, pitch: float) -> void:
	sound.volume_linear = move_toward(sound.volume_linear, volume if on else 0.0, volume * 0.12)
	sound.pitch_scale = lerpf(sound.pitch_scale, pitch, 0.15)
	if on and not sound.playing:
		sound.play()
	elif not on and sound.playing and sound.volume_linear <= 0.0:
		sound.stop()


static func stream(id: String) -> AudioStreamWAV:
	return load("res://audio/%s.wav" % id)


static func loudness(id: String) -> float:
	return STEP if id.begins_with("step_") else LOUDNESS.get(id, USUAL)


static func repeated(id: String) -> bool:
	var now := Time.get_ticks_msec()
	if now - last.get(id, -REPEAT) < REPEAT:
		return true
	last[id] = now
	return false
