extends Node3D
## Behaves like a stream for the player and the crates, but the glove cannot change it.

const HALF := 1.5

@export var splash := Color("ff8a3c")

@onready var surface: MeshInstance3D = $Surface


func _ready() -> void:
	add_to_group("streams")


func _process(_delta: float) -> void:
	surface.get_active_material(0).set_shader_parameter("phase", Time.get_ticks_msec() * 0.00025)


func holds(point: Vector3) -> bool:
	return absf(point.x - global_position.x) < HALF and point.y < 0.05


func surface_height() -> float:
	return surface.global_position.y


func current_speed() -> float:
	return 0.2
