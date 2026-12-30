extends Node3D

@export var reach := 1.0
@export var sight_reach := 5.2
@export var sight_half_angle := 32.0
@export var stare_time := 0.4

## Where each weapon leans, away from the body, and how loosely it follows the hand.
const CARRY := {
	"stick": [{"lean": 20.0, "slack": 1.0}, {"lean": 26.0, "slack": 0.7}, {"lean": 24.0, "slack": 1.0}, {"lean": 22.0, "slack": 0.8}],
	"stone": [{"lean": 6.0, "slack": 1.3}, {"lean": 48.0, "slack": 2.2}, {"lean": 0.0, "slack": 0.3}, {"lean": 0.0, "slack": 0.3, "hover": 1.0}],
}
const SHIELD_SIZE := {"down": Vector3(0.62, 0.62, 1), "up": Vector3(0.62, 0.62, 1), "side": Vector3(0.52, 0.62, 1)}
const SOLE := 37.5
const SWAY_LIMIT := 26.0
const RAISED := {
	"down": {"at": Vector3(-1.0, 10.0, 0.16), "size": Vector3(0.84, 0.84, 1)},
	"up": {"at": Vector3(7.0, 14.0, -0.14), "size": Vector3(0.9, 0.9, 1)},
	"side": {"at": Vector3(9.0, 11.0, 0.1), "size": Vector3(0.5, 0.9, 1)},
}
const PIXEL := 1.0 / 24.0
const ERA_KEYS := ["era_1", "era_2", "era_3"]

var equipped := true
var held: Relic
var shield: Relic
var prepared := 0
var aim := Vector3.BACK
var wanted_aim := Vector3.BACK
var current_reach := 0.0
var focus: Tween
var eye_motion: Tween
var arm := CarryingArm.new()
var sway := 0.0
var sway_speed := 0.0
var last_speed := 0.0
var was_swinging := false
var gliding := {}
var shield_at := Vector3.ZERO
var shield_size := Vector3.ZERO
var shield_lift := 0.0
var shield_side := ""

@onready var player: Player = get_parent()
@onready var eye: Sprite3D = $Eye
@onready var light: OmniLight3D = $Light
@onready var burst: GPUParticles3D = $Burst
@onready var prompt: Control = get_tree().get_first_node_in_group("abstraction_panel")
@onready var timeline: Control = get_tree().get_first_node_in_group("timeline_panel")
@onready var camera: Camera3D = get_tree().get_first_node_in_group("game_camera")
@onready var vision: ColorRect = get_tree().get_first_node_in_group("time_vision")


func _ready() -> void:
	burst.material_override = burst.draw_pass_1.surface_get_material(0).duplicate()
	eye.visible = false
	add_child(arm)
	refresh_panel.call_deferred()
	get_tree().get_first_node_in_group("controls").changed.connect(refresh_panel)


func _process(_delta: float) -> void:
	if not vision.visible:
		return
	var view := camera.global_basis
	var values := {
		"reach": current_reach,
		"half_angle": deg_to_rad(sight_half_angle),
		"eye_position": player.global_position,
		"aim": Vector2(aim.x, aim.z),
		"camera_position": camera.global_position,
		"camera_right": view.x,
		"camera_up": view.y,
		"camera_forward": -view.z,
		"lens": tan(deg_to_rad(camera.fov) * 0.5),
	}
	for id: String in values:
		vision.material.set_shader_parameter(id, values[id])


func _physics_process(delta: float) -> void:
	carry(delta)
	watch_relics(delta)
	if player.touching or player.travelling:
		return
	if equipped:
		choose_era()
	if (equipped and Input.is_action_just_pressed("eye")) or (player.seeing and Input.is_action_just_pressed("cancel")):
		toggle()
	if player.seeing:
		look_around(delta)
	var near := nearest_relic()
	if near:
		prompt.show_prompt(Controls.key("touch") + "   Agarrar: " + near.form().name)
		if Input.is_action_just_pressed("touch") and not player.swinging:
			take(near)
	elif player.seeing:
		prompt.show_prompt("")
	if Input.is_action_just_pressed("drop") and not player.swinging and (held or shield):
		release()


func equip(on: bool) -> void:
	equipped = on
	if not on and player.seeing:
		toggle()
	refresh_panel()


func choose_era() -> void:
	var wanted := prepared
	for i in ERA_KEYS.size():
		if Input.is_action_just_pressed(ERA_KEYS[i]):
			wanted = Relic.CHOICES[i]
	if Input.is_action_just_pressed("era_next"):
		wanted = Relic.CHOICES[wrapi(Relic.CHOICES.find(prepared) + 1, 0, Relic.CHOICES.size())]
	if wanted == prepared:
		return
	prepared = wanted
	Sfx.ui("ui_move")
	var color: Color = Relic.ERAS[prepared].color
	create_tween().tween_property(vision.material, "shader_parameter/era_color", color, 0.3)
	light.light_color = color
	refresh_panel()


func toggle() -> void:
	player.seeing = not player.seeing
	var on := player.seeing
	if on:
		aim = player.look_direction()
		wanted_aim = aim
		vision.visible = true
		vision.material.set_shader_parameter("era_color", Relic.ERAS[prepared].color)
		light.light_color = Relic.ERAS[prepared].color
	open_eye(on)
	Sfx.at("eye_open" if on else "eye_close", player.global_position)
	refresh_panel()
	if focus:
		focus.kill()
	focus = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	focus.tween_property(vision.material, "shader_parameter/strength", 1.0 if on else 0.0, 0.4)
	focus.tween_property(self, "current_reach", sight_reach if on else 0.0, 0.5)
	focus.tween_property(camera, "zoom", 0.86 if on else 1.0, 0.6)
	focus.tween_property(light, "light_energy", 0.8 if on else 0.0, 0.4)
	if not on:
		focus.tween_property(camera, "shift", Vector3.ZERO, 0.6)
		focus.chain().tween_callback(vision.hide)


func look_around(delta: float) -> void:
	var input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if input.length() > 0.1:
		wanted_aim = Vector3(input.x, 0, input.y).normalized()
	var turn := wrapf(atan2(wanted_aim.x, wanted_aim.z) - atan2(aim.x, aim.z), -PI, PI)
	aim = aim.rotated(Vector3.UP, turn * (1.0 - exp(-10.0 * delta))).normalized()
	camera.shift = camera.shift.lerp(aim * 1.3, 1.0 - exp(-3.0 * delta))
	eye.position.y = 2.1 + sin(Time.get_ticks_msec() * 0.003) * 0.04


func watch_relics(delta: float) -> void:
	for relic: Relic in get_tree().get_nodes_in_group("relics"):
		if not player.seeing or not sees(relic):
			var before := relic.era
			relic.lose_sight(delta)
			if relic.held and relic.era != before:
				refresh_panel()
		elif relic.era == prepared:
			relic.unseen = 0.0
			relic.forget()
		elif relic.stare(delta / stare_time):
			transform_relic(relic)


func sees(relic: Relic) -> bool:
	if relic.held:
		return true
	var away := relic.global_position - player.global_position
	var flat := Vector3(away.x, 0, away.z)
	if absf(away.y) > 2.0 or flat.length() > current_reach:
		return false
	if flat.length() > 0.3 and flat.angle_to(aim) > deg_to_rad(sight_half_angle):
		return false
	var from := player.global_position + Vector3(0, 1.0, 0)
	var query := PhysicsRayQueryParameters3D.create(from, relic.global_position + Vector3(0, 0.25, 0), 1)
	query.exclude = [player.get_rid()]
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func transform_relic(relic: Relic) -> void:
	relic.travel(prepared)
	Sfx.at("time_shift", relic.global_position)
	burst.material_override.albedo_color = Color(Relic.ERAS[prepared].color * 1.4, 1.0)
	burst.global_position = relic.global_position + Vector3(0, 0.35, 0.1)
	burst.restart()
	timeline.announce(relic)
	refresh_panel()


func nearest_relic() -> Relic:
	var best: Relic = null
	var best_distance := reach
	for relic: Relic in get_tree().get_nodes_in_group("relics"):
		if relic.held:
			continue
		var distance := relic.global_position.distance_to(player.global_position)
		if distance < best_distance:
			best_distance = distance
			best = relic
	return best


func take(relic: Relic) -> void:
	var spot := relic.global_position
	var previous := shield if relic.kind == "board" else held
	if previous:
		place(previous, spot)
	if relic.kind == "board":
		shield = relic
	else:
		held = relic
	relic.reparent(self)
	relic.grab()
	Sfx.at("pickup", player.global_position)
	settle(relic, 0.2)
	gliding[relic].hop = 0.25
	refresh_panel()


func release() -> void:
	drop_relic(held if held else shield)


func drop_relic(relic: Relic) -> void:
	place(relic, landing())
	Sfx.at("drop", player.global_position)
	refresh_panel()


func break_held() -> void:
	var relic := held
	held = null
	gliding.erase(relic)
	relic.reparent(Levels.room())
	relic.shatter()
	refresh_panel()


func place(relic: Relic, spot: Vector3) -> void:
	if relic == held:
		held = null
	else:
		shield = null
	gliding.erase(relic)
	relic.reparent(Levels.room(), false)
	relic.transform = Transform3D.IDENTITY
	relic.global_position = spot
	relic.rest()


func refresh_panel() -> void:
	timeline.show_state(prepared, held, shield, player.seeing, equipped)


func landing() -> Vector3:
	var from := player.global_position + player.look_direction() * 0.7 + Vector3.UP * 0.6
	var query := PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * 1.2, 1)
	query.exclude = [player.get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty() or hit.collider.has_meta("slippery") or hit.normal.y < 0.95 or absf(hit.position.y - player.global_position.y) > 0.3:
		return player.last_safe
	return hit.position


func carry(delta: float) -> void:
	var side := player.facing == "side"
	var flip := -1.0 if side and player.sprite.flip_h else 1.0
	var outward := -1.0 if player.facing == "up" else flip
	var column := player.sprite.frame % Player.COLUMNS
	var stride := sin((column - Player.IDLE_FRAMES) * TAU / Player.WALK_FRAMES) if is_walking(column) else run_swing(column)
	follow_weight(delta)
	if was_swinging and not player.swinging and held:
		settle(held, 0.14)
	was_swinging = player.swinging
	var turned := player.facing + str(flip)
	var fist := weapon_hand(column)
	arm.visible = held != null and not player.swinging and player.facing != "up"
	if held == null and side and Player.is_running(column):
		arm.visible = true
		pose_arm(fist, column, side)
	if held and not player.swinging:
		var style: Dictionary = CARRY[held.kind][held.era]
		var lean: float = -outward * (style.lean + stride * 5.0 * style.slack) + clampf(sway * style.slack, -SWAY_LIMIT, SWAY_LIMIT)
		var lift: float = sin(Time.get_ticks_msec() * 0.004) * style.get("hover", 0.0)
		var depth := 0.06 if player.facing == "down" else -0.06
		hold(held, to_body(fist) + Vector3(0, lift, depth), lean, Vector3(outward, 1, 1), flip, delta)
		var arm_drawn := column == Player.SWING_COLUMN or column == Player.SWING_COLUMN + 1
		arm.visible = arm.visible and not (side and arm_drawn)
		pose_arm(fist, column, side)
	if shield and not player.riding:
		var goal := to_body(shield_hand(column)) + Vector3(0, 0, -0.06 if player.facing == "up" else 0.08)
		var size: Vector3 = SHIELD_SIZE[player.facing]
		if player.guarding:
			goal = RAISED[player.facing].at + Vector3(0, bob_of(column), 0)
			size = RAISED[player.facing].size
		# Raising the guard takes a moment; turning around does not.
		var ease_in := 1.0 if turned != shield_side or shield_size == Vector3.ZERO else 1.0 - exp(-24.0 * delta)
		shield_lift = lerpf(0.0 if shield_side != turned and not player.guarding else shield_lift, 1.0 if player.guarding else 0.0, ease_in)
		shield_size = shield_size.lerp(size, ease_in)
		shield_at = shield_at.lerp(goal, ease_in if shield_lift > 0.02 else 1.0)
		hold(shield, shield_at, (stride * 7.0 * flip + sway * 0.4) * (1.0 - shield_lift), shield_size, flip, delta)
	shield_side = turned


func pose_arm(fist: Vector2, column: int, side: bool) -> void:
	arm.position.z = 0.075 if player.facing == "down" else -0.03
	arm.flip_h = player.sprite.flip_h
	arm.lit = false
	arm.reach(fist, Vector2(18.0 if Player.is_running(column) else 16.0, 20.0 - bob_of(column)), side, skin())


## From -1 (arm behind) to 1 (arm in front) for the hand that carries the weapon.
func run_swing(column: int) -> float:
	return cos((column - Player.RUN_COLUMN) * TAU / Player.RUN_FRAMES) if Player.is_running(column) else 0.0


func is_walking(column: int) -> bool:
	return column >= Player.IDLE_FRAMES and column < Player.IDLE_FRAMES + Player.WALK_FRAMES


func bob_of(column: int) -> float:
	return Player.bob(column)


## Centre of the hand in the 32x40 frame. These follow the arms drawn by tools/make_player.lua.
func weapon_hand(column: int) -> Vector2:
	var top := 16.0 - bob_of(column)
	var phase := (column - Player.IDLE_FRAMES) * TAU / Player.WALK_FRAMES
	var walking := is_walking(column)
	if column == Player.SWING_COLUMN or column == Player.SWING_COLUMN + 1:
		var wind := column == Player.SWING_COLUMN
		match player.facing:
			"down":
				return Vector2(26.5, top - 3.0) if wind else Vector2(15.5, top + 10.0)
			"up":
				return Vector2(4.5, top - 3.0) if wind else Vector2(6.5, top - 5.0)
		return Vector2(25.5, top - 1.0) if wind else Vector2(24.5, top + 7.0)
	if Player.is_running(column):
		var ahead := (1.0 + run_swing(column)) * 0.5
		match player.facing:
			"down":
				return Vector2(22.5 - roundf(ahead * 2.0), top + 10.0 - roundf(ahead * 4.0))
			"up":
				return Vector2(8.5 - roundf(ahead), top + 10.0 - roundf((1.0 - ahead) * 4.0))
		return Vector2(roundf(20.0 + run_swing(column) * 4.0) + 0.5, roundf(top + 7.0 - run_swing(column) * 2.0))
	var swing := roundf(sin(phase) * 2.0) if walking else 0.0
	match player.facing:
		"down":
			return Vector2(22.5, top + 10.0 - swing)
		"up":
			return Vector2(8.5, top + 10.0 + swing)
	return Vector2(22.5 + (roundf(cos(phase) * 2.0) if walking else 0.0), top + 8.0)


func shield_hand(column: int) -> Vector2:
	var top := 16.0 - bob_of(column)
	var phase := (column - Player.IDLE_FRAMES) * TAU / Player.WALK_FRAMES
	var walking := is_walking(column)
	if Player.is_running(column):
		var ahead := (1.0 - run_swing(column)) * 0.5
		match player.facing:
			"down":
				return Vector2(9.5 + roundf(ahead * 2.0), top + 9.0 - roundf(ahead * 3.0))
			"up":
				return Vector2(22.5, top + 9.0 - roundf((1.0 - ahead) * 4.0))
		return Vector2(roundf(17.5 - run_swing(column) * 6.0), roundf(top + 8.5 + run_swing(column) * 2.5))
	var swing := roundf(sin(phase) * 2.0) if walking else 0.0
	match player.facing:
		"down":
			return Vector2(8.5, top + 9.0 + swing)
		"up":
			return Vector2(23.5, top + 9.0 - swing)
	var along := -cos(phase) * 4.5 if walking else 0.5
	return Vector2(roundf(13.5 + along * 0.8) + 1.5, top + 9.0 - roundf(absf(along) / 3.0))


func to_body(pixel: Vector2) -> Vector3:
	return Vector3(pixel.x - 16.0, SOLE - pixel.y, 0)


func skin() -> String:
	var path := player.sprite.texture.resource_path
	return "_north" if path.contains("_north") else "_south" if path.contains("_south") else ""


## A damped spring: starting, stopping and turning make the weapon lag behind the hand.
func follow_weight(delta: float) -> void:
	var speed := player.velocity.x
	sway_speed += (speed - last_speed) * 55.0
	last_speed = speed
	sway_speed += (-170.0 * sway - 13.0 * sway_speed) * delta
	sway = clampf(sway + sway_speed * delta, -SWAY_LIMIT, SWAY_LIMIT)


## Glide from wherever the relic is now to its place in the hand.
func settle(relic: Relic, time: float) -> void:
	gliding[relic] = {"from": relic.transform, "clock": 0.0, "time": time}


func hold(relic: Relic, at: Vector3, lean: float, size: Vector3, flip: float, delta: float) -> void:
	var tilt := Basis(Vector3.BACK, deg_to_rad(lean))
	var pose := Transform3D(tilt.scaled_local(size), Vector3(at.x * flip * PIXEL, at.y * PIXEL, at.z))
	if gliding.has(relic):
		var glide: Dictionary = gliding[relic]
		glide.clock += delta
		var amount := smoothstep(0.0, 1.0, glide.clock / glide.time)
		if amount >= 1.0:
			gliding.erase(relic)
		pose.origin = glide.from.origin.lerp(pose.origin, amount) + Vector3.UP * sin(amount * PI) * glide.get("hop", 0.0)
		var from: Basis = glide.from.basis
		if from.determinant() < 0.0:
			from = from.scaled_local(Vector3(-1, 1, 1))
		var turn := from.get_rotation_quaternion().slerp(tilt.get_rotation_quaternion(), amount)
		pose.basis = Basis(turn).scaled_local(size)
	relic.transform = pose


func open_eye(on: bool) -> void:
	if eye_motion:
		eye_motion.kill()
	eye_motion = create_tween()
	if on:
		eye.visible = true
		eye.scale = Vector3.ONE
		eye_motion.tween_property(eye, "frame", 3, 0.35).from(0)
	else:
		eye_motion.tween_property(eye, "frame", 0, 0.2)
		eye_motion.tween_callback(eye.hide)
