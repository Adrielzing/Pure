class_name Childhood
extends StoryScene
## First scene of the story: a yard, two brothers and a ball. They throw it to each other while they wonder
## whether a thing needs a purpose to exist. Every part starts when the ball changes hands.

const HIS_PLACE := Vector3(-3.0, 0, 1.4)
const YOUR_PLACE := Vector3(2.4, 0.05, 1.4)
const YARD := Rect2(-7.2, -1.4, 14.4, 5.6)
const ZOOM := 0.72
## Seconds before the ball arrives in which it can already be caught, how near, and the wait after a wrong try.
const EARLY := 0.34
const REACH := 1.2
const CLUMSY := 0.3
const PERFECT := 0.1
## Throwing: how long the force takes to go up, how far it goes and how much the aim can turn.
const CHARGE := 1.1
const FORCE := Vector2(2.0, 9.5)
const TURN := 0.65
const DOTS := 9
## He is slower while it flies, so that a wild throw gets past him.
const CHASE := 2.2

var ball := Ball.new()
var dots: Array[Sprite3D] = []
var misses := 0
var holder: Node3D
var ending := false


static func furnish(level: Level, town: String) -> void:
	if town == "patio":
		level.add_child(Childhood.new())


func _ready() -> void:
	begin(ChildhoodLines.PARTS.size())
	add_child(ball)
	ball.yard = YARD
	for i in DOTS:
		var dot := Ball.flat(preload("res://art/story/dot.png"), 0.0)
		dot.axis = Vector3.AXIS_Z
		dot.visible = false
		dot.modulate = UiKit.GOLD
		dots.append(dot)
		add_child(dot)
	become_small(YOUR_PLACE)
	player.turn(Vector2.LEFT)
	brother.global_position = HIS_PLACE
	brother.look_at_point(YOUR_PLACE)
	holder = brother if part % 2 == 0 else player
	follow_ball()
	camera.target = middle
	camera.zoom = ZOOM
	frame_both(1.0)
	camera.focus = camera.wanted_focus()
	camera.place()
	play.call_deferred()


func _physics_process(delta: float) -> void:
	if not ending:
		frame_both(1.0 - exp(-4.0 * delta))
	follow_ball()
	tick.emit()


func frame_both(amount: float) -> void:
	var spot := (player.global_position + brother.global_position) * 0.5
	middle.global_position = middle.global_position.lerp(Vector3(spot.x, 0, spot.z + 0.5), amount)


## While someone has the ball it goes in their hands.
func follow_ball() -> void:
	if holder == brother:
		ball.hold(brother.hands() + (Vector3(0.0, 0.62, 0) if brother.pose == Player.SWING_COLUMN else Vector3.ZERO))
	elif holder == player:
		ball.hold(your_hands())


func your_hands() -> Vector3:
	if player.winding:
		return player.global_position + Vector3(-0.42 if player.sprite.flip_h else 0.42, 1.12, 0.08)
	var way := player.look_direction()
	return player.global_position + Vector3(way.x * 0.42, 0.55, 0.12 if way.z >= 0.0 else -0.12)


func play() -> void:
	await pause_for(0.8)
	while part < ChildhoodLines.PARTS.size():
		var now: Dictionary = ChildhoodLines.PARTS[part]
		keep()
		await say(now.say)
		if now.has("ask"):
			await ask(now.ask)
		hush()
		if part == ChildhoodLines.PARTS.size() - 1:
			await farewell()
			return
		if part % 2 == 0:
			await his_throw()
		else:
			await your_throw()
		part += 1


# His throw


func his_throw() -> void:
	brother.look_at_point(player.global_position)
	brother.pose = Player.SWING_COLUMN
	await pause_for(0.45)
	brother.pose = Player.SWING_COLUMN + 1
	var wander := Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU) * randf_range(0.5, minf(0.9 + part * 0.14, 2.0))
	holder = null
	ball.throw_to(inside(player.global_position + wander) + Vector3.UP * Ball.HANDS, 1.45)
	await your_catch()
	brother.pose = -1


func inside(spot: Vector3) -> Vector3:
	return Vector3(clampf(spot.x, YARD.position.x, YARD.end.x), 0, clampf(spot.z, YARD.position.y, YARD.end.y))


func your_catch() -> void:
	show_keys([[Controls.key("touch"), "Atrapar"]])
	var wait := 0.0
	while ball.state == Ball.State.FLYING:
		ball.show_ring()
		await tick
		wait -= get_physics_process_delta_time()
		if ball.time > 0.4:
			brother.pose = -1
		if wait <= 0.0 and Input.is_action_just_pressed("touch"):
			if ball.time > ball.flight - EARLY and away() < REACH:
				show_keys([])
				caught(absf(ball.time - ball.flight) < PERFECT)
				return
			wait = CLUMSY
	show_keys([])
	await fetch()


func away() -> float:
	return Vector2(ball.global_position.x - player.global_position.x, ball.global_position.z - player.global_position.z).length()


func caught(perfect: bool) -> void:
	Sfx.at("catch" if perfect else "pickup", ball.global_position)
	Controls.rumble(0.4, 0.2, 0.12)
	if perfect:
		Effects.burst(get_parent(), ball.global_position, UiKit.GOLD, 16, 2.4, -2.0)
	grab()


func grab() -> void:
	player.start_touch(ball.global_position - player.global_position)
	holder = player
	await pause_for(0.22)
	player.stop_touch()


## It got away: it waits on the grass until it is picked up.
func fetch() -> void:
	remark(ChildhoodLines.MISSED)
	var prompt: Control = get_tree().get_first_node_in_group("abstraction_panel")
	while true:
		await tick
		var near := away() < REACH
		prompt.show_prompt(Controls.key("touch") + "   Recoger: Pelota" if near else "")
		if near and Input.is_action_just_pressed("touch"):
			break
	prompt.show_prompt("")
	Sfx.at("pickup", ball.global_position)
	hush()
	grab()


## Something said in passing, without waiting for anyone.
func remark(lines: Array) -> void:
	box().show_name(ChildhoodLines.HIM)
	box().write(lines[misses % lines.size()])
	box().reveal(-1)
	misses += 1


# Your throw


func your_throw() -> void:
	show_keys([[Controls.key("touch"), "Mantén y suelta para lanzar"], ["^ v", "Apuntar"]])
	while Input.is_action_pressed("touch"):
		await tick
	while not Input.is_action_just_pressed("touch"):
		await tick
	player.still = true
	player.fishing = true
	player.winding = true
	var clock := 0.0
	var turn := 0.0
	# A quick tap is a weak throw.
	var spot := aimed(0.0, 0.0)
	while Input.is_action_pressed("touch"):
		player.turn(Vector2(signf(brother.global_position.x - player.global_position.x + 0.001), 0))
		clock += get_physics_process_delta_time()
		turn = clampf(turn + Input.get_axis("move_up", "move_down") * 1.1 * get_physics_process_delta_time(), -TURN, TURN)
		spot = aimed(pingpong(clock / CHARGE, 1.0), turn)
		draw_dots(spot)
		await tick
	hide_dots()
	show_keys([])
	player.winding = false
	var distance := (spot - player.global_position).length()
	holder = null
	ball.throw_to(spot + Vector3.UP * Brother.HANDS, throw_time(distance))
	release_arm()
	await his_catch(spot)


func release_arm() -> void:
	await pause_for(0.25)
	player.fishing = false
	player.still = false


func throw_time(distance: float) -> float:
	return 0.75 + distance * 0.075


func aimed(force: float, turn: float) -> Vector3:
	var way := brother.global_position - player.global_position
	way.y = 0.0
	way = way.normalized() if way.length() > 0.1 else Vector3.LEFT
	return inside(player.global_position + way.rotated(Vector3.UP, turn * signf(way.x + 0.001) * -1.0) * lerpf(FORCE.x, FORCE.y, force))


func draw_dots(spot: Vector3) -> void:
	var from := ball.global_position
	var to := spot + Vector3.UP * Brother.HANDS
	var seconds := throw_time((spot - player.global_position).length())
	var speed := Ball.speed_for(from, to, seconds)
	for i in dots.size():
		dots[i].visible = true
		dots[i].global_position = Ball.point(from, speed, seconds * float(i + 1) / dots.size())


func hide_dots() -> void:
	for dot in dots:
		dot.visible = false


func his_catch(spot: Vector3) -> void:
	await pause_for(0.18)
	brother.pace = CHASE
	brother.go(spot)
	while ball.state == Ball.State.FLYING:
		await tick
		if ball.time >= ball.flight and brother.is_near(ball.global_position, 0.8):
			await he_grabs("catch")
			return
	brother.pace = Brother.RUN
	remark(ChildhoodLines.FAR)
	while not brother.is_near(ball.global_position, 0.6) or ball.global_position.y > 1.0:
		brother.go(ball.global_position)
		await tick
	await he_grabs("pickup")
	await pause_for(0.6)
	hush()


func he_grabs(sound: String) -> void:
	brother.pace = Brother.RUN
	brother.going = false
	holder = brother
	Sfx.at(sound, ball.global_position)
	brother.look_at_point(player.global_position)
	brother.pose = Player.TOUCH_COLUMN
	await pause_for(0.25)
	brother.pose = -1
	if not brother.is_near(HIS_PLACE, 1.5):
		brother.go(HIS_PLACE)
		while brother.going:
			await tick
	brother.look_at_point(player.global_position)


# The end


## The last ball goes up and is never seen coming down.
func farewell() -> void:
	ending = true
	brother.pose = Player.SWING_COLUMN
	await pause_for(0.6)
	brother.pose = Player.SWING_COLUMN + 1
	holder = null
	ball.throw_to(inside(player.global_position) + Vector3.UP * Ball.HANDS, 3.4)
	var rise := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	rise.tween_property(camera, "shift", Vector3.UP * 9.0, 2.2)
	await pause_for(1.5)
	player.still = true
	Levels.main.travelling = true
	await fade_slowly()
	go_on("orilla")
