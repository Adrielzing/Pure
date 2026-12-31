class_name Waters
## Where there is water to fish in: streams and lakes, liquid or frozen, but never lava or steam.

const TOP := 0.9
const DEEP := 0.35


static func all() -> Array[Node3D]:
	var list: Array[Node3D] = []
	for water: Node3D in (Engine.get_main_loop() as SceneTree).get_nodes_in_group("streams"):
		if "half" in water and not water.is_queued_for_deletion():
			list.append(water)
	return list


static func fishable(water: Node3D) -> bool:
	return is_instance_valid(water) and water.value("state") != "steam"


static func frozen(water: Node3D) -> bool:
	return water.value("state") == "ice"


static func level_of(water: Node3D) -> float:
	return -0.02 if frozen(water) else -0.42


## The water under a point, or null over land, piers and bridges.
static func at(point: Vector3) -> Node3D:
	for water in all():
		if fishable(water) and is_open(water, point):
			return water
	return null


static func is_open(water: Node3D, point: Vector3) -> bool:
	var away := (point - water.global_position).abs()
	if away.x > water.half.x or away.z > water.half.y:
		return false
	var query := PhysicsRayQueryParameters3D.create(Vector3(point.x, TOP, point.z), Vector3(point.x, -DEEP, point.z), 1)
	var skip: Array[RID] = [(water.get_node("IceBody") as StaticBody3D).get_rid()]
	var player := water.get_tree().get_first_node_in_group("player") as Player
	skip.append(player.get_rid())
	query.exclude = skip
	return water.get_world_3d().direct_space_state.intersect_ray(query).is_empty()


## The farthest open point from "start" towards "end", so fish never swim across the shore.
static func reach(water: Node3D, start: Vector3, end: Vector3) -> Vector3:
	var best := start
	var steps := ceili(start.distance_to(end) / 0.3)
	for i in range(1, steps + 1):
		var next := start.lerp(end, float(i) / steps)
		# Look a little ahead, to keep the whole shadow on the water.
		if not is_open(water, next + (end - start).normalized() * 0.4):
			break
		best = next
	return best


static func wander(water: Node3D, start: Vector3, far: float, away := Vector3.INF) -> Vector3:
	var best := start
	for i in 5:
		var way := Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU) * randf_range(far * 0.4, far)
		var spot := reach(water, start, start + way)
		if away != Vector3.INF:
			if spot.distance_to(away) > best.distance_to(away):
				best = spot
		elif spot.distance_to(start) > 0.5:
			return spot
	return best
