class_name Boss
extends Enemy
## Guardian of the Eras. Each armour only breaks with certain powers; once broken, any weapon hurts it for a while.

signal changed

enum Mode { ASLEEP, FIGHT, OPEN, LEAP, DEAD }

const NAME := "Guardián de las Eras"
const CELLS := 10
const SHARE := 8
const OPEN_TIME := 7.5
const BODY := 0.75
const WAKE := 8.0
const SLAM := 2.9
const RAM_SPEED := 5.0
## Only the magnet throws iron this fast; a weapon just nudges it.
const THROWN := 8.0
const LIGHTS := 4
const BARE := 4
const ARMOURS := [
	{"name": "Coraza de piedra", "breaker": "iron", "color": Color("b4aca8"), "sound": "crate_stone"},
	{"name": "Velo del futuro", "breaker": "reflected", "color": Color("4df0ff"), "sound": "block_energy"},
	{"name": "Manto de sombra", "breaker": "energy", "color": Color("a878e8"), "sound": "block_energy"},
	{"name": "Sello dorado", "breaker": "ram", "color": Color("ffd35a"), "sound": "block_metal"},
]
const ORB := {"look": "plasma", "speed": 6.0, "life": 3.2, "damage": 1, "color": Color("4df0ff"), "width": 1.5, "push": 4.0, "orb": true}
const FAN := {"look": "plasma", "speed": 5.0, "life": 3.4, "damage": 1, "color": Color("ffd35a")}

## Where it stands in each stage. The last one is across the lava.
@export var spots: Array[Vector3] = [Vector3(0, 0.05, 0), Vector3(2.5, 0.05, -1.5), Vector3(0, 0.05, 0), Vector3(13.5, 0.05, 0.5)]

var mode := Mode.ASLEEP
var stage := 0
var glow: OmniLight3D
var shade: Tween

@onready var combat: Node3D = player.get_node("Combat")


func _ready() -> void:
	add_to_group("enemies")
	add_to_group("boss")
	home = global_position
	health = SHARE * ARMOURS.size()
	clock = 1.0
	stars.visible = false
	stars.position.y = 2.7
	var ball := SphereShape3D.new()
	ball.radius = 0.8
	$Shape.shape = ball
	$Shape.position.y = 0.8
	var sheet := preload("res://art/combat/boss.png")
	var look: ShaderMaterial = sprite.material_override.duplicate()
	look.set_shader_parameter("albedo_texture", sheet)
	sprite.material_override = look
	sprite.frame = 0
	sprite.texture = sheet
	sprite.hframes = CELLS
	sprite.vframes = (ARMOURS.size() + 1) * 2
	sprite.offset = Vector2(0, 35)
	glow = OmniLight3D.new()
	glow.position = Vector3(0, 1.5, 0.9)
	glow.omni_range = 4.0
	glow.light_energy = 1.0
	add_child(glow)
	dress()
	pose(3)


func armour() -> Dictionary:
	return ARMOURS[stage]


func dress() -> void:
	glow.light_color = Color("6ff5e8") if mode == Mode.OPEN else armour().color
	changed.emit()


func pose(column: int) -> void:
	var skin := BARE if mode in [Mode.OPEN, Mode.DEAD] else stage
	sprite.frame = (skin * 2 + (1 if toward_left else 0)) * CELLS + column


## Its body is wide, so reach is measured from the edge.
func distance_to_player() -> float:
	return maxf(super() - BODY, 0.0)


func _physics_process(delta: float) -> void:
	if mode == Mode.DEAD or mode == Mode.LEAP:
		return
	stun = maxf(stun - delta, 0.0)
	rest += delta
	var ahead := player.global_position.x - global_position.x
	if absf(ahead) > 0.3:
		toward_left = ahead < 0.0
	stars.visible = mode == Mode.OPEN
	stars.rotation.z = sin(Time.get_ticks_msec() * 0.01) * 0.2
	velocity = Vector3(0, velocity.y - 20.0 * delta, 0)
	match mode:
		Mode.ASLEEP:
			pose(3)
			if (stage == ARMOURS.size() - 1 or distance_to_player() < WAKE) and combat.health > 0 and not player.travelling:
				wake()
		Mode.OPEN:
			clock -= delta
			pose(8)
			if clock <= 0.0:
				close()
		Mode.FIGHT:
			clock -= delta
			[crush, cast, charge, fan][stage].call()
			touch_player()
	move_and_slide()
	if global_position.y < home.y - 0.8:
		global_position = spots[stage]
		velocity = Vector3.ZERO
	if combat.health == 0 and mode != Mode.ASLEEP:
		recover()


func wake() -> void:
	mode = Mode.FIGHT
	next(0, 1.6)
	roar()
	dress()


func roar() -> void:
	Sfx.at("quake", global_position)
	Effects.ring(get_parent(), global_position, armour().color, 4.0, 1.0)
	Controls.rumble(0.7, 0.9, 0.4)


func touch_player() -> void:
	var ramming := player.riding and Vector2(player.velocity.x, player.velocity.z).length() > RAM_SPEED
	if not ramming and stun <= 0.0 and distance_to_player() < 0.2:
		combat.receive(1, global_position, self)


## Stone: walks up and slams the floor.
func crush() -> void:
	match phase:
		0:
			idle()
			var gap := distance_to_player()
			if gap > 1.0:
				velocity += toward_player() * 1.25
			if clock <= 0.0 and gap < 1.7:
				next(1, 0.95)
		1:
			pose(4 if clock > 0.5 else 5)
			if clock <= 0.0:
				slam_floor()
				next(2, 0.4)
		2:
			pose(6)
			if clock <= 0.0:
				next(3, 1.2)
		3:
			pose(7)
			if clock <= 0.0:
				next(0, 1.0)


func slam_floor() -> void:
	roar()
	Effects.burst(get_parent(), global_position + Vector3(0, 0.1, 0.4), armour().color, 30, 4.2)
	if distance_to_player() + BODY < SLAM:
		combat.receive(2, global_position, self)
	for crate: AbstractCrate in get_tree().get_nodes_in_group("crates"):
		var way := crate.global_position - global_position
		way.y = 0.0
		if way.length() < SLAM and way.length() > 0.1:
			crate.shove(way.normalized())


## Future: keeps its distance and throws orbs one by one.
func cast() -> void:
	match phase:
		0:
			idle()
			var away := spots[stage] - global_position
			away.y = 0.0
			if away.length() > 0.3:
				velocity += away.normalized() * 1.2
			if clock <= 0.0:
				next(1, 0.7)
		1:
			pose(9)
			if clock <= 0.0:
				throw(ORB, 0.0)
				next(2, 0.35)
		2:
			pose(7)
			if clock <= 0.0:
				next(0, 1.3)


## Shadow: goes dark and rams.
func charge() -> void:
	match phase:
		0:
			idle()
			velocity += toward_player() * 1.0
			if clock <= 0.0:
				next(1, 0.9)
		1:
			pose(4)
			sprite.position.x = sin(clock * 70.0) * 0.04
			if clock <= 0.0:
				sprite.position.x = 0.0
				aim = toward_player()
				Sfx.at("dash", global_position, 3.0)
				next(2, 0.7)
		2:
			pose(9)
			velocity += aim * 7.5
			if clock <= 0.0 or is_on_wall():
				next(3, 1.5)
		3:
			pose(7)
			if clock <= 0.0:
				next(0, 1.6)


## Gold: safe across the lava, throws orbs in a fan.
func fan() -> void:
	match phase:
		0:
			idle()
			if clock <= 0.0:
				next(1, 0.9)
		1:
			pose(4 if clock > 0.4 else 5)
			if clock <= 0.0:
				for turn in [-36.0, -12.0, 12.0, 36.0]:
					throw(FAN, turn)
				next(2, 0.4)
		2:
			pose(6)
			if clock <= 0.0:
				next(0, 1.9)


func throw(orb: Dictionary, turn: float) -> void:
	var from := global_position + Vector3(0, 0.65, 0.1)
	var way := player.global_position + Vector3(0, 0.6, 0) - from
	way.y = 0.0
	Projectile.launch(get_parent(), from, way.rotated(Vector3.UP, deg_to_rad(turn)), orb, true)
	Sfx.at("plasma", global_position)


func hit(damage: int, from: Vector3, push: float, _stun_time: float, _way := "throw") -> void:
	if mode in [Mode.DEAD, Mode.LEAP, Mode.ASLEEP] or combat.health == 0:
		return
	var cause := source(from, push)
	if cause == "ram":
		stun = 0.8
	if mode == Mode.OPEN:
		hurt(damage)
	elif breaks(cause, damage):
		open_up()
	else:
		Sfx.at(armour().sound, global_position)
		var side := (from - global_position).normalized()
		Effects.burst(get_parent(), global_position + Vector3(side.x * 0.8, 1.2, 0.6), armour().color, 8, 2.4)


## Finds out what struck it from where the blow came.
func source(from: Vector3, push: float) -> String:
	for crate: AbstractCrate in get_tree().get_nodes_in_group("crates"):
		if crate.global_position.is_equal_approx(from):
			return "iron" if crate.is_metal() and push > THROWN else "crate"
	for node in get_parent().get_children():
		if node is EnergyBall and node.global_position.is_equal_approx(from):
			return "energy"
		if node is Projectile and node.data.has("orb") and (node.global_position - node.velocity).is_equal_approx(from):
			return "reflected"
	if player.riding and from.is_equal_approx(player.global_position):
		return "ram"
	return ""


## The energy ball does 1 + half its lights, so weak ones are not enough.
func breaks(cause: String, damage: int) -> bool:
	return cause == armour().breaker and (cause != "energy" or damage >= 1 + ceili(LIGHTS * 0.5))


func open_up() -> void:
	Sfx.at("ice_break", global_position)
	Sfx.at("boom", global_position)
	Effects.burst(get_parent(), global_position + Vector3(0, 1.5, 0.6), armour().color, 50, 5.0)
	Effects.ring(get_parent(), global_position, armour().color, 3.4, 1.0)
	Controls.rumble(0.9, 1.0, 0.4)
	flash()
	sprite.position.x = 0.0
	mode = Mode.OPEN
	clock = OPEN_TIME
	darken(false)
	dress()


func close() -> void:
	mode = Mode.FIGHT
	next(0, 1.0)
	roar()
	player.push((player.global_position - global_position).normalized() * 6.0 if distance_to_player() < 1.5 else Vector3.ZERO)
	darken(stage == 2)
	dress()


func floor_health() -> int:
	return SHARE * (ARMOURS.size() - 1 - stage)


func hurt(damage: int) -> void:
	if damage <= 0:
		return
	health = maxi(health - damage, floor_health())
	Sfx.at("hit", global_position)
	Effects.burst(get_parent(), global_position + Vector3(0, 1.3, 0.7), Color("c8fff8"), 14, 3.2)
	Controls.rumble(0.5, 0.3, 0.12)
	flash()
	changed.emit()
	if health > floor_health():
		return
	HeartPickup.drop(get_parent(), player.global_position + Vector3(0.9, 0, 0.6))
	if stage == ARMOURS.size() - 1:
		fall_apart()
	else:
		leap()


func flash() -> void:
	create_tween().tween_method(func(v: float) -> void: sprite.set_instance_shader_parameter("flash", v), 0.8, 0.0, 0.25)


## Puts on the next armour and jumps to its place.
func leap() -> void:
	mode = Mode.LEAP
	stage += 1
	stars.visible = false
	pose(4)
	dress()
	var from := global_position
	var to := spots[stage]
	var jump := create_tween()
	jump.tween_interval(0.5)
	jump.tween_callback(func() -> void: pose(5))
	jump.tween_method(func(t: float) -> void: global_position = from.lerp(to, t) + Vector3.UP * sin(t * PI) * 3.0, 0.0, 1.0, 0.9)
	jump.tween_callback(func() -> void:
		velocity = Vector3.ZERO
		mode = Mode.FIGHT
		pose(6)
		roar()
		darken(stage == 2)
		next(0, 1.4))


func darken(on: bool) -> void:
	var sun: DirectionalLight3D = get_tree().get_first_node_in_group("sun")
	var environment: Environment = get_tree().get_first_node_in_group("world_environment").environment
	var room: Level = Levels.main.level
	if shade:
		shade.kill()
	shade = create_tween().set_parallel()
	shade.tween_property(sun, "light_energy", room.sun_energy * (0.15 if on else 1.0), 0.6)
	shade.tween_property(environment, "ambient_light_energy", room.ambient_energy * (0.45 if on else 1.0), 0.6)


## The player fainted: the current armour is whole again and it waits.
func recover() -> void:
	mode = Mode.ASLEEP
	health = SHARE * (ARMOURS.size() - stage)
	next(0, 1.0)
	sprite.position.x = 0.0
	global_position = spots[stage]
	velocity = Vector3.ZERO
	darken(false)
	dress()


func fall_apart() -> void:
	mode = Mode.DEAD
	alive = false
	stars.visible = false
	$Shape.set_deferred("disabled", true)
	pose(8)
	changed.emit()
	for i in 7:
		Sfx.at("boom", global_position)
		Effects.burst(get_parent(), global_position + Vector3(randf_range(-1.0, 1.0), randf_range(0.4, 2.4), 0.7), ARMOURS[i % ARMOURS.size()].color, 24, 4.0)
		Controls.rumble(0.6, 0.6, 0.2)
		flash()
		await get_tree().create_timer(0.28, false).timeout
	for i in ARMOURS.size():
		Effects.ring(get_parent(), global_position, ARMOURS[i].color, 2.5 + i, 1.0)
	Effects.burst(get_parent(), global_position + Vector3(0, 1.2, 0.5), Color("fff3c0"), 80, 6.5)
	Sfx.at("enemy_die", global_position, 4.0)
	Controls.rumble(1.0, 1.0, 0.7)
	visible = false
	for i in 3:
		HeartPickup.drop(get_parent(), global_position + Vector3(i - 1.0, 0, 0.8))
