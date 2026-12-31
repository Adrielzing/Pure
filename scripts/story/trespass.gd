class_name Trespass
extends StoryScene
## Third scene: fishing where they must not. The warden runs after them, the brother freezes the piece of lake that
## they step on with a glove that he hardly knows, and in the middle of the laughter it is water again.

enum Chase { OFF, RUN, HOLD, LOST }

## The path through the obstacles, as x and z.
const LANE: Array[Vector2] = [Vector2(-5.9, -1.6), Vector2(-3.5, 1.2), Vector2(2.0, 2.2), Vector2(8.0, -0.8), Vector2(14.0, 1.7), Vector2(20.0, -0.5), Vector2(26.0, 1.4), Vector2(33.4, 0.6)]
const PARTS := 2
const HIS_PLACE := Vector3(-6.45, 0.0, -2.4)
const YOUR_PLACE := Vector3(-5.35, 0.1, -1.5)
const FLOAT := Vector3(-9.2, -0.4, -2.5)
const AMBUSH := Vector3(-16.6, 0.0, -2.0)
const ACROSS := Vector3(-13.9, 0.0, -2.0)
const CORNER := Vector3(-13.5, 0.0, 0.5)
const SHORE := 34.0
const MELTING := 165.0
const REACH := 0.75
const WATER_LINE := -0.42
const CYAN := Color("8ffff2")
const FOAM := Color("e6fbff")

var warden := Brother.new()
var rod: Strand
var line: Strand
var glow := OmniLight3D.new()
var lake: Node3D
var chase := Chase.OFF
var running_brother := false
var on_the_ice := false
var fishing := true
## The glove goes wrong: its light blinks and the ice complains.
var failing := false
var clock := 0.0
var next_shout := 1.2
var next_laugh := 0.0
var next_crack := 0.0
var trail := IceTrail.new()
var falling := false
var speaker: Node3D


static func furnish(level: Level, town: String) -> void:
	if town == "coto":
		level.add_child(Trespass.new())


static func lane(x: float) -> float:
	for i in LANE.size() - 1:
		if x < LANE[i + 1].x:
			return lerpf(LANE[i].y, LANE[i + 1].y, clampf(inverse_lerp(LANE[i].x, LANE[i + 1].x, x), 0.0, 1.0))
	return LANE[-1].y


func _ready() -> void:
	brother.sheet = preload("res://art/people/brother_glove.png")
	warden.sheet = preload("res://art/people/warden.png")
	begin(PARTS)
	rooted = true
	add_child(warden)
	warden.visible = false
	become_small(YOUR_PLACE)
	add_child(trail)
	lake = get_parent().get_node("Lake")
	rod = Strand.make(self, 0.055)
	line = Strand.make(self, 0.02)
	rod.color(Shore.ROD)
	line.color(Shore.LINE)
	glow.light_color = CYAN
	glow.omni_range = 2.6
	glow.light_energy = 0.4
	glow.light_specular = 0.0
	add_child(glow)
	camera.target = middle
	speaker = brother
	stand_fishing()
	play.call_deferred()


func stand_fishing() -> void:
	brother.global_position = HIS_PLACE
	brother.look_at_point(FLOAT)
	brother.pose = Player.TOUCH_COLUMN
	player.still = true
	player.turn(Vector2.LEFT)
	middle.global_position = Vector3(-6.9, 0, -2.0)
	camera.shift = Vector3.DOWN * 1.05
	camera.zoom = 0.54
	settle()


func face_him() -> void:
	if Vector2(player.velocity.x, player.velocity.z).length() < 0.2:
		player.turn(Vector2(speaker.global_position.x - player.global_position.x, 0))


func tell(who: String, words: String) -> void:
	speaker = warden if who == WARDEN else brother
	await super(who, words)


func _physics_process(delta: float) -> void:
	clock += delta
	draw_rod()
	light_glove()
	if chase != Chase.OFF:
		follow_them(delta)
	if running_brother:
		lead(delta)
	if failing and on_the_ice:
		next_crack -= delta
		if next_crack < 0.0:
			next_crack = randf_range(0.7, 1.1)
			creak()
	tick.emit()


func draw_rod() -> void:
	rod.visible = fishing
	line.visible = fishing
	if not fishing:
		return
	var fist := brother.hands() + Vector3(0, 0.02, 0.06)
	var tip := HIS_PLACE + Vector3(-1.55, 1.75, 0.05)
	var bob := FLOAT + Vector3.UP * sin(clock * 2.2) * 0.04
	rod.bend(fist, fist.lerp(tip, 0.55) + Vector3.UP * 0.2, tip)
	line.bend(tip, tip.lerp(bob, 0.5) + Vector3.DOWN * 0.25, bob, 6)


func light_glove() -> void:
	glow.global_position = brother.hands() + Vector3(0, -0.1, 0.3)
	if failing:
		var on := fmod(clock * 7.0 + sin(clock * 5.0), 1.0) > 0.45
		glow.light_energy = 1.7 if on else 0.0
		glow.light_color = CYAN if fmod(clock, 0.9) > 0.3 else Color("ff5a6a")


# The run


## The camera looks a little ahead of the small one, and shows who comes behind.
func follow_them(delta: float) -> void:
	var at := player.global_position
	var gap := at.x - warden.global_position.x
	var goal := Vector3(at.x + (-0.6 if gap < 8.0 and chase == Chase.RUN else 0.9), 0, at.z * 0.6)
	middle.global_position = middle.global_position.lerp(goal, 1.0 - exp(-6.0 * delta))
	next_shout -= delta
	if next_shout < 0.0 and chase == Chase.RUN:
		next_shout = randf_range(1.5, 2.3)
		if randf() < 0.55:
			shout(warden, TrespassLines.CHASING.pick_random(), WARDEN)
		else:
			shout(brother, TrespassLines.HURRYING.pick_random(), HIM)
	if chase == Chase.LOST:
		return
	# Faster when far and a little slower when close, so there is always fear and always a chance.
	var limit := SHORE - 0.7
	if chase == Chase.HOLD:
		limit = minf(limit, at.x - 3.0)
	warden.pace = 5.6 if gap > 4.6 else (4.0 if gap > 2.2 else 3.5)
	var here := warden.global_position
	if here.x < CORNER.x + 0.3 and here.z < CORNER.z - 0.05:
		warden.go(CORNER)
	elif here.x < LANE[1].x - 1.0:
		warden.go(Vector3(LANE[1].x, 0, LANE[1].y))
	elif here.x < limit:
		var x := minf(here.x + 0.7, limit)
		warden.go(Vector3(x, 0, lerpf(lane(x), at.z, 0.7 if gap < 1.6 else 0.0)))
	else:
		warden.going = false


## He runs in front and looks back when the small one is left behind.
func lead(_delta: float) -> void:
	var here := brother.global_position
	var ahead := here.x - player.global_position.x
	if on_the_ice:
		brother.pace = 5.2 if ahead < 1.6 else 3.6
		if ahead > 3.0:
			brother.going = false
			brother.look_at_point(player.global_position)
		else:
			brother.go(here + Vector3(1.0, 0, clampf(player.global_position.z - 1.1 - here.z, -0.3, 0.3)))
		return
	brother.pace = 5.6 if ahead < 2.5 else 4.6
	if here.x > SHORE - 1.5 and ahead < 4.2:
		freeze()
	elif ahead > (4.0 if here.x > SHORE - 1.5 else 5.0):
		brother.going = false
		brother.look_at_point(player.global_position)
	else:
		var x := minf(here.x + 0.7, SHORE - 0.8)
		brother.go(Vector3(x, 0, lane(x) - 0.25))


func laugh(delta: float) -> void:
	next_laugh -= delta
	if next_laugh < 0.0:
		next_laugh = randf_range(0.5, 0.8)
		if randf() < 0.5:
			shout(brother, "¡ja, ja!", HIM)
		else:
			shout(player, "¡ji, ji!", YOU)


func play() -> void:
	if part == 0:
		await at_the_pond()
		part = 1
		keep()
	else:
		take_places()
		await pause_for(0.4)
		shout(brother, "¡Corre, peque!", HIM)
	while not await run_away():
		await caught()
	await over_the_ice()
	await melt()
	await surface()
	await fade_slowly()
	go_on("manzano")


func at_the_pond() -> void:
	await pause_for(1.0)
	await say(TrespassLines.POND)
	flare(brother.hands())
	await ask(TrespassLines.GLOVE)
	player.still = true
	await say(TrespassLines.DOUBT)
	hush()
	await pause_for(0.3)
	await discovered()


## He shows up on the other side of the pond, and both turn into stone for a moment.
func discovered() -> void:
	warden.visible = true
	warden.global_position = AMBUSH
	warden.pace = 4.6
	warden.go(ACROSS)
	speaker = warden
	var tween := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	tween.tween_property(middle, "global_position", Vector3(-9.6, 0, -1.6), 0.7)
	tween.tween_property(camera, "zoom", 0.78, 0.7)
	await pause_for(0.75)
	warden.look_at_point(HIS_PLACE)
	for one: Node3D in [brother, player]:
		shout(one, "!", HIM)
	Controls.rumble(0.4, 0.3, 0.15)
	warden.pose = Player.TOUCH_COLUMN
	await say(TrespassLines.FOUND)
	hush()
	warden.pose = -1


## Where everybody is when the run starts, also after being caught.
func take_places() -> void:
	brother.global_position = HIS_PLACE + Vector3(0.9, 0, 0.6)
	player.global_position = YOUR_PLACE
	player.velocity = Vector3.ZERO
	warden.visible = true
	warden.global_position = ACROSS
	warden.going = false
	brother.going = false
	middle.global_position = Vector3(-6.0, 0, -1.0)
	camera.zoom = 0.72
	settle()


## True when both are on the ice, false when he gets the small one.
func run_away() -> bool:
	fishing = false
	brother.pose = -1
	Sfx.at("drop", HIS_PLACE)
	player.still = false
	chase = Chase.RUN
	running_brother = true
	next_shout = 1.6
	var tween := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	tween.tween_property(camera, "zoom", 0.88, 0.8)
	tween.tween_property(camera, "shift", Vector3.DOWN * 0.2, 0.8)
	show_keys([[Controls.key("run"), "Correr"]])
	while player.global_position.x < SHORE + 1.2:
		await tick
		if is_instance_valid(hint) and player.global_position.x > 6.0:
			show_keys([])
		if on_the_ice:
			chase = Chase.HOLD
		var away := player.global_position - warden.global_position
		if chase == Chase.RUN and Vector2(away.x, away.z).length() < REACH:
			return false
	show_keys([])
	return true


func caught() -> void:
	chase = Chase.LOST
	running_brother = false
	brother.going = false
	warden.going = false
	warden.pose = Player.TOUCH_COLUMN
	player.still = true
	Sfx.at("stun", player.global_position)
	Controls.rumble(0.7, 0.5, 0.25)
	shout(warden, "¡Te tengo!", WARDEN)
	show_keys([])
	await pause_for(1.0)
	await Levels.main.fade(1.0)
	warden.pose = -1
	take_places()
	await pause_for(0.15)
	await Levels.main.fade(0.0)
	shout(brother, "¡Otra vez! ¡Corre!", HIM)


# The lake


func flare(at: Vector3) -> void:
	Sfx.at("touch", at)
	Effects.burst(get_parent(), at, CYAN, 18, 2.4, -1.0)
	glow.light_energy = 2.4
	create_tween().tween_property(glow, "light_energy", 0.4, 0.6)


## Without stopping: he puts the glove forward and the water turns hard under every step.
func freeze() -> void:
	on_the_ice = true
	var at := brother.hands()
	Sfx.at("freeze", at, 2.0)
	flare(at)
	Effects.ring(get_parent(), Vector3(SHORE + 0.5, 0.05, at.z), CYAN, 2.0)
	Controls.rumble(0.5, 0.7, 0.3)
	trail.walkers = [brother, player]
	(lake.get_node("IceBody/Shape") as CollisionShape3D).set_deferred("disabled", false)
	for shape: CollisionShape3D in lake.get_node("Barriers").find_children("*", "CollisionShape3D", true, false):
		shape.set_deferred("disabled", true)
	shout(brother, "¡Tú sigue corriendo!", HIM)


func over_the_ice() -> void:
	chase = Chase.LOST
	warden.go(Vector3(SHORE - 0.7, 0, warden.global_position.z))
	keep_them_in()
	shout(warden, "¡Mi laguna!", WARDEN)
	create_tween().tween_property(camera, "zoom", 0.74, 1.5).set_trans(Tween.TRANS_SINE)
	create_tween().tween_property(camera, "shift", Vector3.DOWN * 1.1, 1.5).set_trans(Tween.TRANS_SINE)
	var time := 0.0
	while time < 2.4:
		await tick
		time += get_physics_process_delta_time()
		laugh(get_physics_process_delta_time())
	await say(TrespassLines.ICE)
	hush()
	failing = true
	await pause_for(0.9)
	await say(TrespassLines.CRACK)
	hush()


## Nobody goes back to the shore, nor so far that there is no lake left.
func keep_them_in() -> void:
	for x: float in [SHORE + 0.3, MELTING]:
		var body := StaticBody3D.new()
		var shape := CollisionShape3D.new()
		var form := BoxShape3D.new()
		form.size = Vector3(0.4, 6, 24)
		shape.shape = form
		body.add_child(shape)
		add_child(body)
		body.global_position = Vector3(x, 1, 2)


## The glove holds less and less ice, and it is heard.
func creak() -> void:
	trail.strength = maxf(trail.strength - 0.045, 0.72)
	Sfx.at("ice_hit", player.global_position)
	Controls.rumble(0.3, 0.4, 0.12)
	Effects.burst(get_parent(), brother.global_position + Vector3(-0.4, 0.05, 0.2), FOAM, 8, 1.8)


## The ice goes and for a moment they still run, on nothing.
func melt() -> void:
	running_brother = false
	chase = Chase.OFF
	falling = true
	failing = false
	glow.visible = false
	player.still = true
	player.travelling = true
	player.velocity = Vector3.ZERO
	player.turn(Vector2.RIGHT)
	brother.going = false
	brother.look_at_point(brother.global_position + Vector3.RIGHT)
	var at := brother.hands()
	Sfx.at("ice_break", at, 2.0)
	Effects.burst(get_parent(), at, Color("ff5a6a"), 20, 2.6, -1.0)
	trail.melt()
	var tween := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	tween.tween_property(camera, "zoom", 0.56, 0.7)
	tween.tween_property(camera, "shift", Vector3.ZERO, 0.7)
	var speed := 4.4
	var time := 0.0
	while time < 1.25:
		await tick
		var delta := get_physics_process_delta_time()
		if time < 0.65 and time + delta >= 0.65:
			shout(brother, "Ups.", HIM)
			speaker = brother
		time += delta
		speed = move_toward(speed, 0.6, 5.0 * delta)
		drift(speed * delta)
		var step := Player.RUN_COLUMN + int(clock * 26.0) % Player.RUN_FRAMES
		brother.pose = step
		player.sprite.frame = Player.ROWS.side * Player.COLUMNS + step
	await drop()


func drift(far: float) -> void:
	for one: Node3D in [brother, player]:
		one.global_position.x += far
	var between := (player.global_position + brother.global_position) * 0.5
	middle.global_position = middle.global_position.lerp(Vector3(between.x, 0, between.z), 0.12)


func drop() -> void:
	brother.pose = Player.TOUCH_COLUMN
	var speed := 0.0
	var wet := {}
	var time := 0.0
	while time < 0.9:
		await tick
		var delta := get_physics_process_delta_time()
		time += delta
		speed += 16.0 * delta
		for one: Node3D in [brother, player]:
			one.global_position.y = maxf(one.global_position.y - speed * delta, -2.6)
			if one.global_position.y < WATER_LINE and not wet.has(one):
				wet[one] = true
				splash(one.global_position)


func splash(at: Vector3) -> void:
	at.y = WATER_LINE + 0.1
	Sfx.at("splash", at, 3.0)
	Controls.rumble(0.9, 0.8, 0.3)
	for tone: Color in [FOAM, Color("8fdcf0")]:
		Effects.burst(get_parent(), at, tone, 34, 4.6)
	Effects.ring(get_parent(), at, FOAM, 2.2)


## Two wet heads, and the last word.
func surface() -> void:
	Sfx.at("plop", player.global_position)
	brother.pose = 0
	var height := {brother: -1.32, player: -0.98}
	var time := 0.0
	while time < 2.7:
		await tick
		var delta := get_physics_process_delta_time()
		if time < 0.9 and time + delta >= 0.9:
			shout(brother, "Dije casi siempre.", HIM)
		time += delta
		for one: Node3D in height:
			one.global_position.y = lerpf(-2.6, height[one], smoothstep(0.0, 0.5, time)) + sin(clock * 3.0 + one.global_position.x) * 0.04
