class_name Ground
## Tells what the player is standing on, to choose the sound of each step.

const STEPS := {
	"grass": "step_grass", "snow": "step_snow", "sand": "step_sand", "ash": "step_ash", "ice": "step_ice",
	"cobble": "step_stone", "stone": "step_stone", "stone_wall": "step_stone", "wood": "step_wood", "wood_dark": "step_wood", "crate": "step_wood", "barrel": "step_wood",
	"iron": "step_metal", "iron_plate": "step_metal", "gold": "step_metal",
}

static var town: Node3D
static var paths: Array[AABB] = []


static func step(body: Node, at: Vector3) -> String:
	if not is_instance_valid(body):
		return STEPS.grass
	if body.has_meta("slippery"):
		return STEPS.ice
	return STEPS.get("cobble" if on_path(at) else material_of(body), STEPS.grass)


## Paths are drawn over the ground and have no body of their own.
static func on_path(at: Vector3) -> bool:
	if town != Levels.room():
		town = Levels.room()
		paths.clear()
		for path: MeshInstance3D in town.find_children("Path*", "MeshInstance3D", true, false):
			paths.append((path.global_transform * path.get_aabb()).grow(0.03))
	return paths.any(func(path: AABB) -> bool: return path.has_point(at))


static func material_of(body: Node) -> String:
	var owner := body.get_parent()
	if owner.get_parent() is AbstractCrate:
		return owner.get_parent().value("matter")
	if owner is AbstractBridge:
		return owner.value("matter")
	var meshes := [owner] + owner.get_children()
	for mesh in meshes:
		if mesh is MeshInstance3D and mesh.get_active_material(0):
			return mesh.get_active_material(0).resource_path.get_file().get_basename()
	return ""
