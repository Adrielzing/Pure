class_name Lesson
extends StoryScene
## Fourth scene: out of the lake, under an apple tree. He tells what abstraction is, spoils an apple, fails with the
## tree and lends the glove, which does not obey the small one either.

const PARTS := 6
const TREE := Vector3(9.3, 0, -1.9)
const HIS_PLACE := Vector3(7.1, 0, -1.2)
const YOUR_PLACE := Vector3(5.2, 0.1, -0.8)
const BEACH := Vector3(2.6, 0, -1.0)
const DEEP := -1.25
const SMALL_TREE := 0.45
const WATER := Color("8fdcf0")
const CYAN := Color("8ffff2")
const LEAF := Color("7fae4a")
const WITH_GLOVE := preload("res://art/people/brother_glove.png")
const TRIES := 3
## How far together the pieces get before they slip away.
const SLIP := 0.24

var tree := AppleTree.new()
var apple := Sprite3D.new()
var glow := OmniLight3D.new()
var mind: Mind
var wet := false
var next_drip := 0.0
## Who has the apple in the hand, or null.
var holder: Node3D


static func furnish(level: Level, town: String) -> void:
	if town == "manzano":
		level.add_child(Lesson.new())


func _ready() -> void:
	brother.sheet = WITH_GLOVE
	begin(PARTS)
	rooted = true
	become_small(YOUR_PLACE)
	player.still = true
	add_child(tree)
	tree.global_position = TREE
	apple.texture = preload("res://art/story/apple.png")
	apple.pixel_size = 1.0 / 32.0
	apple.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	apple.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	apple.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	apple.visible = false
	add_child(apple)
	glow.light_color = CYAN
	glow.light_specular = 0.0
	glow.omni_range = 2.6
	glow.light_energy = 0.3
	add_child(glow)
	camera.target = middle
	if part == 0:
		wait_in_the_water()
	else:
		stand_by_the_tree()
	settle()
	play.call_deferred()


func wait_in_the_water() -> void:
	wet = true
	player.travelling = true
	brother.global_position = Vector3(-2.0, DEEP, -1.6)
	player.global_position = Vector3(-3.4, DEEP + 0.3, -0.8)
	brother.look_at_point(TREE)
	player.turn(Vector2.RIGHT)
	middle.global_position = Vector3(0.2, 0, -1.0)
	camera.shift = Vector3.DOWN * 0.7
	camera.zoom = 0.66


func stand_by_the_tree() -> void:
	brother.global_position = HIS_PLACE
	brother.look_at_point(YOUR_PLACE)
	player.global_position = YOUR_PLACE
	player.turn(Vector2.RIGHT)
	middle.global_position = Vector3(6.5, 0, -1.0)
	camera.shift = Vector3.DOWN * 0.95
	camera.zoom = 0.6
	if part > 3:
		tree.become(SMALL_TREE)


func _physics_process(delta: float) -> void:
	glow.global_position = glove_hand() + Vector3(0, -0.1, 0.3)
	if holder:
		apple.global_position = hand_of(holder) + Vector3(0, 0.18, 0.12)
	next_drip -= delta
	if wet and next_drip < 0.0:
		next_drip = randf_range(0.25, 0.5)
		var one: Node3D = [brother, player].pick_random()
		Effects.burst(get_parent(), one.global_position + Vector3(randf_range(-0.2, 0.2), 0.7, 0.15), WATER, 4, 0.7)
	tick.emit()


func hand_of(who: Node3D) -> Vector3:
	return brother.hands() if who == brother else player.global_position + player.look_direction() * 0.45 + Vector3(0, 0.55, 0.08)


func glove_hand() -> Vector3:
	return hand_of(player if player.lent else brother)


func look_closer(at: Vector3, zoom: float, down: float, time := 0.9) -> void:
	var tween := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(middle, "global_position", at, time)
	tween.tween_property(camera, "zoom", zoom, time)
	tween.tween_property(camera, "shift", Vector3.DOWN * down, time)


func play() -> void:
	var steps: Array[Callable] = [leave_the_water, see_the_pieces, spill_the_apple, try_the_tree, your_turn, cheer_up]
	while part < PARTS:
		keep()
		await steps[part].call()
		part += 1
	await go_home()


# Out of the lake


func leave_the_water() -> void:
	await pause_for(0.7)
	Sfx.at("plop", brother.global_position)
	brother.pose = Player.RUN_COLUMN
	var from := {brother: brother.global_position, player: player.global_position}
	var goal := {brother: BEACH + Vector3(1.5, 0, -0.5), player: BEACH + Vector3(0, 0.05, 0.1)}
	var time := 0.0
	while time < 2.6:
		await tick
		time += get_physics_process_delta_time()
		var way := clampf(time / 2.6, 0.0, 1.0)
		var step := Player.IDLE_FRAMES + int(time * 8.0) % Player.WALK_FRAMES
		brother.pose = step
		player.sprite.frame = Player.ROWS.side * Player.COLUMNS + step
		for one: Node3D in from:
			one.global_position = from[one].lerp(goal[one], way)
			# The bank is climbed at the very edge, with a small hop.
			var edge := smoothstep(-0.9, 0.15, one.global_position.x)
			one.global_position.y = lerpf(from[one].y, goal[one].y, edge) + sin(edge * PI) * 0.3
	brother.pose = -1
	player.travelling = false
	player.last_safe = player.global_position
	look_closer(BEACH + Vector3(0.75, 0, 0), 0.58, 0.95)
	brother.look_at_point(player.global_position)
	await pause_for(0.4)
	await shake_off()
	await say(LessonLines.WHY)
	hush()
	await walk_to_the_tree()


func shake_off() -> void:
	for turn in 6:
		brother.flip_h = not brother.flip_h
		player.sprite.flip_h = not player.sprite.flip_h
		for one: Node3D in [brother, player]:
			Effects.burst(get_parent(), one.global_position + Vector3(0, 0.8, 0.1), WATER, 9, 2.6)
		await pause_for(0.09)
	Sfx.at("splash", brother.global_position, -8.0)
	brother.look_at_point(player.global_position)


func walk_to_the_tree() -> void:
	brother.pace = 2.6
	brother.go(HIS_PLACE)
	player.still = false
	show_keys([["> D", "Ir con él"]] if not Controls.on_pad() else [])
	while player.global_position.x < YOUR_PLACE.x - 0.1 or brother.going:
		await tick
		middle.global_position = middle.global_position.lerp(Vector3(clampf(player.global_position.x + 1.3, 3.0, 6.5), 0, -1.0), 0.06)
		if player.global_position.x > YOUR_PLACE.x:
			player.still = true
	player.still = true
	wet = false
	show_keys([])
	brother.look_at_point(player.global_position)
	look_closer(Vector3(6.5, 0, -1.0), 0.6, 0.95)
	await pause_for(0.4)


# What he shows


func flare(tone := CYAN) -> void:
	var at := glove_hand()
	Sfx.at("touch", at)
	Effects.burst(get_parent(), at, tone, 18, 2.4, -1.0)
	glow.light_color = tone
	glow.light_energy = 2.4
	create_tween().tween_property(glow, "light_energy", 0.3, 0.6)


## The light goes on and off, and nothing comes of it.
func fizzle() -> void:
	for i in 3:
		flare(CYAN if i < 2 else Color("ff5a6a"))
		await pause_for(0.32)


func pick_apple(who: Node3D) -> void:
	apple.texture = preload("res://art/story/apple.png")
	apple.visible = true
	apple.scale = Vector3.ONE
	holder = null
	var from := tree.top()
	Sfx.at("leaves", from)
	Effects.burst(get_parent(), from, LEAF, 10, 1.6, -3.0)
	var time := 0.0
	while time < 0.55:
		await tick
		time += get_physics_process_delta_time()
		var way := clampf(time / 0.55, 0.0, 1.0)
		apple.global_position = from.lerp(hand_of(who) + Vector3(0, 0.18, 0.12), way) + Vector3.UP * sin(way * PI) * 0.35
	holder = who
	Sfx.at("pop", apple.global_position)


func see_the_pieces() -> void:
	brother.look_at_point(TREE)
	brother.pose = Player.TOUCH_COLUMN
	await pick_apple(brother)
	await pause_for(0.3)
	brother.look_at_point(YOUR_PLACE)
	await say(LessonLines.APPLE)
	flare()
	await say(LessonLines.TOUCH)
	Sfx.ui("eye_open")
	mind = Mind.open(interface())
	hush()
	await pause_for(0.9)
	mind.to(1.0, 1.0, 1.3)
	await pause_for(1.3)
	await say(LessonLines.PIECES)
	await ask(LessonLines.SAME)
	player.still = true
	hush()
	forget()
	await pause_for(0.5)


func forget() -> void:
	Sfx.ui("eye_close")
	mind.close()
	mind = null


func spill_the_apple() -> void:
	if holder == null:
		brother.pose = Player.TOUCH_COLUMN
		await pick_apple(brother)
	await say(LessonLines.TO_WATER)
	hush()
	look_closer(Vector3(6.4, 0, -1.1), 0.44, 0.35)
	await pause_for(0.8)
	flare()
	apple.texture = preload("res://art/story/apple_water.png")
	Sfx.at("splash", apple.global_position, -6.0)
	var time := 0.0
	while time < 0.95:
		await tick
		time += get_physics_process_delta_time()
		var wobble := sin(time * 26.0) * 0.16 * (0.4 + time)
		apple.scale = Vector3(1.0 + wobble, 1.0 - wobble, 1.0)
	holder = null
	apple.visible = false
	Sfx.at("splash", apple.global_position, -2.0)
	for tone: Color in [WATER, Color("e6fbff")]:
		Effects.burst(get_parent(), apple.global_position, tone, 26, 1.7)
	Effects.ring(get_parent(), Vector3(apple.global_position.x, 0.0, apple.global_position.z), WATER, 0.9)
	await pause_for(0.7)
	look_closer(Vector3(6.5, 0, -1.0), 0.6, 0.95)
	await say(LessonLines.SPILT)
	hush()
	await fizzle()
	mind = Mind.open(interface())
	Sfx.ui("eye_open")
	mind.wet = true
	mind.spread = 1.0
	mind.bond = 0.6
	await pause_for(0.6)
	mind.to(1.32, 0.0, 1.8)
	await pause_for(1.2)
	await say(LessonLines.APART)
	hush()
	forget()
	brother.pose = -1
	await pause_for(0.5)


func try_the_tree() -> void:
	brother.pose = -1
	await say(LessonLines.GIANT)
	hush()
	brother.look_at_point(TREE)
	brother.pose = Player.TOUCH_COLUMN
	look_closer(Vector3(8.0, 0, -1.4), 0.98, -0.75)
	await pause_for(1.0)
	flare()
	Sfx.at("leaves", TREE)
	await stretch_tree()
	await pause_for(0.8)
	brother.look_at_point(YOUR_PLACE)
	look_closer(Vector3(7.2, 0, -1.2), 0.7, 0.95)
	await say(LessonLines.SHRUNK)
	hush()
	brother.look_at_point(TREE)
	for i in 3:
		flare()
		tree.become(SMALL_TREE, true)
		Sfx.at("crate_stone", TREE, -4.0)
		await pause_for(0.3 - i * 0.07)
		tree.become(SMALL_TREE)
		Effects.burst(get_parent(), tree.top(), LEAF, 6, 1.4, -3.0)
		await pause_for(0.28)
	await pause_for(0.4)
	brother.look_at_point(YOUR_PLACE)
	brother.pose = -1
	await say(LessonLines.STUBBORN)
	hush()


## It strains to be taller, trembles, and goes the other way at once.
func stretch_tree() -> void:
	var time := 0.0
	while time < 1.1:
		await tick
		time += get_physics_process_delta_time()
		tree.front.scale = Vector3(1.0 - time * 0.05, 1.0 + time * 0.13, 1.0)
		tree.front.position.x = sin(time * 60.0) * 0.03 * time
	tree.front.position.x = 0.0
	tree.become(SMALL_TREE)
	tree.front.scale = Vector3.ONE * 1.1 / SMALL_TREE
	var tween := create_tween()
	tween.tween_property(tree.front, "scale", Vector3.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
	await tween.finished
	Sfx.at("pop", TREE, 3.0)
	Effects.burst(get_parent(), TREE + Vector3(0, 1.4, 0.3), LEAF, 34, 3.4, -4.0)


# Your turn


func your_turn() -> void:
	look_closer(Vector3(6.4, 0, -1.0), 0.6, 0.95)
	await say(LessonLines.LEND)
	hush()
	brother.pose = Player.TOUCH_COLUMN
	await pause_for(0.35)
	flare()
	give_glove(true)
	Sfx.at("pickup", player.global_position)
	await pause_for(0.5)
	brother.pose = -1
	player.start_touch(Vector3.RIGHT)
	await pick_apple(player)
	await say(LessonLines.YOUR_APPLE)
	hush()
	flare()
	mind = Mind.open(interface())
	Sfx.ui("eye_open")
	mind.spread = 1.25
	mind.bond = 0.1
	await pause_for(0.7)
	for i in TRIES:
		await gather()
		if i < TRIES - 1:
			show_keys([])
			box().show_name(HIM)
			await spell(HIM, LessonLines.TRIES[i])
			await pause_for(0.7)
			hush()
	forget()
	flare(Color("ff5a6a"))
	Sfx.at("stun", player.global_position)
	await pause_for(0.7)


func give_glove(to_you: bool) -> void:
	player.lent = to_you
	brother.wear(Brother.SHEET if to_you else WITH_GLOVE)


## Held, the pieces come together, each time with more trouble, until they slip. Nobody can win.
func gather() -> void:
	show_keys([[Controls.key("touch"), "Mantén para juntar las piezas"]])
	var hum := 0.0
	while mind.spread > SLIP:
		await tick
		var delta := get_physics_process_delta_time()
		if Input.is_action_pressed("touch"):
			var near := clampf(inverse_lerp(1.25, SLIP, mind.spread), 0.0, 1.0)
			mind.spread -= delta * lerpf(0.62, 0.24, near)
			mind.bond = lerpf(0.1, 0.85, near)
			mind.trembling = near * near
			hum -= delta
			if hum < 0.0:
				hum = lerpf(0.4, 0.12, near)
				Sfx.ui("ui_move")
				Controls.rumble(near * 0.5, near * 0.3, 0.1)
		else:
			mind.spread = move_toward(mind.spread, 1.25, delta * 0.8)
			mind.bond = move_toward(mind.bond, 0.1, delta)
			mind.trembling = move_toward(mind.trembling, 0.0, delta * 3.0)
	show_keys([])
	mind.trembling = 0.0
	Sfx.ui("ui_close")
	Controls.rumble(0.8, 0.5, 0.25)
	var tween := mind.create_tween().set_parallel()
	tween.tween_property(mind, "spread", 1.25, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(mind, "bond", 0.0, 0.2)
	await tween.finished


func cheer_up() -> void:
	give_glove(true)
	player.stop_touch()
	if holder:
		holder = null
		create_tween().tween_property(apple, "global_position", Vector3(player.global_position.x + 0.5, 0.2, player.global_position.z + 0.2), 0.3).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	await say(LessonLines.CANNOT.slice(0, 1))
	hush()
	brother.pace = 2.0
	brother.go(YOUR_PLACE + Vector3(0.95, 0, -0.25))
	while brother.going:
		await tick
	brother.look_at_point(player.global_position)
	look_closer(Vector3(5.8, 0, -1.0), 0.5, 0.85)
	await say(LessonLines.CANNOT.slice(1))
	await ask(LessonLines.WHEN)
	player.still = true
	await say(LessonLines.HOME)
	hush()


## The two of them, the lake and the last sun.
func go_home() -> void:
	Levels.main.travelling = true
	look_closer(Vector3(5.0, 0, -1.2), 0.95, 0.0, 2.6)
	await pause_for(1.9)
	await fade_slowly()
	go_on("valle")
