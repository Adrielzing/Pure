extends Node3D

const TOTAL := 10
const TILT := -65.0
const BLADE := {"look": "blade", "speed": 10.0, "life": 0.7, "damage": 2, "color": Color("4df0ff"), "pierce": true, "width": 0.85, "push": 4.0}
const PEBBLE := {"look": "pebble", "speed": 13.0, "life": 0.8, "damage": 2, "color": Color("ffd35a"), "stun": 0.8, "push": 5.0}
const PLASMA := {"look": "plasma", "speed": 5.5, "life": 1.5, "damage": 2, "color": Color("d870ff"), "homing": 4.0, "area": 1.8}
const MOVES := {
	"stick": [
		{"damage": 2, "reach": 1.7, "arc": 190.0, "wind": 0.07, "sweep": 0.17, "push": 8.0, "color": Color("dfe9ff"), "sharp": true},
		{"damage": 2, "reach": 1.5, "arc": 120.0, "wind": 0.16, "sweep": 0.14, "push": 4.0, "color": Color("ffbe3d"), "sharp": true, "quake": 2.6, "stun": 1.8},
		{"damage": 1, "reach": 1.25, "arc": 110.0, "wind": 0.07, "sweep": 0.15, "push": 4.0, "color": Color("d8c39a")},
		{"damage": 2, "reach": 1.6, "arc": 150.0, "wind": 0.04, "sweep": 0.13, "push": 3.0, "color": Color("4df0ff"), "sharp": true, "shot": BLADE},
	],
	"stone": [
		{"damage": 3, "reach": 1.8, "arc": 360.0, "wind": 0.18, "sweep": 0.36, "push": 12.0, "color": Color("b9c3d4"), "sharp": true},
		{"damage": 0, "reach": 0.0, "arc": 360.0, "wind": 0.02, "sweep": 0.26, "push": 0.0, "color": Color("ffd35a"), "shot": PEBBLE},
		{"damage": 1, "reach": 1.0, "arc": 80.0, "wind": 0.08, "sweep": 0.14, "push": 5.0, "color": Color("b7aeb0")},
		{"damage": 0, "reach": 0.0, "arc": 50.0, "wind": 0.12, "sweep": 0.16, "push": 0.0, "color": Color("d870ff"), "shot": PLASMA},
	],
}
const SHIELDS := [
	{"push": 11.0, "damage": 1, "stun": 0.4, "recoil": 0.0, "color": Color("dfe9ff")},
	{"push": 3.0, "damage": 0, "stun": 2.2, "recoil": 0.0, "color": Color("ffbe3d"), "sun": 3.2},
	{"push": 5.0, "damage": 0, "stun": 0.2, "recoil": 5.0, "color": Color("d8c39a")},
	{"push": 8.0, "damage": 0, "stun": 0.5, "recoil": 0.0, "color": Color("4df0ff"), "reflect": true, "around": true},
]
const SWINGS := {"stick": ["swing", "swing", "swing_light", "laser_swing"], "stone": ["swing_heavy", "swing_light", "swing_light", "swing_light"]}
const BLOCKS := ["block_metal", "block_wood", "block_wood", "block_energy"]

var health := TOTAL
var move := {}
var clock := 0.0
var progress := 0.0
var fired := false
var struck: Array[Node] = []
var safe_time := 0.0
var spawn := Vector3.ZERO
var slash_fade: Tween
var tufts: Array[Dictionary] = []

@onready var player: Player = get_parent()
@onready var time_eye: Node3D = $"../TimeEye"
@onready var slash: MeshInstance3D = $Slash
@onready var life_circle: Control = get_tree().get_first_node_in_group("life_circle")


func _ready() -> void:
	slash.visible = false
	life_circle.show_health.call_deferred(health, TOTAL)


func enter_level(at: Vector3) -> void:
	spawn = at
	tufts.clear()
	for field: MultiMeshInstance3D in get_tree().get_nodes_in_group("tufts"):
		for i in field.multimesh.instance_count:
			tufts.append({"mesh": field.multimesh, "index": i, "at": field.global_transform * field.multimesh.get_instance_transform(i).origin})


func _physics_process(delta: float) -> void:
	safe_time = maxf(safe_time - delta, 0.0)
	player.sprite.visible = safe_time <= 0.0 or int(safe_time * 14.0) % 2 == 0
	if player.swinging:
		swing(delta)
	var free := not player.touching and not player.travelling and not player.swinging
	player.guarding = free and not player.charging and not player.riding and time_eye.shield != null and Input.is_action_pressed("defend")
	if free and not player.guarding and not player.magnetic and not player.charging and time_eye.held and Input.is_action_just_pressed("attack"):
		begin()


func begin() -> void:
	move = MOVES[time_eye.held.kind][time_eye.held.era]
	clock = 0.0
	progress = 0.0
	fired = false
	struck.clear()
	player.swinging = true
	player.strike = false
	pose_weapon(0.0)


func swing(delta: float) -> void:
	clock += delta
	progress = clampf((clock - move.wind) / move.sweep, 0.0, 1.0)
	if progress > 0.0 and not player.strike:
		Sfx.at(SWINGS[time_eye.held.kind][time_eye.held.era], player.global_position)
	player.strike = progress > 0.0
	pose_weapon(progress)
	if progress > 0.0 and move.damage > 0:
		draw_slash()
		strike_enemies()
		strike_trees()
		strike_crates()
		if time_eye.held == null:
			return
	if progress >= 0.5 and not fired:
		fired = true
		release_power()
	if clock > move.wind + move.sweep + 0.08:
		player.swinging = false
		fade_slash()


func heading() -> float:
	var look := player.look_direction()
	return atan2(look.x, -look.z)


func turn() -> float:
	return -1.0 if player.look_direction().x < -0.5 else 1.0


func pose_weapon(amount: float) -> void:
	var half := deg_to_rad(move.arc) * 0.5
	var angle: float = heading() + turn() * lerpf(-half, half, amount)
	var plane := Basis(Vector3.RIGHT, deg_to_rad(TILT))
	time_eye.held.transform = Transform3D(plane * Basis(Vector3.BACK, -angle), Vector3(0, 0.55, 0) + plane * Vector3(sin(angle), cos(angle), 0) * 0.32)


func draw_slash() -> void:
	if slash_fade:
		slash_fade.kill()
	var arc := deg_to_rad(move.arc)
	var material: ShaderMaterial = slash.material_override
	slash.visible = true
	material.set_shader_parameter("color", move.color)
	material.set_shader_parameter("turn", turn())
	material.set_shader_parameter("outer", move.reach)
	material.set_shader_parameter("head", heading() + turn() * lerpf(-arc * 0.5, arc * 0.5, progress))
	material.set_shader_parameter("tail", maxf(arc * progress * 0.85, 0.05))
	material.set_shader_parameter("fade", 1.0)


func fade_slash() -> void:
	slash_fade = create_tween()
	slash_fade.tween_property(slash.material_override, "shader_parameter/fade", 0.0, 0.1)
	slash_fade.tween_callback(slash.hide)


func covers(at: Vector3, extra: float) -> bool:
	var away := at - player.global_position
	var flat := Vector3(away.x, 0, away.z)
	if flat.length() > move.reach + extra or absf(away.y) > 1.2:
		return false
	return flat.length() < 0.3 or rad_to_deg(flat.angle_to(player.look_direction())) <= move.arc * 0.5


func strike_enemies() -> void:
	for enemy: Enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy.alive and not struck.has(enemy) and covers(enemy.global_position, 0.3):
			struck.append(enemy)
			enemy.hit(move.damage, player.global_position, move.push, move.get("stun", 0.0))


func strike_trees() -> void:
	for tree: Abstractable in get_tree().get_nodes_in_group("trees"):
		if not struck.has(tree) and covers(tree.closest_point(player.global_position), 0.0):
			struck.append(tree)
			tree.strike(player.global_position)
			Controls.rumble(0.3, 0.5, 0.15)


func strike_crates() -> void:
	var look := player.look_direction()
	for crate: AbstractCrate in get_tree().get_nodes_in_group("crates"):
		if struck.has(crate) or not touches(crate):
			continue
		struck.append(crate)
		var weapon: Relic = time_eye.held
		if weapon.kind == "stick" and weapon.era == Relic.Era.FUTURE:
			crate.split(look)
			Controls.rumble(0.8, 0.5, 0.25)
		elif weapon.kind == "stick" and weapon.era == Relic.Era.PRESENT and crate.is_hard():
			Effects.burst(player.get_parent(), crate.closest_face(player.global_position), crate.dust(), 8)
			Controls.rumble(0.9, 0.7, 0.25)
			player.swinging = false
			fade_slash()
			time_eye.break_held()
			return
		else:
			crate.shove(look)
			Controls.rumble(0.3, 0.7, 0.2)


func touches(crate: AbstractCrate) -> bool:
	return covers(crate.closest_face(player.global_position), 0.0) or covers(crate.center(), crate.edge * 0.5)


func release_power() -> void:
	var world := player.get_parent()
	var look := player.look_direction()
	if move.get("sharp", false):
		cut_grass()
	if move.has("shot"):
		Projectile.launch(world, player.global_position + Vector3(0, 0.6, 0) + look * 0.6, look, move.shot)
	if move.has("quake"):
		var center := player.global_position + look * 0.9
		Sfx.at("quake", center)
		Effects.ring(world, center, move.color, move.quake, 1.0)
		Controls.rumble(0.4, 0.8, 0.25)
		Effects.burst(world, center + Vector3(0, 0.1, 0), move.color, 24, 4.0)
		for enemy: Enemy in get_tree().get_nodes_in_group("enemies"):
			if enemy.alive and not struck.has(enemy) and enemy.global_position.distance_to(center) < move.quake:
				struck.append(enemy)
				enemy.hit(1, center, 4.0, move.stun)


func cut_grass() -> void:
	var cut := 0
	for i in range(tufts.size() - 1, -1, -1):
		var tuft := tufts[i]
		if covers(tuft.at, 0.0):
			tuft.mesh.set_instance_transform(tuft.index, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.001), Vector3(0, -50, 0)))
			tufts.remove_at(i)
			cut += 1
			Sfx.at("grass", tuft.at)
			if cut <= 6:
				Effects.burst(player.get_parent(), tuft.at + Vector3(0, 0.2, 0), Color("9abf5e"), 5, 2.0)


func receive(damage: int, from: Vector3, attacker: Enemy) -> String:
	if safe_time > 0.0 or player.travelling:
		return "ignored"
	var away := from - player.global_position
	away.y = 0.0
	if player.guarding:
		var power: Dictionary = SHIELDS[time_eye.shield.era]
		if power.get("around", false) or away.normalized().dot(player.look_direction()) > 0.25:
			return block(power, away.normalized(), attacker)
	health = maxi(health - damage, 0)
	Sfx.at("hurt", player.global_position)
	life_circle.show_health(health, TOTAL)
	safe_time = 1.0
	player.push(-away.normalized() * 7.0)
	Effects.burst(player.get_parent(), player.global_position + Vector3(0, 0.8, 0.2), Color("e8404a"), 12)
	if health == 0:
		Controls.rumble(1.0, 1.0, 0.7)
		faint()
	else:
		Controls.rumble(0.6, 0.9, 0.3)
	return "hit"


func block(power: Dictionary, direction: Vector3, attacker: Enemy) -> String:
	var world := player.get_parent()
	var at := player.global_position + direction * 0.5
	Effects.burst(world, at + Vector3(0, 0.7, 0.1), power.color, 14, 3.2)
	Sfx.at(BLOCKS[time_eye.shield.era], at)
	Effects.flash(world, at, power.color, 2.5)
	player.push(-direction * power.recoil)
	if attacker:
		attacker.hit(power.damage, player.global_position, power.push, power.stun)
	if power.has("sun"):
		Effects.ring(world, player.global_position, power.color, power.sun, 1.0)
		for enemy: Enemy in get_tree().get_nodes_in_group("enemies"):
			if enemy.alive and enemy != attacker and enemy.global_position.distance_to(player.global_position) < power.sun:
				enemy.hit(0, player.global_position, 2.0, power.stun)
	Controls.rumble(0.7, 0.3, 0.15)
	if power.get("reflect", false) and attacker == null:
		return "reflected"
	return "blocked"


func heal(amount: int) -> void:
	health = mini(health + amount, TOTAL)
	Sfx.at("heal", player.global_position)
	life_circle.show_health(health, TOTAL)
	Effects.burst(player.get_parent(), player.global_position + Vector3(0, 1.0, 0.2), Color("ff9a9a"), 12, 1.6, 1.0)


func faint() -> void:
	Sfx.at("faint", player.global_position)
	player.travelling = true
	player.swinging = false
	slash.visible = false
	if player.seeing:
		time_eye.toggle()
	var fall := create_tween()
	fall.tween_property(player.sprite, "rotation:z", PI * 0.5, 0.35)
	fall.tween_interval(0.7)
	fall.tween_callback(revive)


func revive() -> void:
	player.sprite.rotation.z = 0.0
	player.global_position = spawn
	player.velocity = Vector3.ZERO
	player.travelling = false
	health = TOTAL
	safe_time = 2.0
	life_circle.show_health(health, TOTAL)
