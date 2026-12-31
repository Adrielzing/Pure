class_name StoryScene
extends Node3D
## What every scene of the story shares: the small hero, the brother, the talk, the questions and the way to the next one.

signal tick

const HIM := "Tu hermano"
const YOU := "Tú"
const WARDEN := "El guarda"
## How high each one speaks.
const MOTHER := "Mamá"
const FATHER := "Papá"
const VOICES := {HIM: 0.88, YOU: 1.55, WARDEN: 0.68, MOTHER: 1.18, FATHER: 0.78}
const HIDDEN := ["LifeCircle", "TimelinePanel", "Hint"]
const ASLEEP := ["Glove", "TimeEye", "Combat", "Magnet", "Energy", "Fishing"]
const FONT := preload("res://art/fonts/Jersey15.ttf")
const PACE := 42.0
const SYLLABLE := 3

var player: Player
var camera: Camera3D
var brother := Brother.new()
## What the camera follows.
var middle := Node3D.new()
var talk_box: TalkBox
var hint: HBoxContainer
var voice := AudioStreamPlayer.new()
var part := 0
## Nobody walks while they talk, not even after an answer.
var rooted := false


func begin(parts: int) -> void:
	player = get_tree().get_first_node_in_group("player")
	camera = get_tree().get_first_node_in_group("game_camera")
	part = clampi(Saves.data.get("part", 0), 0, parts - 1)
	voice.stream = Sfx.stream("voice")
	voice.volume_db = -17.0
	for child: Node in [brother, middle, voice]:
		add_child(child)


func become_small(at: Vector3) -> void:
	player.small = true
	player.walk_speed = 2.9
	player.run_speed = 4.6
	player.global_position = at
	player.last_safe = at
	for id: String in ASLEEP:
		var ability: Node3D = player.get_node(id)
		ability.process_mode = Node.PROCESS_MODE_DISABLED
		ability.visible = false
	for id: String in HIDDEN:
		interface().get_node(id).visible = false


func settle() -> void:
	camera.focus = camera.wanted_focus()
	camera.place()


func interface() -> Node:
	return get_tree().get_first_node_in_group("timeline_panel").get_parent()


func keep() -> void:
	if Saves.is_story():
		Saves.data.part = part
		Saves.save()


func pause_for(seconds: float) -> void:
	while seconds > 0.0:
		await tick
		seconds -= get_physics_process_delta_time()


# Talking


func box() -> TalkBox:
	if talk_box == null:
		talk_box = TalkBox.new()
		interface().add_child(talk_box)
	return talk_box


func hush() -> void:
	if talk_box:
		talk_box.queue_free()
	talk_box = null
	show_keys([])


func show_keys(pairs: Array) -> void:
	if is_instance_valid(hint):
		hint.queue_free()
	hint = null
	if not pairs.is_empty():
		hint = UiKit.keys(pairs)
		interface().add_child(hint)


func say(lines: Array) -> void:
	for line: Array in lines:
		await tell(line[0], line[1])


## Goes on by itself after a while, so that nobody has to stop playing to read.
func tell(who: String, words: String) -> void:
	box().show_name(who)
	box().offer([], 0, {})
	show_keys([[Controls.key("touch"), "Seguir"]])
	face_him()
	await spell(who, words)
	var left := 1.3 + words.length() * 0.035
	while left > 0.0:
		await tick
		left -= get_physics_process_delta_time()
		if Input.is_action_just_pressed("touch"):
			break


func spell(who: String, words: String) -> void:
	box().write(words)
	var shown := 0.0
	while shown < words.length():
		await tick
		var before := int(shown)
		shown = minf(shown + PACE * get_physics_process_delta_time(), words.length())
		if Input.is_action_just_pressed("touch"):
			shown = words.length()
		elif int(shown) / SYLLABLE != before / SYLLABLE and words[before] != " ":
			voice.pitch_scale = VOICES[who] * randf_range(0.93, 1.08)
			voice.play()
		box().reveal(int(shown))


func face_him() -> void:
	if Vector2(player.velocity.x, player.velocity.z).length() < 0.2:
		player.turn(Vector2(brother.global_position.x - player.global_position.x, 0))


## "who" asks, or the brother if nobody is named.
func ask(question: Dictionary) -> void:
	var who: String = question.get("who", HIM)
	player.still = true
	face_him()
	box().show_name(who)
	show_keys([[Controls.key("touch"), "Seguir"]])
	await spell(who, question.text)
	show_keys([["^ v", "Elegir"], [Controls.key("touch"), "Responder"]])
	var names: Array = question.options.map(func(option: Array) -> String: return option[0])
	var choice := 0
	box().offer(names, choice, {})
	await tick
	while not Input.is_action_just_pressed("touch"):
		var turn := int(Input.is_action_just_pressed("move_down")) - int(Input.is_action_just_pressed("move_up"))
		if turn != 0:
			choice = wrapi(choice + turn, 0, names.size())
			Sfx.ui("ui_move")
			box().offer(names, choice, {})
		await tick
	Sfx.ui("ui_accept")
	player.still = rooted
	if Saves.is_story():
		var answers: Dictionary = Saves.data.get_or_add("answers", {})
		answers[question.id] = choice
	await tick
	await say(question.options[choice][1])


## Words over the head of whoever is running, because nobody can stop to read.
func shout(who: Node3D, words: String, voice_of: String) -> void:
	var label := Label3D.new()
	label.text = words
	label.font = FONT
	label.font_size = 96
	label.outline_size = 26
	label.pixel_size = 0.0052
	label.modulate = UiKit.GOLD if voice_of == WARDEN else UiKit.PAPER
	label.outline_modulate = Color("1c1430")
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	# It writes how far it is, or the blur of the distance would eat it.
	label.alpha_cut = Label3D.ALPHA_CUT_OPAQUE_PREPASS
	label.position = Vector3(0, 2.3 if who != player else 1.75, 0.15)
	label.scale = Vector3.ONE * 0.3
	who.add_child(label)
	voice.pitch_scale = VOICES[voice_of] * randf_range(0.95, 1.1)
	voice.play()
	var tween := label.create_tween()
	tween.tween_property(label, "scale", Vector3.ONE, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_interval(0.75)
	tween.tween_property(label, "modulate:a", 0.0, 0.2)
	tween.parallel().tween_property(label, "outline_modulate:a", 0.0, 0.2)
	tween.tween_callback(label.queue_free)


# The way out


func fade_slowly() -> void:
	var tween := create_tween()
	tween.tween_property(Levels.main.curtain, "color:a", 1.0, 0.9)
	await tween.finished


## The next scene is another place: the game is saved there and the world loads again behind the curtain.
func go_on(town: String) -> void:
	if not Saves.is_story():
		GameMenu.to_title_of(get_tree())
		return
	Saves.data.town = town
	Saves.data.part = 0
	Saves.save()
	get_tree().reload_current_scene()
