extends Node3D

@export var reach := 1.0
@export var sight_reach := 5.2
@export var sight_half_angle := 32.0
@export var stare_time := 0.4

const HELD := {
	"down": {"at": Vector3(7.5, 9.5, 0.06), "lean": -16.0},
	"up": {"at": Vector3(-7.5, 9.5, -0.06), "lean": 16.0},
	"side": {"at": Vector3(6.0, 9.5, -0.06), "lean": -24.0},
}
const LOWERED := {
	"down": {"at": Vector3(-7.5, 8.0, 0.08), "size": Vector3(0.62, 0.62, 1)},
	"up": {"at": Vector3(8.0, 8.5, -0.06), "size": Vector3(0.62, 0.62, 1)},
	"side": {"at": Vector3(0.0, 8.5, 0.08), "size": Vector3(0.4, 0.66, 1)},
}
const RAISED := {
	"down": {"at": Vector3(-1.0, 10.0, 0.16), "size": Vector3(0.84, 0.84, 1)},
	"up": {"at": Vector3(0.0, 15.0, -0.14), "size": Vector3(0.9, 0.9, 1)},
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
	carry()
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
			relic.lose_sight(delta)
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
	relic.reparent(self, false)
	relic.grab()
	refresh_panel()


func release() -> void:
	drop_relic(held if held else shield)


func drop_relic(relic: Relic) -> void:
	place(relic, landing())
	refresh_panel()


func break_held() -> void:
	var relic := held
	held = null
	relic.reparent(Levels.room())
	relic.shatter()
	refresh_panel()


func place(relic: Relic, spot: Vector3) -> void:
	if relic == held:
		held = null
	else:
		shield = null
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


func carry() -> void:
	var flip := -1.0 if player.facing == "side" and player.sprite.flip_h else 1.0
	var column := player.sprite.frame % Player.COLUMNS
	var bob := 1.0 if column == 3 or column == 6 else 0.0
	if held and not player.swinging:
		var pose: Dictionary = HELD[player.facing]
		hold(held, pose.at + Vector3(0, bob, 0), pose.lean, Vector3.ONE, flip)
	if shield and not player.riding:
		var pose: Dictionary = (RAISED if player.guarding else LOWERED)[player.facing]
		hold(shield, pose.at + Vector3(0, bob, 0), 0.0, pose.size, flip)


func hold(relic: Relic, at: Vector3, lean: float, size: Vector3, flip: float) -> void:
	var tilt := Basis(Vector3.BACK, deg_to_rad(lean * flip))
	relic.transform = Transform3D(tilt.scaled_local(size), Vector3(at.x * flip * PIXEL, at.y * PIXEL, at.z))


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
