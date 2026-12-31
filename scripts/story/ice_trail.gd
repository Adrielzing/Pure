class_name IceTrail
extends Node3D
## The only ice that he can make so far: pieces that come up right where they step and sink again behind them.

const CELL := 0.8
const TOP := -0.03
const THICK := 0.4
const AHEAD := 2.6
const BEHIND := 1.5
const WIDE := 1.55
const UP := 0.16
const DOWN := 0.55

var walkers: Array[Node3D] = []
var pieces := {}
var mesh := BoxMesh.new()
## Less than 1 when the glove goes wrong: less ice, and what there is trembles.
var strength := 1.0
var clock := 0.0
var melted := false


func _ready() -> void:
	mesh.size = Vector3(CELL - 0.03, THICK, CELL - 0.03)
	var ice: ShaderMaterial = load("res://materials/ice.tres").duplicate()
	ice.set_shader_parameter("present_a", 1.0)
	ice.set_shader_parameter("present_b", 1.0)
	mesh.material = ice


func _physics_process(delta: float) -> void:
	clock += delta
	if melted:
		return
	for walker in walkers:
		var here := walker.global_position
		for i in range(floori((here.x - BEHIND) / CELL), ceili((here.x + AHEAD) / CELL)):
			for j in range(floori((here.z - WIDE) / CELL), ceili((here.z + WIDE) / CELL) + 1):
				var cell := Vector2i(i, j)
				if not pieces.has(cell) and is_under(cell, here, 1.0) and (i + 0.5) * CELL > Trespass.SHORE + CELL * 0.4:
					raise(cell)
	for cell: Vector2i in pieces.keys():
		if walkers.all(func(walker: Node3D) -> bool: return not is_under(cell, walker.global_position, 1.35)):
			sink(cell)
		elif strength < 1.0:
			pieces[cell].rotation = Vector3(sin(clock * 19.0 + cell.x * 2.0), 0, cos(clock * 17.0 + cell.y * 3.0)) * 0.09 * (1.0 - strength)


## An uneven oval, longer to the front, where they are about to step.
func is_under(cell: Vector2i, at: Vector3, slack: float) -> bool:
	var away := Vector2((cell.x + 0.5) * CELL - at.x, cell.y * CELL - at.z)
	var reach := Vector2(AHEAD if away.x > 0.0 else BEHIND, WIDE) * strength * slack
	return (away / reach).length() < 0.86 + 0.28 * fposmod(sin(cell.x * 12.9 + cell.y * 78.2) * 437.5, 1.0)


func raise(cell: Vector2i) -> void:
	var piece := MeshInstance3D.new()
	piece.mesh = mesh
	add_child(piece)
	var top := Vector3((cell.x + 0.5) * CELL, TOP - THICK * 0.5, cell.y * CELL)
	piece.global_position = top + Vector3.DOWN * 0.45
	pieces[cell] = piece
	piece.create_tween().tween_property(piece, "global_position", top, UP).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func sink(cell: Vector2i) -> void:
	var piece: MeshInstance3D = pieces[cell]
	pieces.erase(cell)
	var tween := piece.create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(piece, "global_position:y", -0.95, DOWN)
	tween.tween_property(piece, "scale", Vector3.ONE * 0.6, DOWN)
	tween.tween_property(piece, "rotation", Vector3(randf_range(-0.5, 0.5), 0, randf_range(-0.5, 0.5)), DOWN)
	tween.chain().tween_callback(piece.queue_free)


func melt() -> void:
	melted = true
	for cell: Vector2i in pieces.keys():
		sink(cell)
