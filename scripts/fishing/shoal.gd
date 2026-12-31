class_name Shoal
extends Node3D
## The fish of one stream or lake. Level.enter() puts one in each water; a caught fish is replaced after a while.

const COMMON := ["sardina", "sardina", "trucha"]
const LOCAL := {"aldea": ["bagre"], "cerezo": ["cerezo", "cerezo"], "nevado": ["trucha"], "lago": ["carpa", "carpa", "bagre", "lucio"]}
const RARE_CHANCE := 0.06
const RETURN := 7.0
## Players only reach this part of the long streams.
const REACH := Vector2(-7.5, 7.5)

var water: Node3D
var pool: Array = []
var wanted := 3
var wait := 0.0


static func fill(level: Level, town: String) -> void:
	for water in Waters.all():
		if level.is_ancestor_of(water):
			var shoal := Shoal.new()
			shoal.water = water
			shoal.pool = COMMON + LOCAL.get(town, [])
			shoal.wanted = 9 if water.half.x > 3.0 else 4
			level.add_child(shoal)


func _physics_process(delta: float) -> void:
	wait -= delta
	if wait > 0.0:
		return
	if get_child_count() < wanted:
		add_fish()
		wait = RETURN if get_child_count() >= wanted - 1 else 0.02


func add_fish() -> void:
	var half: Vector2 = water.half
	for i in 12:
		var z := clampf(water.global_position.z + randf_range(-half.y, half.y), REACH.x, REACH.y)
		var spot := Vector3(water.global_position.x + randf_range(-half.x, half.x), 0, z)
		if not Waters.is_open(water, spot) or not Waters.is_open(water, spot + Vector3(0.4, 0, 0)) or not Waters.is_open(water, spot - Vector3(0.4, 0, 0)):
			continue
		var fish := Fish.new()
		fish.water = water
		fish.species = pool.pick_random()
		var lonely := get_children().all(func(other: Fish) -> bool: return not other.rare)
		fish.rare = lonely and randf() < (RARE_CHANCE)
		if fish.rare:
			fish.species = Fish.RARE[0]
		add_child(fish)
		fish.global_position = spot
		fish.goal = spot
		return
