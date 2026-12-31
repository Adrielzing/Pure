extends Node3D

@export var reach := 1.15

var target: Abstractable
var selected := 0
var equipped := true
var editing := false
var ready_to_edit := false
var focus: Tween

@onready var player: Player = get_parent()
@onready var light: OmniLight3D = $Light
@onready var time_eye: Node3D = $"../TimeEye"
@onready var burst: GPUParticles3D = $Burst
@onready var panel: Control = get_tree().get_first_node_in_group("abstraction_panel")
@onready var camera: Camera3D = get_tree().get_first_node_in_group("game_camera")
@onready var environment: Environment = get_tree().get_first_node_in_group("world_environment").environment


func _physics_process(_delta: float) -> void:
	place_light()
	if editing:
		if ready_to_edit:
			edit()
		return
	if player.seeing:
		return
	if player.fishing or player.reading:
		panel.show_prompt("")
		return
	target = null if not equipped or time_eye.nearest_relic() or CloseUp.at_hand(get_tree()) else find_target()
	panel.show_prompt(Controls.key("touch") + "   Tocar: " + target.title if target else "")
	if target and Input.is_action_just_pressed("touch"):
		begin()


func equip(on: bool) -> void:
	equipped = on
	light.visible = on


func place_light() -> void:
	var side := player.look_direction()
	var raised := 0.85 if editing else 0.6
	light.position = Vector3(side.x * 0.45, raised, 0.35 + side.z * 0.2)


func find_target() -> Abstractable:
	if not player.is_on_floor():
		return null
	var best: Abstractable = null
	var best_score := INF
	var origin := player.global_position + Vector3(0, 0.5, 0)
	for candidate: Abstractable in get_tree().get_nodes_in_group("abstractable"):
		var away := candidate.closest_point(origin) - origin
		var flat := Vector3(away.x, 0, away.z)
		if flat.length() > reach or absf(away.y) > 1.2:
			continue
		var score := flat.length() - 0.7 * flat.normalized().dot(player.look_direction()) - candidate.appeal
		if score < best_score:
			best_score = score
			best = candidate
	return best


func contact() -> Vector3:
	var hand := player.global_position + Vector3(0, 0.6, 0) + player.look_direction() * 0.6
	return target.closest_point(hand)


func begin() -> void:
	editing = true
	ready_to_edit = false
	selected = 0
	var middle := target.closest_point(player.global_position + Vector3(0, 0.5, 0))
	player.start_touch(middle - player.global_position)
	panel.show_prompt("")
	concentrate(true)
	await get_tree().create_timer(0.22, false).timeout
	Sfx.at("touch", contact())
	flash()
	panel.open(target, selected)
	ready_to_edit = true


func finish() -> void:
	Sfx.at("touch_end", player.global_position)
	editing = false
	ready_to_edit = false
	panel.close()
	concentrate(false)
	player.stop_touch()


func edit() -> void:
	var list := target.active_properties()
	selected = clampi(selected, 0, list.size() - 1)
	if Input.is_action_just_pressed("touch") or Input.is_action_just_pressed("cancel"):
		finish()
		return
	if Input.is_action_just_pressed("move_up"):
		selected = wrapi(selected - 1, 0, list.size())
		Sfx.ui("ui_move")
		panel.refresh(target, selected)
	elif Input.is_action_just_pressed("move_down"):
		selected = wrapi(selected + 1, 0, list.size())
		Sfx.ui("ui_move")
		panel.refresh(target, selected)
	elif Input.is_action_just_pressed("move_left") or Input.is_action_just_pressed("move_right"):
		target.change(list[selected], 1 if Input.is_action_just_pressed("move_right") else -1, contact())
		Sfx.at(target.sound(list[selected].id), contact())
		flash()
		panel.refresh(target, selected)
	elif Input.is_action_just_pressed("restore"):
		target.restore(contact())
		flash()
		panel.refresh(target, selected)


func flash() -> void:
	burst.global_position = contact()
	burst.restart()
	light.light_energy = 3.0
	create_tween().tween_property(light, "light_energy", 0.7 if editing else 0.35, 0.5)


func concentrate(on: bool) -> void:
	if focus:
		focus.kill()
	focus = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	focus.tween_property(environment, "adjustment_saturation", 0.86 if on else 1.08, 0.4)
	focus.tween_property(environment, "adjustment_brightness", 0.88 if on else 1.0, 0.4)
	focus.tween_property(camera, "shift", Vector3(1.7, 0, 0) if on else Vector3.ZERO, 0.6)
	focus.tween_property(camera, "zoom", 0.9 if on else 1.0, 0.6)
	focus.tween_method(target.set_highlight, 0.0 if on else 0.35, 0.35 if on else 0.0, 0.4)
	focus.tween_property(light, "light_energy", 0.7 if on else 0.35, 0.4)
