class_name SwingPose
extends Node
## How each weapon moves while it is used. Only looks: reach, damage and timing live in combat.gd.

const PIXEL := 1.0 / 24.0
const TILT := deg_to_rad(-65.0)
## "slash" alternates sides, "slam" comes from overhead, "spin" goes all the way round,
## "twirl" whirls above the head and lets go, "bash" and "push" go straight ahead.
const STYLES := {
	"stick": [
		{"way": "slash", "pull": 0.30, "lunge": 0.16},
		{"way": "slam", "pull": 0.55, "lunge": 0.14, "kick": 0.10},
		{"way": "slash", "pull": 0.22, "lunge": 0.10},
		{"way": "slash", "pull": 0.18, "lunge": 0.20},
	],
	"stone": [
		{"way": "spin", "pull": 0.60, "lunge": 0.06, "kick": 0.04},
		{"way": "twirl", "pull": 0.0, "lunge": 0.05},
		{"way": "bash", "pull": 0.16, "lunge": 0.14},
		{"way": "push", "pull": 0.12, "lunge": 0.08, "kick": 0.03},
	],
}
## Hand at the start and at the end of a slash, in pixels of the body frame, then how far in front it is.
const HANDS := {
	"down": [Vector3(26.5, 14.0, 0.08), Vector3(12.0, 25.0, 0.14)],
	"up": [Vector3(5.0, 15.0, -0.08), Vector3(25.0, 17.0, -0.14)],
	"side": [Vector3(24.0, 14.0, -0.08), Vector3(23.0, 25.0, 0.14)],
}
const SHOULDERS := {"down": Vector2(21, 20), "up": Vector2(10, 20), "side": Vector2(16, 20)}
const COMBO_TIME := 0.45
## Part of the sweep spent cutting. The rest is the weapon's own weight carrying it past the end.
const CUT := 0.62
const CARRY_ON := 0.34
const GHOSTS := 5
const GHOST_LIFE := 0.13
const DUST := Color("d8c7a6")

var player: Player
var time_eye: Node3D
var slash: MeshInstance3D
var style := {}
var move := {}
var side := 1.0
var rested := 1.0
var last_weapon: Relic
var carried := Transform3D.IDENTITY
var body_moved := false
var kicked := false
var camera_kick: Tween
var flat_basis := Basis.IDENTITY
var planted := false
## 0 standing still, 1 at full run.
var rush := 0.0
var ghosts: Array[Sprite3D] = []
var next_ghost := 0
var since_ghost := 0
var last_tip := Vector3.ZERO


func setup(owner_player: Player, eye: Node3D, trail: MeshInstance3D) -> void:
	player = owner_player
	time_eye = eye
	slash = trail
	flat_basis = trail.transform.basis
	for i in GHOSTS:
		var ghost := Sprite3D.new()
		ghost.top_level = true
		ghost.visible = false
		ghost.shaded = false
		ghost.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		ghost.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		time_eye.add_child(ghost)
		ghosts.append(ghost)


func _physics_process(delta: float) -> void:
	for ghost in ghosts:
		if ghost.visible:
			ghost.modulate.a -= delta * 0.5 / GHOST_LIFE
			ghost.visible = ghost.modulate.a > 0.0
	if not player.swinging:
		rested += delta
		if body_moved:
			settle_body(delta)


func begin(weapon: Relic, new_move: Dictionary) -> void:
	move = new_move
	style = STYLES[weapon.kind][weapon.era]
	# Blows in a row come back from the side where the last one ended.
	side = -side if style.way == "slash" and rested < COMBO_TIME and last_weapon == weapon else 1.0
	last_weapon = weapon
	rested = 0.0
	kicked = false
	planted = false
	since_ghost = 0
	last_tip = Vector3.ZERO
	carried = weapon.transform
	if carried.basis.determinant() < 0.0:
		carried.basis = carried.basis.scaled_local(Vector3(-1, 1, 1))
	carried.basis = carried.basis.orthonormalized()


func pose(clock: float) -> void:
	rested = 0.0
	rush = clampf(Vector2(player.velocity.x, player.velocity.z).length() / player.run_speed, 0.0, 1.0)
	var ready := clampf(clock / move.wind, 0.0, 1.0)
	var raw := clampf((clock - move.wind) / move.sweep, 0.0, 1.0)
	var after := maxf(clock - move.wind - move.sweep, 0.0) / 0.08
	var target: Transform3D
	var hand: Vector3
	step(raw)
	match style.way:
		"slam":
			var fall := pow(minf(raw * 2.0, 1.0), 2.2)
			hand = overhead(fall)
			# The weapon bounces off the ground.
			var bounce := sin(clampf(raw * 2.0 - 1.0, 0.0, 1.0) * PI) * 0.22
			target = Transform3D(standing(lerpf(-style.pull, deg_to_rad(98.0), fall) - bounce), Vector3.ZERO)
			move_body(-0.6 * ready + 1.7 * fall, 0.2 * sin(minf(ready * 0.5 + fall * 0.5, 1.0) * PI), -0.05 * ready * (1.0 - fall) + 0.13 * fall * (1.0 - after), -7.0 * ready * (1.0 - fall) + 10.0 * fall * (1.0 - after))
			if fall >= 1.0:
				kick()
		"spin":
			var turned := smoothstep(0.0, 1.0, raw)
			var angle: float = heading() + mirror() * (lerpf(-PI, PI, turned) - style.pull * smoothstep(0.0, 1.0, ready) * (1.0 - turned))
			hand = around(angle)
			target = Transform3D(lying(angle), Vector3.ZERO)
			move_body(sin(raw * PI), 0.05 * sin(raw * PI), 0.07 * ready * (1.0 - raw), 0.0, sin(raw * TAU) * 7.0)
			if raw > 0.5:
				kick()
		"twirl":
			var whirl := minf(raw * 2.0, 1.0)
			var let_go := maxf(raw * 2.0 - 1.0, 0.0)
			var angle: float = heading() + mirror() * (whirl - 1.0) * TAU * 1.5
			hand = overhead(let_go * 0.6)
			target = Transform3D(lying(angle), Vector3.ZERO).interpolate_with(Transform3D(standing(deg_to_rad(115.0)), Vector3.ZERO), smoothstep(0.0, 1.0, let_go))
			move_body(let_go, 0.0, 0.05 * let_go * (1.0 - after), -5.0 * (1.0 - let_go) + 8.0 * let_go * (1.0 - after))
		"bash", "push":
			var out := sin(minf(raw * 1.25, 1.0) * PI * 0.5) if raw < 0.8 else 1.0 - (raw - 0.8)
			var heavy: bool = style.way == "bash"
			hand = ahead(lerpf(-style.pull * ready, 0.45 if heavy else 0.42, out))
			# A rock is raised to the shoulder and comes down on the target.
			hand.y += (0.42 * ready * (1.0 - out)) if heavy else 0.0
			# From the front and back a rock that tips over would only look flat.
			var tip := lerpf(-35.0, 42.0, out) * (1.0 if player.facing == "side" else 0.3) if heavy else 18.0 * out
			target = Transform3D(standing(deg_to_rad(tip)), Vector3.ZERO)
			var recoil := 0.0 if heavy or raw < 0.5 else sin((raw - 0.5) * TAU) * 1.6
			move_body(-0.7 * ready + 1.9 * out - recoil, 0.0, 0.08 * out * (1.0 - after), -7.0 * ready * (1.0 - out) + 9.0 * out * (1.0 - after) - recoil * 6.0)
			if style.way == "push":
				var charge := smoothstep(0.0, 1.0, ready) if raw < 0.5 else 0.0
				var swell := 1.0 + 0.4 * charge if raw < 0.5 else lerpf(0.45, 1.0, (raw - 0.5) * 2.0)
				target.basis = target.basis.scaled(Vector3.ONE * swell)
				if raw >= 0.5:
					kick()
		_:
			var turned := cut(raw)
			var speed := sin(clampf(raw / CUT, 0.0, 1.0) * PI)
			var half: float = deg_to_rad(move.arc) * 0.5
			# Pull back first, cut through fast, then let the weight carry the blade on and bring it back.
			var past := sin(clampf((raw - CUT) / (1.0 - CUT), 0.0, 1.0) * PI * 0.5)
			var angle: float = lerpf(-half, half, turned) - style.pull * 1.6 * smoothstep(0.0, 1.0, ready) * (1.0 - turned) + CARRY_ON * past * (1.0 - 0.6 * after)
			angle = heading() + mirror() * side * angle
			hand = between(turned if side > 0.0 else 1.0 - turned)
			target = Transform3D(lying(angle).scaled_local(Vector3(1.0, 1.0 + 0.16 * speed, 1.0)), Vector3.ZERO)
			var strain := turned * (1.0 - 0.7 * after)
			move_body(-0.8 * ready * (1.0 - turned) + 1.4 * strain, 0.05 * speed, 0.06 * ready * (1.0 - turned) + 0.06 * past * (1.0 - after), -6.0 * ready * (1.0 - turned) + 9.0 * strain, side * lerpf(-5.0 * ready, 6.0, turned) * (1.0 - after))
	# The hand rides on the body, which goes up and down with the legs.
	target.origin = hand + Vector3(0, body_bob() * PIXEL, 0) + player.look_direction() * (0.06 * rush)
	if ready < 1.0:
		var blend := ease_out(ready)
		var size := target.basis.get_scale()
		var turn := carried.basis.get_rotation_quaternion().slerp(target.basis.get_rotation_quaternion(), blend)
		target = Transform3D(Basis(turn).scaled_local(size), carried.origin.lerp(target.origin, blend))
	time_eye.held.transform = target
	show_arm(target.origin)
	if raw > 0.0:
		leave_ghost()


## How much of the cut is done: a quick start, full speed in the middle and a dead stop.
func cut(raw: float) -> float:
	var t := clampf(raw / CUT, 0.0, 1.0)
	return lerpf(ease_out(t), smoothstep(0.0, 1.0, t), 0.6)


func body_bob() -> float:
	return Player.bob(player.sprite.frame % Player.COLUMNS)


## Lift a foot while winding up and plant it when the blow goes out. Runners keep running.
func step(raw: float) -> void:
	var second: bool = side < 0.0
	if style.way == "spin" and raw > 0.0 and raw < 1.0:
		player.strike_column = [4, 5, 7, 2][int(raw * 4.0)]
	elif raw <= 0.0:
		player.strike_column = 4 if second else 7
	else:
		player.strike_column = 5 if second else 2
	if raw > 0.0 and not planted:
		planted = true
		if player.is_on_floor() and not player.riding:
			var back := player.look_direction() * (-0.35 if rush > 0.6 else 0.2)
			Effects.burst(player.get_parent(), player.global_position + back + Vector3(0, 0.08, 0.05), DUST, 9 if rush > 0.6 else 5, 1.7)


## Faint copies of the weapon along its way, so fast blows can be read.
func leave_ghost() -> void:
	var drawn: Sprite3D = time_eye.held.sprite
	var tip: Vector3 = time_eye.held.transform * Vector3(0, 0.8, 0)
	var moved := tip.distance_to(last_tip)
	last_tip = tip
	if moved < 0.09:
		return
	since_ghost += 1
	if since_ghost % 2 == 1:
		return
	var ghost := ghosts[next_ghost]
	next_ghost = (next_ghost + 1) % GHOSTS
	ghost.texture = drawn.texture
	ghost.hframes = drawn.hframes
	ghost.vframes = drawn.vframes
	ghost.frame = drawn.frame
	ghost.offset = drawn.offset
	ghost.pixel_size = drawn.pixel_size
	ghost.global_transform = drawn.global_transform.translated(Vector3(0, 0, -0.02))
	var color: Color = move.color
	ghost.modulate = Color(color.r * 1.3, color.g * 1.3, color.b * 1.3, 0.5)
	ghost.visible = true


func ease_out(value: float) -> float:
	return 1.0 - pow(1.0 - value, 2.6)


func heading() -> float:
	var look := player.look_direction()
	return atan2(look.x, -look.z)


func mirror() -> float:
	return -1.0 if player.look_direction().x < -0.5 else 1.0


## The weapon lying in the plane of the cut, tilted towards the camera.
func lying(angle: float) -> Basis:
	return Basis(Vector3.RIGHT, TILT) * Basis(Vector3.BACK, -angle)


## The weapon standing up, then falling forwards.
func standing(angle: float) -> Basis:
	return Basis(Vector3.UP.cross(player.look_direction()).normalized(), angle)


func to_space(pixel: Vector3) -> Vector3:
	return Vector3((pixel.x - 16.0) * mirror() * PIXEL, (37.5 - pixel.y) * PIXEL, pixel.z)


func between(amount: float) -> Vector3:
	var ends: Array = HANDS[player.facing]
	var at: Vector3 = to_space(ends[0]).lerp(to_space(ends[1]), amount)
	# The arm swings out instead of cutting straight across the chest.
	return at + player.look_direction() * Vector3(1, 0, 0.35) * sin(amount * PI) * 0.16


func overhead(fall: float) -> Vector3:
	var look := player.look_direction()
	var high := Vector3(0, 1.32, 0.05) + look * -0.04
	var low := Vector3(0, 0.52, 0.0) + look * 0.36 + aside()
	return high.lerp(low, fall) + look * sin(fall * PI) * 0.14


func ahead(amount: float) -> Vector3:
	return Vector3(0, 0.62, 0) + player.look_direction() * (0.26 + amount) + aside()


## Seen from behind the body would hide the blow, so it goes out past the arm.
func aside() -> Vector3:
	return Vector3(-0.42, 0.22, 0) if player.facing == "up" else Vector3.ZERO


func around(angle: float) -> Vector3:
	return Vector3(0, 0.62, 0) + Basis(Vector3.RIGHT, TILT) * Vector3(sin(angle), cos(angle), 0) * 0.34


func show_arm(grip: Vector3) -> void:
	var arm: CarryingArm = time_eye.arm
	var flip := mirror()
	arm.visible = true
	arm.flip_h = player.sprite.flip_h
	arm.position.z = grip.z + 0.02
	var fist := Vector2(16.0 + grip.x * flip / PIXEL, 37.5 - grip.y / PIXEL)
	arm.lit = true
	var shoulder: Vector2 = SHOULDERS[player.facing] + Vector2(2.0 if player.facing == "side" and rush > 0.6 else 0.0, -body_bob())
	arm.reach(fist.clamp(Vector2(2, 3), Vector2(30, 37)), shoulder, true, time_eye.skin())


## The whole body goes with the blow: "forward" from -1 to 1, a hop, a squash and, in degrees, how far it
## leans into it (seen from the side) or twists with it (seen from the front and back).
func move_body(forward: float, hop: float, squash: float, lean := 0.0, twist := 0.0) -> void:
	body_moved = true
	var step: Vector3 = player.look_direction() * style.lunge * forward
	var tilt := deg_to_rad(-lean * (1.0 + 0.2 * rush) * mirror() if player.facing == "side" else twist)
	for node: Node3D in [player.sprite, time_eye]:
		node.position.x = step.x
		node.position.z = step.z
		if not player.riding:
			node.rotation.z = tilt
			node.position.y = hop
	player.sprite.scale = Vector3(1.0 + squash, 1.0 - squash, 1.0)


func settle_body(delta: float) -> void:
	var amount := 1.0 - exp(-20.0 * delta)
	var left := Vector3(player.sprite.position.x, 0, player.sprite.position.z)
	body_moved = left.length() > 0.004 or (not player.riding and absf(player.sprite.rotation.z) > 0.005) or absf(player.sprite.scale.y - 1.0) > 0.004
	for node: Node3D in [player.sprite, time_eye]:
		var goal := Vector3(0, node.position.y if player.riding else 0.0, 0)
		node.position = node.position.lerp(goal, amount) if body_moved else goal
		if not player.riding:
			node.rotation.z = lerpf(node.rotation.z, 0.0, amount) if body_moved else 0.0
	player.sprite.scale = player.sprite.scale.lerp(Vector3.ONE, amount) if body_moved else Vector3.ONE


func kick() -> void:
	if kicked or not style.has("kick"):
		return
	kicked = true
	shake(style.kick)


func shake(amount: float) -> void:
	var camera := player.get_viewport().get_camera_3d()
	if camera_kick:
		camera_kick.kill()
	camera_kick = create_tween()
	for i in 4:
		camera_kick.tween_property(camera, "v_offset", amount * (0.5 - i % 2) * 2.0 * (1.0 - i * 0.25), 0.035)
	camera_kick.tween_property(camera, "v_offset", 0.0, 0.05)


## Trail behind the blade. Returns false for the moves that leave none.
func draw_trail(progress: float) -> bool:
	if style.way in ["bash", "push", "twirl"]:
		return false
	var arc := deg_to_rad(move.arc)
	var head := 0.0
	var tail := 0.0
	var way := mirror() * side
	slash.transform.basis = flat_basis
	slash.position = Vector3(0, 0.55, 0)
	match style.way:
		"slam":
			var fall := pow(minf(progress * 2.0, 1.0), 2.2)
			var look := player.look_direction()
			slash.transform.basis = Basis(look, Vector3.UP, look.cross(Vector3.UP))
			slash.position = Vector3(0, 0.75, 0) + look * 0.1
			way = 1.0
			head = lerpf(-style.pull, deg_to_rad(98.0), fall)
			tail = deg_to_rad(120.0) * fall * (1.0 - maxf(progress * 2.0 - 1.0, 0.0))
		"spin":
			head = heading() + way * lerpf(-PI, PI, smoothstep(0.0, 1.0, progress))
			tail = deg_to_rad(250.0) * smoothstep(0.0, 0.5, progress)
		_:
			var turned := cut(progress)
			head = heading() + way * (lerpf(-arc * 0.5, arc * 0.5, turned) + 0.1 * turned)
			# It stretches out with the cut and then catches up with the blade.
			tail = arc * turned * lerpf(0.95, 0.12, smoothstep(CUT * 0.8, 1.0, progress))
	var material: ShaderMaterial = slash.material_override
	material.set_shader_parameter("color", move.color)
	material.set_shader_parameter("turn", way)
	material.set_shader_parameter("outer", move.reach * (0.82 if style.way == "slam" else 1.0))
	material.set_shader_parameter("head", head)
	material.set_shader_parameter("tail", maxf(tail, 0.05))
	material.set_shader_parameter("fade", 1.0)
	return true
