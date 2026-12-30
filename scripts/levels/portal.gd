class_name Portal
extends Node3D

@export var town := ""
@export var door := ""
@export var arrival := Vector3(0, 0.1, 1.6)

const PREPARE := 8.0
const HALF := Vector2(0.75, 0.45)

@onready var player: Player = get_tree().get_first_node_in_group("player")


func _physics_process(_delta: float) -> void:
	var away := player.global_position - global_position
	if away.length() < PREPARE:
		Levels.main.prepare(town)
	if absf(away.x) < HALF.x and absf(away.z) < HALF.y and absf(away.y) < 1.0:
		Levels.main.travel(town, door)


func exit_point() -> Vector3:
	return global_position + arrival
