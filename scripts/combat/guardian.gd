class_name Guardian
extends Enemy
## Knight behind a metal shield. It reads the pole of the player's magnet: the one that pulls drags the
## player into a heavy blow, and the one that pushes tears the shield away.

enum { CALM, PULLED, PUSHED, BARE }

const SHIELD := preload("res://art/combat/guardian_shield.png")
const RIGHT_ROW := 2
const TINTS := {CALM: Color("ffe08a"), PULLED: Color("ff5a50"), PUSHED: Color("5aa0ff"), BARE: Color("ffe08a")}
const HEAVY := 4
const SIGHT := 7.0
const REACH := 1.55
const TURN_TIME := 0.55
const STRAIN := 0.5
const BARE_TIME := 6.0
const HALF_COVER := 75.0

static var explained := false

var armed := true
var side := 1.0
var turning := 0.0
var strain := 0.0
var bare := 0.0
var clang := 0.0
var glow: OmniLight3D
var shield: Sprite3D

@onready var magnet: Magnet = player.get_node("Magnet")
@onready var timeline: Control = get_tree().get_first_node_in_group("timeline_panel")


func _ready() -> void:
	super()
	kind = "guardian"
	traits = {"style": "guard", "health": 6, "color": Color("a6bad8")}
	health = traits.health
	stars.position.y = 0.9
	add_to_group("shields")
	glow = OmniLight3D.new()
	glow.omni_range = 2.2
	glow.position = Vector3(0, 0.5, 1.0)
	add_child(glow)


## Which pole the player carries, as long as the magnet is on.
func mood() -> int:
	if not armed:
		return BARE
	if not magnet.owned or not magnet.equipped or distance_to_player() > SIGHT:
		return CALM
	return PULLED if magnet.pole == Magnet.ATTRACT else PUSHED


func pose(column: int) -> void:
	sprite.frame = (mood() * RIGHT_ROW + (1 if side < 0.0 else 0)) * POSES + column


func is_metal() -> bool:
	return armed and alive


## Falling breaks the set; it comes back whole.
func _process(_delta: float) -> void:
	if not alive and glow.visible:
		glow.visible = false
		armed = false
		drop_shield()
	elif alive and not glow.visible:
		glow.visible = true
		take_shield()


func act(delta: float) -> void:
	clock -= delta
	clang -= delta
	glow.light_color = TINTS[mood()]
	glow.light_energy = 0.55 if mood() in [PULLED, PUSHED] else 0.2
	if not armed:
		run_bare(delta)
		return
	strain = maxf(strain - delta * 0.5, 0.0)
	var gap := distance_to_player()
	if held_by(Magnet.ATTRACT) and phase != 2:
		face(delta, true)
		pose(5)
		if gap < REACH:
			strike()
		return
	if mood() == PULLED and phase != 2 and gap < 0.95 and covered(player.global_position):
		strike()
		return
	match phase:
		0:
			face(delta, false)
			idle()
			if gap < SIGHT and gap > REACH * 0.8:
				velocity += toward_player() * 1.1
			if clock <= 0.0 and gap < REACH:
				next(1, 0.6)
		1:
			pose(4 if clock > 0.35 else 5)
			if clock <= 0.0:
				strike()
		2:
			pose(6 if clock > 0.75 else 7)
			if clock > 0.95:
				velocity += Vector3(side * 3.0, 0, 0)
			if clock <= 0.0:
				rest_up(0.7)


func held_by(pole: int) -> bool:
	return player.magnetic and magnet.target == self and magnet.pole == pole


## It takes a moment to turn around: that is the chance to get behind the shield.
func face(delta: float, at_once: bool) -> void:
	var ahead := player.global_position.x - global_position.x
	var behind := absf(ahead) > 0.15 and signf(ahead) != side
	turning = turning + delta if behind else 0.0
	if behind and (at_once or turning > TURN_TIME):
		side = signf(ahead)
		turning = 0.0


func strike() -> void:
	var punish := mood() == PULLED
	next(2, 1.1)
	Sfx.at("dash", global_position)
	if distance_to_player() > REACH + 0.25:
		return
	if player.get_node("Combat").receive(HEAVY if punish else 1, global_position, self) != "hit" or not punish:
		return
	Sfx.at("quake", global_position)
	Sfx.at("block_metal", global_position)
	Effects.ring(get_parent(), player.global_position, TINTS[PULLED], 2.0, 1.0)
	Controls.rumble(1.0, 1.0, 0.45)
	magnet.jam()
	player.push(toward_player() * 14.0)
	explain("Con el polo de atraer te arrastra hacia el golpe. Cambia de polo con %s y arráncaselo." % Controls.key("pole"))


## Called while the magnet of the player holds the shield with the pole that pushes.
func repel(delta: float) -> void:
	strain += delta * 1.5
	sprite.position.x = sin(strain * 80.0) * 0.04
	knock = knock.move_toward(-toward_player() * 2.4, 60.0 * delta)
	if strain >= STRAIN:
		lose_shield()


func lose_shield() -> void:
	armed = false
	bare = BARE_TIME
	strain = 0.0
	sprite.position.x = 0.0
	stun = 1.6
	rest_up(0.6)
	var way := -toward_player()
	var from := global_position + Vector3(way.x * 0.3, 0.7, way.z * 0.3)
	var spot := landing(way)
	shield = Sprite3D.new()
	shield.texture = SHIELD
	shield.pixel_size = 1.0 / 24.0
	shield.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	shield.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	shield.shaded = true
	get_parent().add_child(shield)
	shield.global_position = from
	fly(from, spot, 0.5, TAU * 2.0, PI * 0.5)
	Sfx.at("block_metal", global_position)
	Sfx.at("swing_heavy", global_position)
	Effects.ring(get_parent(), global_position, TINTS[PUSHED], 1.6, 1.0)
	Controls.rumble(0.6, 0.5, 0.2)


func landing(way: Vector3) -> Vector3:
	var from := global_position + Vector3.UP * 0.5
	var query := PhysicsRayQueryParameters3D.create(from, from + way * 2.8, collision_mask)
	query.exclude = [get_rid(), player.get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	var length := 2.4 if hit.is_empty() else maxf(from.distance_to(hit.position) - 0.4, 0.0)
	return global_position + way * length + Vector3.UP * 0.3


func fly(from: Vector3, to: Vector3, time: float, turns: float, rest_angle: float) -> Tween:
	var piece := shield
	var flight := piece.create_tween()
	flight.tween_method(func(t: float) -> void:
		piece.global_position = from.lerp(to, t) + Vector3.UP * sin(t * PI) * 1.1
		piece.rotation.z = turns * t + rest_angle * t, 0.0, 1.0, time)
	flight.tween_callback(func() -> void: Sfx.at("crate_metal", to))
	return flight


## Without the shield it keeps away until it can call it back.
func run_bare(delta: float) -> void:
	bare -= delta
	face(delta, true)
	idle()
	if distance_to_player() < 3.2:
		velocity -= toward_player() * 1.5
	if bare > 0.0 or not is_instance_valid(shield):
		if bare <= 0.0:
			take_shield()
		return
	bare = INF
	shield.rotation.z = 0.0
	fly(shield.global_position, global_position + Vector3.UP * 0.7, 0.4, -TAU, 0.0).tween_callback(take_shield)


func take_shield() -> void:
	drop_shield()
	armed = true
	strain = 0.0
	rest_up(0.6)


func drop_shield() -> void:
	if is_instance_valid(shield):
		shield.queue_free()
	shield = null


## The shield stops everything from its side, except right after a blow.
func covered(from: Vector3) -> bool:
	if not armed or phase == 2 or stun > 0.0:
		return false
	var way := from - global_position
	way.y = 0.0
	return rad_to_deg(way.angle_to(Vector3(side, 0, 0))) < HALF_COVER


func hit(damage: int, from: Vector3, push: float, stun_time: float, cause := "") -> void:
	if not alive or not covered(from):
		super(damage, from, push, stun_time, cause)
		return
	if clang > 0.0:
		return
	clang = 0.2
	Sfx.at("block_metal", global_position)
	Effects.burst(get_parent(), global_position + Vector3(side * 0.5, 0.6, 0.2), Color("ffe9a0"), 10, 3.0)
	Controls.rumble(0.6, 0.2, 0.1)
	if magnet.owned:
		explain("Detiene los golpes de frente. Con el polo de repeler (%s) se lo arrancas." % Controls.key("pole"))


func explain(words: String) -> void:
	if explained:
		return
	explained = true
	timeline.show_toast(magnet.icon(), "Escudo de metal", words)


func _exit_tree() -> void:
	drop_shield()
