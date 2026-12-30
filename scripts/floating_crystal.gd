extends Node3D

@export var height := 0.14
@export var turn_speed := 0.7

var base_y := 0.0


func _ready() -> void:
	base_y = position.y


func _process(delta: float) -> void:
	rotate_y(turn_speed * delta)
	position.y = base_y + sin(Time.get_ticks_msec() * 0.0015) * height
