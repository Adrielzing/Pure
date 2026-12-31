class_name Ball
extends Node3D
## The ball of the yard. It flies in an arc that is known beforehand, and if nobody stops it, it bounces and rolls.

signal landed

enum State { HELD, FLYING, LOOSE }

const SHEET := preload("res://art/story/ball.png")
const RING := preload("res://art/story/ring.png")
const SHADE := preload("res://art/story/shade.png")
const PIXEL := 1.0 / 24.0
const GRAVITY := 13.0
const RADIUS := 0.2
const BOUNCE := 0.56
const FRICTION := 1.7
## Height at which hands wait for it, and how wide the ring starts.
const HANDS := 0.7
const WIDE := 3.2

var yard := Rect2(-7, -1.5, 14, 6)
var state := State.HELD
var velocity := Vector3.ZERO
var origin := Vector3.ZERO
var goal := Vector3.ZERO
var flight := 1.0
var time := 0.0
var spin := 0.0
var sprite := Sprite3D.new()
var shade := flat(SHADE, 0.012)
var ring := flat(RING, 0.02)


func _ready() -> void:
	sprite.texture = SHEET
	sprite.hframes = 4
	sprite.pixel_size = PIXEL
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sprite.shaded = true
	add_child(sprite)
	add_child(shade)
	add_child(ring)
	ring.visible = false


static func flat(texture: Texture2D, height: float) -> Sprite3D:
	var mark := Sprite3D.new()
	mark.texture = texture
	mark.axis = Vector3.AXIS_Y
	mark.pixel_size = PIXEL
	mark.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mark.top_level = true
	mark.position.y = height
	mark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mark


## The speed that takes it from one point to another in that time.
static func speed_for(from: Vector3, to: Vector3, seconds: float) -> Vector3:
	return (to - from) / seconds + Vector3.UP * GRAVITY * seconds * 0.5


static func point(from: Vector3, start_speed: Vector3, at: float) -> Vector3:
	return from + start_speed * at + Vector3.DOWN * GRAVITY * at * at * 0.5


func throw_to(spot: Vector3, seconds: float) -> void:
	origin = global_position
	goal = spot
	flight = seconds
	time = 0.0
	velocity = speed_for(origin, spot, seconds)
	state = State.FLYING
	Sfx.at("cast", origin, -4.0)


func hold(at: Vector3) -> void:
	state = State.HELD
	velocity = Vector3.ZERO
	global_position = at


func _physics_process(delta: float) -> void:
	match state:
		State.FLYING:
			time += delta
			global_position = point(origin, velocity, time)
			if global_position.y <= RADIUS:
				velocity += Vector3.DOWN * GRAVITY * time
				state = State.LOOSE
				hop()
				landed.emit()
		State.LOOSE:
			roll(delta)
	spin += Vector2(velocity.x, velocity.z).length() * delta * (2.4 if state != State.HELD else 0.0) * signf(velocity.x + 0.001)
	sprite.frame = posmod(int(spin), 4)
	shade.global_position = Vector3(global_position.x, 0.06, global_position.z)
	shade.scale = Vector3.ONE * clampf(1.15 - global_position.y * 0.14, 0.45, 1.0)
	ring.visible = state == State.FLYING and ring.visible


func roll(delta: float) -> void:
	velocity.y -= GRAVITY * delta
	velocity.x = move_toward(velocity.x, 0.0, FRICTION * delta)
	velocity.z = move_toward(velocity.z, 0.0, FRICTION * delta)
	global_position += velocity * delta
	if global_position.y < RADIUS:
		hop()
	for axis: Array in [["x", yard.position.x, yard.end.x], ["z", yard.position.y, yard.end.y]]:
		var side: String = axis[0]
		if global_position[side] < axis[1] or global_position[side] > axis[2]:
			global_position[side] = clampf(global_position[side], axis[1], axis[2])
			velocity[side] *= -0.5


func hop() -> void:
	global_position.y = RADIUS
	if velocity.y < -1.0:
		Sfx.at("plop", global_position, -8.0)
		velocity *= Vector3(0.6, -BOUNCE, 0.6)
	else:
		velocity.y = 0.0


## A ring that closes on the place where it comes down.
func show_ring() -> void:
	ring.visible = true
	ring.global_position = Vector3(goal.x, 0.07, goal.z)
	var left := clampf(1.0 - time / flight, 0.0, 1.0)
	ring.scale = Vector3.ONE * lerpf(0.75, WIDE, left)
	ring.modulate = UiKit.GOLD if time > flight - Childhood.EARLY else UiKit.PAPER
