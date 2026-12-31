class_name Player
extends CharacterBody3D

@export var walk_speed := 3.4
@export var run_speed := 5.8
@export var acceleration := 26.0
@export var guard_speed := 1.9
@export var ice_acceleration := 5.0

const COLUMNS := 21
const IDLE_FRAMES := 2
const WALK_FRAMES := 6
const TOUCH_COLUMN := 8
const SWING_COLUMN := 10
const GUARD_COLUMN := 12
const RUN_COLUMN := 13
const RUN_FRAMES := 8
const RUN_RATE := 16.0
const RUN_BOB: Array[float] = [0.0, -1.0, 1.0, 2.0]
const STREAM_HALF := Vector2(1.5, 20.0)
const STREAM_EDGE := 0.25
const ROWS := {"down": 0, "up": 1, "side": 2}

var facing := "down"
var clock := 0.0
var was_moving := false
var was_running := false
var step_column := 0
var floor_body: Node
var touching := false
var fishing := false
var reading := false
## As a child, in the first scene: shorter, without the cape and without any ability.
var small := false
## The glove of the brother, lent for a while.
var lent := false
## On a stool or a bench, and in bed.
var seated := false
var asleep := false
## Kept from walking by the story.
var still := false
## Rod held back, before the cast, or a catch held up.
var winding := false
var seeing := false
var swinging := false
## Stance of the legs during a blow struck on the spot, chosen by SwingPose.
var strike_column := 0
var guarding := false
var magnetic := false
var charging := false
var riding := false
var floating_ride := false
var pull := Vector3.ZERO
var knocked := 0.0
var on_ice := false
var grounded := true
var last_safe := Vector3.ZERO
var travelling := false

@onready var sprite: Sprite3D = $Sprite


func _ready() -> void:
	add_to_group("player")
	last_safe = global_position
	sprite.add_child(PlayerCloth.new())


func _physics_process(delta: float) -> void:
	if travelling:
		return
	var input := Vector2.ZERO
	knocked = maxf(knocked - delta, 0.0)
	# With the eye open the player keeps moving while a blow is being struck.
	if not touching and not still and (seeing or not swinging) and knocked <= 0.0:
		input = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	check_ground()
	var hovering := (riding and floating_ride) or pull != Vector3.ZERO
	collision_mask = 1 if hovering or over_water() else 5
	var speed := run_speed if Input.is_action_pressed("run") else walk_speed
	if guarding:
		speed = guard_speed
	var target := Vector3(input.x, 0.0, input.y) * speed
	var grip := ice_acceleration if on_ice else acceleration
	if riding:
		target = Vector3(input.x, 0.0, input.y) * (8.5 if floating_ride else 5.0)
		grip = 13.0 if floating_ride else 30.0
	if pull != Vector3.ZERO:
		target = pull
		grip = 60.0
	velocity.x = move_toward(velocity.x, target.x, grip * delta)
	velocity.z = move_toward(velocity.z, target.z, grip * delta)
	if over_water():
		if not hovering:
			fall_in_water()
			return
		velocity.y = -global_position.y * 12.0
	elif not is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()
	animate(input, delta)


func check_ground() -> void:
	var from := global_position + Vector3(0, 0.4, 0)
	var query := PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * 0.9, 1)
	query.exclude = [get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	grounded = not hit.is_empty()
	floor_body = hit.get("collider")
	on_ice = not hit.is_empty() and hit.collider.has_meta("slippery")
	if is_on_floor() and not hit.is_empty() and not on_ice:
		last_safe = global_position


func over_water() -> bool:
	return not grounded and absf(global_position.y) < 1.0 and stream_here() != null


func stream_here() -> Node3D:
	for stream: Node3D in get_tree().get_nodes_in_group("streams"):
		var half: Vector2 = stream.half if "half" in stream else STREAM_HALF
		var away := (global_position - stream.global_position).abs()
		if away.x < half.x + STREAM_EDGE and away.z < half.y + STREAM_EDGE:
			return stream
	return null


func fall_in_water() -> void:
	var stream := stream_here()
	Sfx.at("sizzle" if "splash" in stream else "splash", global_position)
	Effects.burst(get_parent(), global_position, stream.splash if "splash" in stream and stream.splash is Color else Color("8fdcf0"), 26, 3.6)
	leave_area(AABB(global_position - Vector3.ONE, Vector3.ONE * 2.0))


func push(force: Vector3) -> void:
	if force.length() < 0.1:
		return
	knocked = 0.16
	velocity.x = force.x
	velocity.z = force.z


func leave_area(area: AABB) -> void:
	if not area.has_point(global_position):
		return
	travelling = true
	velocity = Vector3.ZERO
	var start := global_position
	var jump := create_tween()
	jump.tween_method(func(t: float) -> void: global_position = start.lerp(last_safe, t) + Vector3.UP * sin(t * PI) * 1.4, 0.0, 1.0, 0.55)
	jump.tween_callback(func() -> void: travelling = false)


func look_direction() -> Vector3:
	match facing:
		"up":
			return Vector3.FORWARD
		"down":
			return Vector3.BACK
	return Vector3.LEFT if sprite.flip_h else Vector3.RIGHT


func turn(direction: Vector2) -> void:
	if absf(direction.x) >= absf(direction.y) * 0.9:
		facing = "side"
		sprite.flip_h = direction.x < 0.0
	else:
		facing = "up" if direction.y < 0.0 else "down"
		sprite.flip_h = false


func start_touch(direction: Vector3) -> void:
	touching = true
	clock = 0.0
	var flat := Vector2(direction.x, direction.z)
	if flat.length() > 0.05:
		turn(flat)


func stop_touch() -> void:
	touching = false
	clock = 0.0


static func is_running(column: int) -> bool:
	return column >= RUN_COLUMN


## How many pixels the body rises in each frame, as drawn by tools/make_player.lua.
static func bob(column: int) -> float:
	if is_running(column):
		return RUN_BOB[(column - RUN_COLUMN) % 4]
	return 1.0 if column == 3 or column == 6 else 0.0


func animate(input: Vector2, delta: float) -> void:
	var moving := input.length() > 0.1
	if moving and not magnetic and not swinging:
		turn(input)
	var running := moving and not guarding and Input.is_action_pressed("run")
	if moving != was_moving or running != was_running:
		clock = 0.0
		was_moving = moving
		was_running = running
	clock += delta
	var column := 0
	if fishing:
		column = SWING_COLUMN + (0 if winding else 1)
	elif touching:
		column = TOUCH_COLUMN + int(clock * 4.0) % 2
	elif charging and not moving:
		column = TOUCH_COLUMN + int(clock * 4.0) % 2
	elif magnetic and not moving and not swinging:
		column = SWING_COLUMN + 1
	elif riding:
		column = 0
	elif swinging and not moving:
		column = strike_column
	elif guarding and not moving:
		column = GUARD_COLUMN
	elif running:
		column = RUN_COLUMN + int(clock * RUN_RATE) % RUN_FRAMES
	elif moving:
		column = IDLE_FRAMES + int(clock * 9.0) % WALK_FRAMES
	else:
		column = int(clock * 1.8) % IDLE_FRAMES
	if column != step_column:
		step_column = column
		if column in [IDLE_FRAMES, IDLE_FRAMES + WALK_FRAMES / 2, RUN_COLUMN, RUN_COLUMN + RUN_FRAMES / 2] and is_on_floor():
			Sfx.step(Ground.step(floor_body, global_position), global_position, Input.is_action_pressed("run"))
	sprite.frame = ROWS[facing] * COLUMNS + column
