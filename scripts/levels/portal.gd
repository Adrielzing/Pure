class_name Portal
extends Node3D

@export var town := ""
@export var door := ""
@export var arrival := Vector3(0, 0.1, 1.6)

const PREPARE := 8.0
const HALF := Vector2(0.75, 0.45)

@onready var player: Player = get_tree().get_first_node_in_group("player")


func _ready() -> void:
	add_to_group("portals")


func _physics_process(_delta: float) -> void:
	var away := player.global_position - global_position
	if away.length() < PREPARE and is_nearest():
		Levels.main.prepare(town)
	if absf(away.x) < HALF.x and absf(away.z) < HALF.y and absf(away.y) < 1.0:
		Levels.main.travel(town, door)


## Only one town is prepared at a time, so portals that stand close must not take turns.
func is_nearest() -> bool:
	var mine := player.global_position.distance_squared_to(global_position)
	for other: Portal in get_tree().get_nodes_in_group("portals"):
		if other != self and player.global_position.distance_squared_to(other.global_position) < mine:
			return false
	return true


func exit_point() -> Vector3:
	return global_position + arrival
