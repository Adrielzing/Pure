extends Node3D

@onready var sprite: Sprite3D = $Sprite


func _ready() -> void:
	sprite.pixel_size = 0.65 / 24.0
	var player: Player = get_tree().get_first_node_in_group("player")
	if player and player.get_node("Magnet").owned:
		queue_free()


func _physics_process(_delta: float) -> void:
	sprite.position.y = 0.75 + sin(Time.get_ticks_msec() * 0.003) * 0.08
	sprite.frame = int(Time.get_ticks_msec() / 700.0) % 2
	var player: Player = get_tree().get_first_node_in_group("player")
	if global_position.distance_to(player.global_position) > 0.85:
		return
	var magnet: Magnet = player.get_node("Magnet")
	magnet.collect()
	magnet.timeline.show_toast(magnet.icon(), "Guante magnético", "Atrae o repele el metal. Con una tabla se vuelve patineta.")
	queue_free()
