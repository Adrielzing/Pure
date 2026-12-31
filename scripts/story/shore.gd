class_name Shore
extends StoryScene
## Second scene: under the water a carp takes the bait. On the pier the older brother says that eating it gives it
## a reason to exist, and the small one answers back while the fish has less and less strength.

const HIS_PLACE := Vector3(3.55, 0.11, -4.15)
const YOUR_PLACE := Vector3(1.25, 0.16, -4.15)
## Where the carp comes out of the water.
const HOLE := Vector3(5.7, -0.4, -4.0)
const ROD := Color("9a6238")
const LINE := Color("f2f6ff")
const LENGTH := 0.5
const TALKING := Vector3(2.35, 0.0, -4.15)
const ZOOM := 0.4

var fish := HookedFish.new()
var rod: Strand
var line: Strand
## End of the rod and of the line, which the scene moves around.
var tip := Vector3.ZERO
var end := Vector3.ZERO
var bow := 0.0


static func furnish(level: Level, town: String) -> void:
	if town == "orilla":
		level.add_child(Shore.new())


func _ready() -> void:
	begin(ShoreLines.PARTS.size())
	rooted = true
	become_small(YOUR_PLACE)
	player.turn(Vector2.RIGHT)
	player.still = true
	add_child(fish)
	rod = Strand.make(self, 0.055)
	line = Strand.make(self, 0.02)
	rod.color(ROD)
	line.color(LINE)
	brother.global_position = HIS_PLACE
	brother.pose = Player.TOUCH_COLUMN
	camera.target = middle
	show_him()
	settle()
	play.call_deferred()


## As they stand while they talk: also how the scene starts when it is taken up again.
func show_him() -> void:
	brother.look_at_point(YOUR_PLACE)
	tip = HIS_PLACE + Vector3(-1.15, 2.05, 0.05)
	end = tip + Vector3.DOWN * LENGTH
	bow = 0.25
	fish.visible = true
	middle.global_position = TALKING
	camera.shift = Vector3.DOWN * 0.35
	camera.zoom = ZOOM


func _physics_process(delta: float) -> void:
	fish.strength = move_toward(fish.strength, 1.0 - float(part) / (ShoreLines.PARTS.size() - 1), delta * 0.25)
	if fish.visible:
		fish.hang(end, delta)
	var fist := brother.hands() + Vector3(0, 0.02, 0.06)
	rod.bend(fist, fist.lerp(tip, 0.55) + Vector3.UP * bow, tip)
	line.bend(tip, (tip + end) * 0.5, end, 6)
	tick.emit()


func play() -> void:
	if part == 0:
		await under_the_water()
	else:
		await pause_for(0.6)
	while part < ShoreLines.PARTS.size():
		var now: Dictionary = ShoreLines.PARTS[part]
		keep()
		await say(now.say)
		if now.has("ask"):
			await ask(now.ask)
			player.still = true
		hush()
		if part == ShoreLines.PARTS.size() - 1:
			break
		part += 1
		await pause_for(0.35)
	await open_up()


func under_the_water() -> void:
	var pond := Underwater.open(interface())
	show_keys([[Controls.key("touch"), "Saltar"]])
	fish.visible = false
	brother.look_at_point(HOLE)
	tip = HIS_PLACE + Vector3(1.35, 1.5, 0.05)
	end = HOLE
	bow = 0.35
	middle.global_position = HOLE + Vector3(-0.6, 0.0, 0)
	camera.shift = Vector3.DOWN * 0.2
	camera.zoom = 0.34
	settle()
	await pond.play()
	show_keys([])
	pond.leave()
	await pull_out()


## It flies out in an arc on the end of the line and ends up between the two.
func pull_out() -> void:
	Sfx.at("splash", HOLE, 2.0)
	Controls.rumble(0.8, 0.6, 0.25)
	for tone: Color in [Color("e6fbff"), Color("8fdcf0")]:
		Effects.burst(get_parent(), HOLE + Vector3.UP * 0.15, tone, 26, 4.0)
	brother.pose = Player.SWING_COLUMN
	fish.visible = true
	fish.last = Vector3.INF
	var from := tip
	var over := HIS_PLACE + Vector3(0.5, 2.35, 0.05)
	var last := HIS_PLACE + Vector3(-1.15, 2.05, 0.05)
	var time := 0.0
	while time < 1.5:
		await tick
		time += get_physics_process_delta_time()
		var up := smoothstep(0.0, 0.55, time)
		var across := smoothstep(0.65, 1.35, time)
		tip = from.lerp(over, up).lerp(last, across)
		var jump := HOLE.lerp(over + Vector3(0.9, -0.1, 0.1), up)
		end = jump.lerp(tip + Vector3.DOWN * LENGTH, across)
		bow = 0.35 - 0.1 * across
		if across > 0.3:
			brother.look_at_point(YOUR_PLACE)
			brother.pose = Player.TOUCH_COLUMN
		var glide := smoothstep(0.1, 1.4, time)
		middle.global_position = (HOLE + Vector3(-0.6, 0, 0)).lerp(TALKING, glide)
		camera.shift = Vector3.DOWN * (lerpf(0.2, 0.35, glide) - sin(glide * PI) * 1.05)
		camera.zoom = lerpf(0.34, ZOOM, glide) + sin(glide * PI) * 0.1
	Effects.burst(get_parent(), end + Vector3.DOWN * 0.4, Color("8fdcf0"), 12, 1.6)
	await pause_for(0.5)


## Nobody says anything else: the picture opens on the two of them, the lake and the quiet fish.
func open_up() -> void:
	Levels.main.travelling = true
	create_tween().tween_property(camera, "zoom", 0.62, 2.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await pause_for(1.7)
	await fade_slowly()
	go_on("coto")
