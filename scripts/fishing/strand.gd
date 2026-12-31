class_name Strand
extends Node3D
## A rod or a line: a chain of thin boxes through the given points.

var thick := 0.03
var paint := StandardMaterial3D.new()
var pieces: Array[MeshInstance3D] = []


static func make(parent: Node, width: float) -> Strand:
	var strand := Strand.new()
	strand.thick = width
	strand.top_level = true
	strand.visible = false
	parent.add_child(strand)
	return strand


func color(tone: Color, glow := 0.0) -> void:
	paint.albedo_color = tone
	paint.emission_enabled = glow > 0.0
	paint.emission = tone
	paint.emission_energy_multiplier = glow


## Bends from "start" to "end" through the pull of "middle".
func bend(start: Vector3, middle: Vector3, end: Vector3, count := 8) -> void:
	while pieces.size() < count:
		var piece := MeshInstance3D.new()
		piece.mesh = BoxMesh.new()
		piece.material_override = paint
		piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(piece)
		pieces.append(piece)
	global_transform = Transform3D.IDENTITY
	var from := start
	for i in count:
		var t := float(i + 1) / count
		var to := start.lerp(middle, t).lerp(middle.lerp(end, t), t)
		var way := to - from
		if way.length() > 0.001:
			var up := Vector3.RIGHT if absf(way.normalized().y) > 0.98 else Vector3.UP
			pieces[i].transform = Transform3D(Basis.looking_at(way, up).scaled_local(Vector3(thick, thick, way.length() * 1.04)), (from + to) * 0.5)
		from = to
	visible = true
