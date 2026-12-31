extends Camera3D

@export var target: Node3D
@export var distance := 16.5
@export var pitch_degrees := 27.0
@export var smoothing := 5.0
@export var minimum := Vector2(-9.0, -9.5)
@export var maximum := Vector2(13.0, 3.5)

var focus := Vector3.ZERO
var shift := Vector3.ZERO
var zoom := 1.0
var near_blur := 0.0
var far_blur := 0.0


func _ready() -> void:
	# The scene keeps its own copy between games, so the blur must not be changed there.
	attributes = attributes.duplicate()
	near_blur = attributes.dof_blur_near_distance
	far_blur = attributes.dof_blur_far_distance
	focus = wanted_focus()
	place()


func _physics_process(delta: float) -> void:
	focus = focus.lerp(wanted_focus(), 1.0 - exp(-smoothing * delta))
	place()


func wanted_focus() -> Vector3:
	var p := target.global_position
	return Vector3(clampf(p.x, minimum.x, maximum.x), p.y + 1.1, clampf(p.z, minimum.y, maximum.y)) + shift


func place() -> void:
	var pitch := deg_to_rad(pitch_degrees)
	global_position = focus + Vector3(0.0, sin(pitch), cos(pitch)) * distance * zoom
	rotation = Vector3(-pitch, 0.0, 0.0)
	attributes.dof_blur_near_distance = near_blur * zoom
	attributes.dof_blur_far_distance = far_blur * zoom
