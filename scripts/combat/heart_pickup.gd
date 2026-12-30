class_name HeartPickup
extends Sprite3D

var life := 12.0
var floor_height := 0.0


static func drop(world: Node, at: Vector3) -> void:
	var heart := HeartPickup.new()
	world.add_child(heart)
	heart.global_position = at
	heart.floor_height = at.y


func _ready() -> void:
	texture = preload("res://art/combat/combat.png")
	hframes = 4
	vframes = 4
	frame = 12
	pixel_size = 0.5 / 24.0
	texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	shaded = false


func _physics_process(delta: float) -> void:
	life -= delta
	position.y = floor_height + 0.4 + sin(life * 4.0) * 0.06
	visible = life > 3.0 or int(life * 8.0) % 2 == 0
	var player: Player = get_tree().get_first_node_in_group("player")
	if global_position.distance_to(player.global_position) < 0.8:
		player.get_node("Combat").heal(2)
		queue_free()
	elif life <= 0.0:
		queue_free()
