extends Node3D

var sprite := Sprite3D.new()

@onready var energy: Energy = get_tree().get_first_node_in_group("player").get_node("Energy")


func _ready() -> void:
	if energy.owned:
		queue_free()
		return
	sprite.texture = Energy.ICON
	sprite.pixel_size = 0.65 / 24.0
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	add_child(sprite)
	var light := OmniLight3D.new()
	light.position = Vector3(0, 0.7, 0.4)
	light.light_color = Color("ffd35a")
	light.omni_range = 2.4
	add_child(light)


func _physics_process(_delta: float) -> void:
	sprite.position.y = 0.75 + sin(Time.get_ticks_msec() * 0.003) * 0.08
	if global_position.distance_to(energy.player.global_position) < 0.85:
		energy.collect()
		queue_free()
