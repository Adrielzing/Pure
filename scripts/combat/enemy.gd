class_name Enemy
extends CharacterBody3D

@export_enum("slime", "plant", "slime_cherry", "plant_cherry", "lantern", "slime_ice", "plant_ice", "golem_ice", "slime_sand", "cactus", "scorpion", "slime_lava", "plant_fire", "golem_ember") var kind := "slime"

const POSES := 9
const IDLE: Array[int] = [0, 1, 2, 1]
const HURT := 8
const SHOTS := preload("res://art/combat/enemy_shots.png")
## Same order as the sheet drawn by tools/make_enemy_art.lua.
const ROWS: Array[String] = ["slime", "plant", "slime_cherry", "plant_cherry", "lantern", "slime_ice", "plant_ice", "golem_ice", "slime_sand", "cactus", "scorpion", "slime_lava", "plant_fire", "golem_ember"]
## "shot" is the picture in enemy_shots.png, or -1 for the plain seed.
const TRAITS := {
	"slime": {"style": "hop", "health": 4, "color": Color("9a83ee")},
	"plant": {"style": "spit", "health": 3, "color": Color("d84a4a"), "shot": -1, "shot_color": Color("86a846")},
	"slime_cherry": {"style": "hop", "health": 4, "color": Color("ffaec4")},
	"plant_cherry": {"style": "spit", "health": 3, "color": Color("f596b8"), "shot": 0, "shot_color": Color("ffc0d2")},
	"lantern": {"style": "dash", "health": 4, "color": Color("ffa04c"), "light": Color("ffb060")},
	"slime_ice": {"style": "hop", "health": 4, "color": Color("a8e4f6")},
	"plant_ice": {"style": "spit", "health": 3, "color": Color("d8f4fc"), "shot": 1, "shot_color": Color("a8e4f6")},
	"golem_ice": {"style": "volley", "health": 6, "color": Color("7cc0e4"), "shot": 1, "shot_color": Color("a8e4f6")},
	"slime_sand": {"style": "hop", "health": 4, "color": Color("f4c258")},
	"cactus": {"style": "spit", "health": 4, "color": Color("68b858"), "shot": 2, "shot_color": Color("ffeec0")},
	"scorpion": {"style": "burrow", "health": 4, "color": Color("dc7a40")},
	"slime_lava": {"style": "hop", "health": 4, "color": Color("ffa02c"), "light": Color("ff8a3c")},
	"plant_fire": {"style": "spit", "health": 3, "color": Color("f8741c"), "shot": 3, "shot_color": Color("ffb030")},
	"golem_ember": {"style": "slam", "health": 6, "color": Color("ff8a28"), "light": Color("ff8a3c")},
}
const SEED := {"look": "seed", "speed": 5.0, "life": 2.4, "damage": 1, "color": Color("86a846")}
const SLAM_REACH := 1.8
const FLOAT := 0.12
const HIT_SOUNDS := {"slime_ice": "ice_hit", "plant_ice": "ice_hit", "golem_ice": "ice_hit", "golem_ember": "crate_stone"}

var health := 4
var alive := true
var home := Vector3.ZERO
var clock := 0.0
var rest := 0.0
var toward_left := false
var stun := 0.0
var hopping := false
var hop := Vector3.ZERO
var knock := Vector3.ZERO
var traits := {}
var phase := 0
var buried := false
var aim := Vector3.ZERO
var dust := 0.0

@onready var sprite: Sprite3D = $Sprite
@onready var stars: Sprite3D = $Stars
@onready var player: Player = get_tree().get_first_node_in_group("player")


func _ready() -> void:
	add_to_group("enemies")
	home = global_position
	traits = TRAITS[kind]
	health = traits.health
	clock = randf()
	stars.visible = false
	if traits.style in ["volley", "slam", "dash"]:
		stars.position.y = 0.8
	if traits.has("light"):
		var light := OmniLight3D.new()
		light.light_color = traits.light
		light.light_energy = 0.9
		light.omni_range = 2.4
		light.position = Vector3(0, 0.8, 0.4)
		add_child(light)


func _physics_process(delta: float) -> void:
	if not alive:
		return
	stun = maxf(stun - delta, 0.0)
	rest += delta
	var ahead := player.global_position.x - global_position.x
	if absf(ahead) > 0.15:
		toward_left = ahead < 0.0
	stars.visible = stun > 0.25
	stars.rotation.z = sin(Time.get_ticks_msec() * 0.01) * 0.2
	velocity = Vector3(0, velocity.y - 20.0 * delta, 0)
	if stun > 0.0:
		hopping = false
		sprite.position.y = 0.0
		pose(HURT)
	else:
		match traits.style:
			"hop": bounce(delta)
			"spit": spit(delta)
			"dash": dash(delta)
			"volley": volley(delta)
			"burrow": burrow(delta)
			"slam": slam(delta)
			_: act(delta)
	velocity += knock
	knock = knock.move_toward(Vector3.ZERO, 26.0 * delta)
	move_and_slide()
	if global_position.y < home.y - 0.6:
		Sfx.at("sizzle" if Levels.main.town == "fragua" else "splash", global_position)
		Effects.burst(get_parent(), global_position + Vector3.UP * 0.3, Color("8fdcf0"), 24, 3.4)
		knock = Vector3.ZERO
		velocity = Vector3.ZERO
		global_position = home
		rest_up(1.0)
	if stun <= 0.0 and not buried and distance_to_player() < 0.72:
		player.get_node("Combat").receive(1, global_position, self)


## For enemies with a script of their own.
func act(_delta: float) -> void:
	pass


func pose(column: int) -> void:
	var row := ROWS.find(kind) * 2 + (1 if toward_left else 0)
	sprite.frame = row * POSES + column


## Slow breathing with a blink now and then.
func idle() -> void:
	pose(3 if fmod(rest, 3.2) > 3.05 else IDLE[int(rest * 5.0) % IDLE.size()])


func distance_to_player() -> float:
	var away := player.global_position - global_position
	return Vector2(away.x, away.z).length() if absf(away.y) < 1.0 else INF


func bounce(delta: float) -> void:
	clock -= delta
	if clock <= 0.0:
		hopping = not hopping
		clock = 0.45 if hopping else randf_range(0.5, 0.9)
		if hopping:
			var goal := player.global_position if distance_to_player() < 4.8 else home + Vector3(randf_range(-1.5, 1.5), 0, randf_range(-1.0, 1.0))
			hop = goal - global_position
			hop.y = 0.0
			hop = hop.normalized() * minf(hop.length() / 0.45, 3.4)
			Sfx.at("hop", global_position)
	if hopping:
		velocity += hop
		sprite.position.y = sin((0.45 - clock) / 0.45 * PI) * 0.55
		rest = 0.0
		pose(5 if clock > 0.2 else 6)
	else:
		sprite.position.y = 0.0
		if clock < 0.18:
			pose(4)
		elif rest < 0.12:
			pose(7)
		else:
			idle()


func spit(delta: float) -> void:
	var near := distance_to_player() < 6.5
	clock = clock + delta if near else 0.0
	if clock < 1.5:
		idle()
	elif clock < 2.0:
		pose(4 if clock < 1.72 else 5)
	else:
		pose(6 if clock < 2.12 else 7)
		if clock - delta < 2.0:
			shoot(0.0)
		if clock > 2.25:
			clock = 0.0


func shoot(turn: float) -> void:
	var from := global_position + Vector3(0, 0.6, 0.1)
	var way := (player.global_position + Vector3(0, 0.6, 0) - from).rotated(Vector3.UP, deg_to_rad(turn))
	var shot := Projectile.launch(get_parent(), from, way, SEED.merged({"color": traits.shot_color}, true), true)
	shot.data["cause"] = Remains.CAUSES.get(kind, "throw")
	if traits.shot >= 0:
		shot.frame = 0
		shot.texture = SHOTS
		shot.vframes = 1
		shot.frame = traits.shot
		shot.data["icy"] = traits.shot == 1


func toward_player() -> Vector3:
	var way := player.global_position - global_position
	way.y = 0.0
	return way.normalized()


func next(step: int, time: float) -> void:
	phase = step
	clock = time


func rest_up(time: float) -> void:
	buried = false
	next(0, time)


## Lantern: floats closer, leans back and then rams in a straight line.
func dash(delta: float) -> void:
	clock -= delta
	sprite.position.y = FLOAT + sin(Time.get_ticks_msec() * 0.003) * 0.07
	match phase:
		0:
			idle()
			var gap := distance_to_player()
			if gap < 5.5:
				velocity += toward_player() * 0.9
				if clock <= 0.0 and gap < 4.2:
					next(1, 0.6)
		1:
			pose(4 if clock > 0.3 else 5)
			velocity -= toward_player() * 0.5
			if clock <= 0.0:
				aim = toward_player()
				Sfx.at("dash", global_position)
				next(2, 0.5)
		2:
			pose(6)
			velocity += aim * 6.0
			if clock <= 0.0 or is_on_wall():
				next(3, 0.8)
		3:
			pose(7)
			sprite.position.y = 0.0
			if clock <= 0.0:
				rest_up(0.9)


## Ice golem: lumbers closer and throws three shards in a fan.
func volley(delta: float) -> void:
	clock -= delta
	match phase:
		0:
			idle()
			var gap := distance_to_player()
			if gap < 7.0 and gap > 3.6:
				velocity += toward_player() * 0.7
			if clock <= 0.0 and gap < 6.0:
				next(1, 0.75)
		1:
			pose(4 if clock > 0.4 else 5)
			if clock <= 0.0:
				for turn in [-20.0, 0.0, 20.0]:
					shoot(turn)
				next(2, 0.3)
		2:
			pose(6)
			if clock <= 0.0:
				next(3, 0.5)
		3:
			pose(7)
			if clock <= 0.0:
				rest_up(1.3)


## Scorpion: digs in, follows underground, stops to warn and strikes from below.
func burrow(delta: float) -> void:
	clock -= delta
	match phase:
		0:
			idle()
			var gap := distance_to_player()
			if gap < 6.0:
				if gap > 1.6:
					velocity += toward_player() * 0.8
				if clock <= 0.0:
					next(1, 0.4)
		1:
			pose(4)
			if clock <= 0.0:
				buried = true
				Sfx.at("dig", global_position)
				next(2, 1.4)
		2:
			pose(5)
			velocity += toward_player() * 3.4
			dust -= delta
			if dust <= 0.0:
				dust = 0.12
				Effects.burst(get_parent(), global_position + Vector3(0, 0.1, 0.1), Color("e6ae58"), 4, 1.4)
			if clock <= 0.0 or distance_to_player() < 0.35:
				next(3, 0.5)
		3:
			pose(5)
			sprite.position.x = sin(clock * 70.0) * 0.04
			if clock <= 0.0:
				sprite.position.x = 0.0
				Sfx.at("dig", global_position, 5.0)
				buried = false
				Effects.burst(get_parent(), global_position + Vector3(0, 0.2, 0.1), Color("f8d284"), 18, 3.4)
				if distance_to_player() < 1.0:
					player.get_node("Combat").receive(1, global_position, self)
				if stun <= 0.0:
					next(4, 0.35)
		4:
			pose(6)
			if clock <= 0.0:
				next(5, 0.9)
		5:
			pose(7)
			if clock <= 0.0:
				rest_up(1.4)


## Ember golem: walks up, lifts both fists and shakes the ground around it.
func slam(delta: float) -> void:
	clock -= delta
	match phase:
		0:
			idle()
			var gap := distance_to_player()
			if gap < 5.5 and gap > 1.1:
				velocity += toward_player() * 1.1
			if clock <= 0.0 and gap < 1.6:
				next(1, 0.7)
		1:
			pose(4 if clock > 0.45 else 5)
			if clock <= 0.0:
				Effects.ring(get_parent(), global_position, traits.color, SLAM_REACH, 1.0)
				Sfx.at("quake", global_position)
				Effects.burst(get_parent(), global_position + Vector3(0, 0.1, 0.2), traits.color, 22, 3.6)
				if distance_to_player() < SLAM_REACH:
					player.get_node("Combat").receive(1, global_position, self)
				if stun <= 0.0:
					next(2, 0.35)
		2:
			pose(6)
			if clock <= 0.0:
				next(3, 0.8)
		3:
			pose(7)
			if clock <= 0.0:
				rest_up(0.8)


func hit(damage: int, from: Vector3, push: float, stun_time: float, cause := "") -> void:
	if not alive or buried:
		return
	health -= damage
	Sfx.at("stun" if damage == 0 else HIT_SOUNDS.get(kind, "hit"), global_position)
	stun = maxf(stun, maxf(stun_time, 0.25))
	rest_up(0.0 if traits.style == "spit" else 0.6)
	sprite.position.x = 0.0
	var away := global_position - from
	away.y = 0.0
	if traits.style != "spit":
		knock = away.normalized() * push * (0.4 if traits.style in ["volley", "slam"] else 1.0)
	Effects.burst(get_parent(), global_position + Vector3(0, 0.5, 0.2), Color("fff3c0"), 8)
	create_tween().tween_method(func(v: float) -> void: sprite.set_instance_shader_parameter("flash", v), 1.0, 0.0, 0.2)
	if health <= 0:
		Controls.rumble(0.5, 0.6, 0.2)
		die(cause, away)
	elif damage > 0:
		Controls.rumble(0.5, 0.2, 0.12)


func die(cause: String, direction: Vector3) -> void:
	alive = false
	Remains.of_enemy(self, cause, direction)
	Sfx.at("ice_break" if kind.ends_with("_ice") else "enemy_die", global_position)
	visible = false
	$Shape.set_deferred("disabled", true)
	Effects.burst(get_parent(), global_position + Vector3(0, 0.5, 0), traits.color, 26, 3.6)
	if randf() < 0.6:
		HeartPickup.drop(get_parent(), global_position)
	await get_tree().create_timer(14.0, false).timeout
	while home.distance_to(player.global_position) < 5.0:
		await get_tree().create_timer(2.0, false).timeout
	global_position = home
	velocity = Vector3.ZERO
	knock = Vector3.ZERO
	health = traits.health
	stun = 0.0
	rest_up(0.8)
	$Shape.disabled = false
	visible = true
	alive = true
