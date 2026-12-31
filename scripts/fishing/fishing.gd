class_name Fishing
extends Node3D
## Aim at a shadow, cast near it, press when it bites and tire it out without breaking the line.
## The era chosen for the eye decides the tool.

signal changed

enum Step { IDLE, AIM, CAST, WAIT, BITE, FIGHT, SHOW }

const TOOLS := {
	0: {"name": "Caña de madera", "about": "Lanza cerca de una sombra y espera la picada.", "far": 5.0, "sense": 2.4, "window": 0.8, "strain": 1.0, "reel": 1.6, "color": Color("8a5a34"), "line": Color("f3e3c0")},
	1: {"name": "Red de totora", "about": "Tírala encima de los peces: los chicos salen de una vez.", "far": 3.6, "sense": 0.0, "window": 0.0, "strain": 1.25, "reel": 1.9, "color": Color("d8b070"), "line": Color("e0c080")},
	3: {"name": "Caña láser", "about": "Atrae desde lejos y aguanta más, pero hay que ser rápido.", "far": 6.2, "sense": 4.0, "window": 0.5, "strain": 0.8, "reel": 1.6, "color": Color("c3cede"), "line": Color("4df0ff")},
}
const ICONS := preload("res://art/fishing/tools.png")
const NEAREST := 1.0
const NET := 1.15
const SCARE := 0.45
const TURN := 1.0
const PACE := 1.5
const SLACK := 3.0
## Seconds of pulling that the strongest fish takes before it gives up.
const STAMINA := 4.0

var equipped := true
var caught := {}
## Fish still to be cooked on a campfire.
var basket := {}
var step := Step.IDLE
var tool := 0
var clock := 0.0
var reach := 0.0
var turned := 0.0
var spot := Vector3.ZERO
var water: Node3D
var prey: Fish
var nibbles := 0
var next_nibble := 0.0
var tension := 0.0
var slack := 0.0
var stamina := 0.0
var full_stamina := 1.0
var distance := 0.0
var longest := 0.0
var shore := 0.0
var burst := false
var phase := 0.0
var moving := 0.0
var bait_at := Vector3.ZERO
var prize: Sprite3D
var mark: Label3D
var hum: AudioStreamPlayer

@onready var player: Player = get_parent()
@onready var time_eye: Node3D = $"../TimeEye"
@onready var combat: Node3D = $"../Combat"
@onready var camera: Camera3D = get_tree().get_first_node_in_group("game_camera")
@onready var timeline: Control = get_tree().get_first_node_in_group("timeline_panel")
@onready var rod := Strand.make(self, 0.055)
@onready var line := Strand.make(self, 0.022)
@onready var target := Fish.flat(preload("res://art/fishing/target.png"), Vector2.ONE)
@onready var net := Fish.flat(preload("res://art/fishing/net.png"), Vector2.ONE * NET * 2.0)
@onready var hole := Fish.flat(preload("res://art/fishing/hole.png"), Vector2.ONE * 0.9)
@onready var float_sprite := Sprite3D.new()


func _ready() -> void:
	for item: MeshInstance3D in [target, net, hole]:
		item.top_level = true
		item.visible = false
		add_child(item)
	float_sprite.texture = preload("res://art/fishing/bait.png")
	float_sprite.hframes = 2
	dress(float_sprite, 1.0 / 32.0)
	prize = Sprite3D.new()
	dress(prize, 1.0 / 26.0)
	mark = Label3D.new()
	mark.text = "!"
	mark.font = preload("res://art/fonts/Jersey15.ttf")
	mark.font_size = 130
	mark.outline_size = 34
	mark.pixel_size = 0.0065
	mark.modulate = Color("ffd35a")
	mark.outline_modulate = Color("1c1430")
	mark.no_depth_test = true
	mark.position = Vector3(0, 2.25, 0)
	mark.visible = false
	add_child(mark)
	hum = Sfx.hum("reel")
	add_child(hum)


func dress(sprite: Sprite3D, pixel: float) -> void:
	sprite.pixel_size = pixel
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sprite.shaded = false
	sprite.top_level = true
	sprite.visible = false
	add_child(sprite)


func icon(era := -1) -> AtlasTexture:
	var atlas := AtlasTexture.new()
	atlas.atlas = ICONS
	atlas.region = Rect2(TOOLS.keys().find(time_eye.prepared if era < 0 else era) * 32, 0, 32, 32)
	return atlas


func equip(on: bool) -> void:
	equipped = on
	changed.emit()


## True while there is water right in front and the hands are free.
func can_fish() -> bool:
	if not equipped or player.small or player.touching or player.travelling or player.swinging or player.seeing or player.riding or player.magnetic or player.guarding or player.charging:
		return false
	return player.is_on_floor() and Levels.main.inside == null and first_water(player.look_direction()) > 0.0


## Distance to the first open water that way, or 0 when there is none close.
func first_water(way: Vector3) -> float:
	for i in 5:
		var far := NEAREST - 0.2 + i * 0.25
		if Waters.at(player.global_position + way * far):
			return far
	return 0.0


func _physics_process(delta: float) -> void:
	clock += delta
	Sfx.sustain(hum, step == Step.FIGHT and Input.is_action_pressed("fish"), 0.12, 0.8 + tension * 0.7)
	if step == Step.IDLE:
		if Input.is_action_just_pressed("fish") and can_fish():
			begin()
		return
	if player.travelling or player.knocked > 0.0 or (step != Step.SHOW and not Waters.fishable(water)):
		finish()
		return
	# On a pad that button is the one that fishes.
	if step != Step.SHOW and not Controls.on_pad() and Input.is_action_just_pressed("cancel"):
		finish()
		return
	match step:
		Step.AIM: aim(delta)
		Step.CAST: fly()
		Step.WAIT: attend(delta)
		Step.BITE: bite()
		Step.FIGHT: fight(delta)
		Step.SHOW: show_off()
	if step != Step.IDLE:
		draw(delta)


func go(next: Step) -> void:
	step = next
	clock = 0.0
	changed.emit()


func begin() -> void:
	tool = time_eye.prepared if TOOLS.has(time_eye.prepared) else 0
	player.touching = true
	player.fishing = true
	player.velocity = Vector3.ZERO
	turned = 0.0
	tension = 0.0
	prey = null
	shore = first_water(player.look_direction())
	water = Waters.at(player.global_position + player.look_direction() * shore)
	rod.color(TOOLS[tool].color)
	line.color(TOOLS[tool].line, 1.6 if tool == 3 else 0.0)
	float_sprite.frame = 1 if tool == 3 else 0
	go(Step.AIM)


func way() -> Vector3:
	return player.look_direction().rotated(Vector3.UP, turned)


## The circle travels out and back while the button is held; left and right turn it.
func aim(delta: float) -> void:
	var input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var ahead := player.look_direction()
	var right := Vector3(-ahead.z, 0, ahead.x)
	turned = clampf(turned - Vector3(input.x, 0, input.y).dot(right) * delta * 1.8, -TURN, TURN)
	var far: float = TOOLS[tool].far
	reach = lerpf(NEAREST + 0.4, far, pingpong(clock / PACE, 1.0))
	spot = player.global_position + way() * reach
	var pool := Waters.at(spot)
	target.visible = true
	target.global_position = Vector3(spot.x, Waters.level_of(pool if pool else water) + 0.05 if pool else 0.06, spot.z)
	target.scale = Vector3.ONE * (NET * 2.0 if tool == 1 else 0.8)
	target.rotation.y = clock
	((target.mesh as PlaneMesh).material as StandardMaterial3D).albedo_color = Color.WHITE if pool else Color("ff5a5a", 0.8)
	if Input.is_action_pressed("fish"):
		return
	target.visible = false
	if pool == null:
		timeline.show_toast(icon(tool), "Ahí no hay agua", "Suelta el botón cuando el círculo esté sobre el agua.")
		finish()
		return
	water = pool
	Sfx.at("cast", player.global_position)
	Controls.rumble(0.2, 0.2, 0.1)
	go(Step.CAST)


func surface(point: Vector3) -> Vector3:
	return Vector3(point.x, Waters.level_of(water) + 0.04, point.z)


func fly() -> void:
	var t := clampf(clock / 0.45, 0.0, 1.0)
	bait_at = tip().lerp(surface(spot), t) + Vector3.UP * sin(t * PI) * 1.1
	if t < 1.0:
		return
	bait_at = surface(spot)
	splash(10, 1.8)
	Sfx.at("plop", bait_at)
	if Waters.frozen(water):
		Sfx.at("ice_break", bait_at, -6.0)
		hole.global_position = bait_at - Vector3(0, 0.01, 0)
		hole.visible = true
	if tool == 1:
		close_net()
		return
	for fish in near(SCARE):
		fish.flee(bait_at)
	nibbles = randi_range(1, 3)
	next_nibble = 0.0
	phase = 0.0
	moving = 0.0
	go(Step.WAIT)


func near(far: float) -> Array[Fish]:
	var list: Array[Fish] = []
	for fish: Fish in get_tree().get_nodes_in_group("fish"):
		if fish.water == water and fish.mood != Fish.Mood.FLEE and fish.away_from(bait_at) < far:
			list.append(fish)
	list.sort_custom(func(a: Fish, b: Fish) -> bool: return a.away_from(bait_at) < b.away_from(bait_at))
	return list


## The net takes the biggest fish below it. Small ones come out at once.
func close_net() -> void:
	for fish in near(NET):
		if prey == null or fish.about().power > prey.about().power:
			prey = fish
	if prey == null:
		for fish in near(NET * 2.0):
			fish.flee(bait_at)
		miss("Red vacía", "Tírala justo encima de una sombra.")
	elif prey.about().power < 0.3:
		land()
	else:
		hook()


func attend(delta: float) -> void:
	var input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	moving = moving + delta if input.length() > 0.5 else 0.0
	if moving > 0.2:
		finish()
		return
	if Input.is_action_just_pressed("fish"):
		if prey and nibbles_started():
			miss("Muy pronto", "Espera a que el corcho se hunda del todo.")
		else:
			finish()
		return
	if prey == null:
		# The longer the bait waits, the farther it is noticed.
		var list := near(TOOLS[tool].sense + clock * 0.45)
		if not list.is_empty() and clock > 0.5:
			prey = list[0]
			prey.lure(bait_at)
		return
	if not is_instance_valid(prey):
		prey = null
		return
	if prey.away_from(bait_at) > 0.3:
		next_nibble = clock + randf_range(0.4, 0.9)
		return
	if clock < next_nibble:
		return
	if nibbles > 0:
		nibbles -= 1
		next_nibble = clock + randf_range(0.5, 1.1)
		phase = clock
		splash(4, 0.9)
		Sfx.at("plop", bait_at, -8.0)
		return
	splash(18, 2.8)
	Sfx.at("bite", player.global_position)
	Controls.rumble(0.7, 0.7, 0.2)
	mark.visible = true
	go(Step.BITE)


func nibbles_started() -> bool:
	return is_instance_valid(prey) and prey.away_from(bait_at) < 0.6


func bite() -> void:
	if Input.is_action_just_pressed("fish"):
		hook()
	elif clock > TOOLS[tool].window:
		miss("Se escapó", "Pulsa apenas veas el signo !")


func hook() -> void:
	mark.visible = false
	prey.mood = Fish.Mood.HOOKED
	prey.global_position = Vector3(bait_at.x, prey.global_position.y, bait_at.z)
	var away := bait_at - player.global_position
	turned = wrapf(player.look_direction().signed_angle_to(Vector3(away.x, 0, away.z), Vector3.UP), -PI, PI)
	distance = Vector2(away.x, away.z).length()
	longest = distance + 1.6
	shore = first_water(way())
	if shore <= 0.0:
		shore = NEAREST
	tension = 0.25
	slack = 0.0
	full_stamina = STAMINA * prey.about().power
	stamina = full_stamina
	burst = false
	phase = randf_range(0.7, 1.2)
	go(Step.FIGHT)


func fight(delta: float) -> void:
	var power: float = prey.about().power
	var pull := Input.is_action_pressed("fish")
	phase -= delta
	if phase <= 0.0:
		burst = not burst
		phase = 0.5 + 0.6 * power if burst else randf_range(1.0, 1.9)
		if burst:
			splash(16, 2.6)
			Sfx.at("splash", bait_at, -8.0)
			Controls.rumble(0.5, 0.3, 0.2)
	if pull:
		tension += delta * TOOLS[tool].strain * (0.55 + 0.75 * power if burst else 0.12 + 0.25 * power)
		distance -= delta * TOOLS[tool].reel * (1.5 - 0.6 * power) * (0.1 if burst else 1.0)
		stamina = maxf(stamina - delta * (0.2 if burst else 1.0), 0.0)
	else:
		tension -= delta * 1.1
		distance += delta * (0.25 + 0.55 * power if burst else 0.1)
	tension = clampf(tension, 0.0, 1.0)
	# A fish with strength left does not let itself be pulled ashore.
	distance = clampf(distance, shore + (0.9 if stamina > 0.0 else 0.0), longest)
	slack = slack + delta if tension <= 0.0 else 0.0
	drag(delta, power)
	if tension >= 1.0:
		Sfx.at("snap", player.global_position)
		Controls.rumble(1.0, 1.0, 0.25)
		miss("¡Se rompió!" if tool != 1 else "¡Rompió la red!", "Suelta el botón cuando el pez tire fuerte.")
	elif slack > SLACK:
		miss("Se soltó", "No dejes la cuerda floja tanto tiempo.")
	elif stamina <= 0.0 and distance <= shore + 0.35:
		land()


func drag(delta: float, power: float) -> void:
	var side := way().cross(Vector3.UP) * sin(clock * (4.2 if burst else 1.9)) * (0.25 + 0.5 * power)
	var wish := player.global_position + way() * distance + side
	var straight := player.global_position + way() * distance
	var to := wish if Waters.is_open(water, wish) else straight if Waters.is_open(water, straight) else prey.global_position
	var before := prey.global_position
	prey.global_position = prey.global_position.lerp(Vector3(to.x, before.y, to.z), 1.0 - exp(-7.0 * delta))
	var moved := prey.global_position - before
	if Vector2(moved.x, moved.z).length() > 0.004:
		prey.heading = rotate_toward(prey.heading, atan2(moved.z, moved.x), delta * 8.0)
	bait_at = surface(prey.global_position)


func land() -> void:
	var id := prey.species
	if prey.rare:
		id = Fish.RARE[tool]
	elif Waters.frozen(water) and prey.about().power < 0.7 and randf() < 0.8:
		id = "hielo"
	prey.queue_free()
	prey = null
	mark.visible = false
	var first: bool = not caught.has(id)
	caught[id] = caught.get(id, 0) + 1
	basket[id] = basket.get(id, 0) + 1
	splash(22, 3.2)
	Sfx.at("splash", bait_at, -4.0)
	prize.texture = Fish.icon(id)
	prize.global_position = bait_at
	prize.visible = true
	prize.scale = Vector3.ONE * (0.75 + 0.35 * float(Fish.SPECIES[id].size))
	prize.set_meta("id", id)
	prize.set_meta("first", first)
	go(Step.SHOW)


func show_off() -> void:
	var t := clampf(clock / 0.5, 0.0, 1.0)
	prize.global_position = bait_at.lerp(player.global_position + Vector3(0, 2.1, 0.1), t) + Vector3.UP * sin(t * PI) * 1.2
	if t >= 1.0 and prize.has_meta("id"):
		var id: String = prize.get_meta("id")
		var about: Dictionary = Fish.SPECIES[id]
		prize.remove_meta("id")
		player.turn(Vector2.DOWN)
		Sfx.at("catch", player.global_position)
		combat.heal(about.heal)
		Effects.ring(player.get_parent(), player.global_position, Color("ffd35a"), 1.8, 1.0)
		var note := "¡Nuevo! Colección: %d de %d" % [caught.size(), Fish.SPECIES.size()] if prize.get_meta("first") else "Ya pescaste %d." % caught[id]
		timeline.show_toast(Fish.icon(id), about.name, note)
	if clock > 1.7:
		finish()


func miss(title: String, advice: String) -> void:
	if is_instance_valid(prey):
		prey.flee(player.global_position)
	timeline.show_toast(icon(tool), title, advice)
	finish()


func finish() -> void:
	if is_instance_valid(prey) and prey.mood != Fish.Mood.FLEE:
		prey.flee(player.global_position)
	prey = null
	for item: Node3D in [rod, line, target, net, hole, float_sprite, prize, mark]:
		item.visible = false
	for relic: Relic in [time_eye.held, time_eye.shield]:
		if relic:
			relic.visible = true
	camera.create_tween().tween_property(camera, "shift", Vector3.ZERO, 0.4)
	player.fishing = false
	player.winding = false
	player.touching = false
	go(Step.IDLE)


func splash(amount: int, speed: float) -> void:
	var frozen := Waters.frozen(water)
	Effects.burst(Levels.room(), bait_at + Vector3(0, 0.05, 0), Color("e6f6ff") if frozen else Color("8fdcf0"), amount, speed)


func hand() -> Vector3:
	var flip := -1.0 if player.facing == "side" and player.sprite.flip_h else 1.0
	var pixel: Vector3 = time_eye.to_body(time_eye.weapon_hand(player.sprite.frame % Player.COLUMNS))
	return time_eye.global_position + Vector3(pixel.x * flip / 24.0, pixel.y / 24.0, -0.05 if player.facing == "up" else 0.09)


func tip() -> Vector3:
	if step == Step.AIM:
		return hand() - way() * 0.55 + Vector3.UP * 0.95
	return hand() + way() * (0.95 + tension * 0.15) + Vector3.UP * (0.95 - tension * 0.75)


func draw(delta: float) -> void:
	player.winding = step == Step.AIM or step == Step.SHOW
	time_eye.arm.visible = false
	for relic: Relic in [time_eye.held, time_eye.shield]:
		if relic:
			relic.visible = false
	var out := step != Step.AIM and step != Step.SHOW
	var fist := hand()
	rod.visible = false
	if tool != 1 and step != Step.SHOW:
		rod.bend(fist, fist.lerp(tip(), 0.5) + Vector3.UP * (0.12 + tension * 0.3), tip())
	line.visible = false
	float_sprite.visible = out and tool != 1
	net.visible = out and tool == 1
	if out:
		var from := fist if tool == 1 else tip()
		var end := bait_at + Vector3(0, 0.12, 0)
		var sag := 0.0 if step == Step.CAST else 0.55 * (1.0 - tension) if step == Step.FIGHT else 0.5
		line.bend(from, (from + end) * 0.5 - Vector3.UP * sag, end, 12)
	var dip := 0.0
	if step == Step.WAIT:
		dip = sin(clock * 3.0) * 0.02 - (0.09 if phase > 0.0 and clock - phase < 0.16 else 0.0)
	elif step == Step.BITE:
		dip = -0.2
	elif step == Step.FIGHT:
		dip = sin(clock * 20.0) * 0.04
	float_sprite.global_position = bait_at + Vector3(0, 0.16 + dip, 0)
	net.global_position = bait_at + Vector3(0, 0.03, 0)
	net.rotation.y = clock * (9.0 if step == Step.CAST else 0.4)
	net.scale = Vector3.ONE * (clampf(clock / 0.4, 0.25, 1.0) if step == Step.CAST else lerpf(1.0, 0.6, minf(clock, 1.0)))
	var goal := Vector3.ZERO
	if step != Step.SHOW:
		goal = (spot if step == Step.AIM else bait_at) - player.global_position
		goal = Vector3(goal.x, 0, goal.z) * 0.3
	camera.shift = camera.shift.lerp(goal, 1.0 - exp(-3.0 * delta))
