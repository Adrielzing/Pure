class_name AbstractBridge
extends Abstractable
## Made of ice it is slippery; made of iron the magnet can hold on to it.

const TRIM := ["Post", "Rail"]


func define() -> void:
	add_property("matter", "Material", Matter.options("wood"))
	appeal = 0.3


func sound(_id: String) -> String:
	return Matter.SOUNDS[value("matter")]


## While walking over it the water below keeps being the target, unless the player looks at the tall handrail.
func closest_point(point: Vector3) -> Vector3:
	var away := (point - global_position - reach_center).abs()
	if away.x > reach_size.x * 0.5 or away.z > reach_size.z * 0.5:
		return super(point)
	return Vector3(point.x, point.y, global_position.z - reach_size.z * 0.5)


func apply(_id: String) -> void:
	var matter: String = value("matter")
	for mesh: MeshInstance3D in visuals():
		var trim := TRIM.any(func(part: String) -> bool: return mesh.name.begins_with(part))
		mesh.material_override = Matter.surface("wood_dark" if trim and matter == "wood" else matter)
	var body: StaticBody3D = $Body
	if matter == "ice":
		body.set_meta("slippery", true)
	elif body.has_meta("slippery"):
		body.remove_meta("slippery")
	if matter == "iron":
		add_to_group("anchors")
	elif is_in_group("anchors"):
		remove_from_group("anchors")
	for side: float in [-1.0, 0.0, 1.0]:
		Effects.burst(get_parent(), global_position + Vector3(side * 1.6, 0.4, 0), Matter.DUST[matter], 12, 2.2)
