extends "res://tools/build_world.gd"
## Builds scenes/levels from TOWNS. To design a new town, add an entry here and its path in Levels.TOWNS.
## godot --path . --script tools/build_levels.gd            (all)
## godot --path . --script tools/build_levels.gd -- nevado  (only one)
## Not with --headless: it would save the grass empty. Rebuilding overwrites changes made in the editor.

const ROAD_Z := 0.7
const TOWNS := {
	"cerezo": {
		"title": "Villa Cerezo", "ground": "grass", "trees": ["tree_pink", "tree_pink", "tree_green"], "tufts": 170,
		"light": {"sun_color": "ffe3d6", "sun_energy": 1.5, "ambient_color": "b0a4e0", "ambient_energy": 0.65, "fog_color": "ffd0dc", "background": "6a5a86"},
		"west": ["aldea", "Este"], "east": ["nevado", "Oeste"],
		"streams": [[5.0, false]],
		"houses": [[-7.6, -5.2, "roof_red"], [-0.4, -5.4, "roof_blue"], [11.6, -5.3, "roof_red"]],
		"well": Vector3(-3.8, 0, 3.8),
		"lamps": [Vector3(-4.2, 0, -0.9), Vector3(2.2, 0, 2.8), Vector3(8.0, 0, -0.9)],
		"groves": [Vector3(-11.4, 0, -6.6), Vector3(-4.0, 0, -7.4), Vector3(2.6, 0, -6.8), Vector3(7.9, 0, -6.6), Vector3(15.4, 0, -4.2)],
		"bushes": [Vector3(-11.0, 0, 4.8), Vector3(-6.4, 0, 6.4), Vector3(1.2, 0, 5.6), Vector3(8.8, 0, 5.0), Vector3(13.0, 0, 6.0), Vector3(16.8, 0, 4.4)],
		"crates": [[Vector3(-1.4, 0, 3.2), 0]],
		"relics": [["stick", Vector3(-9.6, 0, 1.6)], ["board", Vector3(9.4, 0, 2.6)]],
		"enemies": [["guardian", Vector3(12.0, 0.05, -1.8)], ["slime_cherry", Vector3(-6.0, 0.05, 4.6)], ["lantern", Vector3(10.6, 0.05, 1.6)], ["plant_cherry", Vector3(14.4, 0.05, 2.8)]],
	},
	"nevado": {
		"title": "Pueblo Nevado", "ground": "snow", "trees": ["tree_snow"], "tufts": 0,
		"light": {"sun_color": "dbe6ff", "sun_energy": 1.15, "ambient_color": "8fa6e6", "ambient_energy": 0.7, "fog_color": "d6e2ff", "background": "55648e"},
		"west": ["cerezo", "Este"], "east": ["desierto", "Oeste"],
		"streams": [[-2.5, true], [9.0, false]],
		"houses": [[-8.4, -5.2, "roof_blue"], [3.2, -5.4, "roof_blue"], [14.4, -5.3, "roof_red"]],
		"well": Vector3(3.4, 0, 3.9),
		"lamps": [Vector3(-5.4, 0, -0.9), Vector3(1.0, 0, -0.9), Vector3(6.2, 0, 2.7), Vector3(12.2, 0, -0.9)],
		"groves": [Vector3(-12.4, 0, -6.8), Vector3(-4.9, 0, -6.4), Vector3(6.6, 0, -7.0), Vector3(11.0, 0, -6.6), Vector3(17.9, 0, -6.6)],
		"bushes": [Vector3(-10.6, 0, 5.2), Vector3(1.0, 0, 5.8), Vector3(13.0, 0, 5.8), Vector3(17.4, 0, 4.8)],
		"crates": [[Vector3(-6.4, 0, 3.0), 2], [Vector3(5.6, 0, 4.6), 0]],
		"relics": [["stone", Vector3(-10.0, 0, 2.6)], ["stick", Vector3(2.4, 0, 1.8)]],
		"enemies": [["guardian", Vector3(3.5, 0.05, -1.8)], ["plant_ice", Vector3(1.4, 0.05, 2.8)], ["slime_ice", Vector3(4.8, 0.05, 1.6)], ["golem_ice", Vector3(13.0, 0.05, 2.2)], ["plant_ice", Vector3(15.0, 0.05, 3.4)]],
	},
	"desierto": {
		"title": "Oasis Dorado", "ground": "sand", "trees": ["tree_gold", "tree_green"], "tufts": 40, "tuft_tint": "e8c070",
		"light": {"sun_color": "ffe2a8", "sun_energy": 1.8, "ambient_color": "c0a8c0", "ambient_energy": 0.6, "fog_color": "ffe0a0", "background": "a07860"},
		"west": ["nevado", "Este"], "east": ["fragua", "Oeste"],
		"walls": [-4.4, 8.2],
		"houses": [[-9.4, -5.2, "roof_red"], [2.0, -5.4, "roof_red"], [13.6, -5.3, "roof_red"]],
		"well": Vector3(2.0, 0, 3.6),
		"lamps": [Vector3(-6.4, 0, -0.9), Vector3(5.8, 0, -0.9), Vector3(10.6, 0, -0.9)],
		"groves": [Vector3(-13.0, 0, -6.8), Vector3(-1.6, 0, -6.8), Vector3(5.6, 0, -6.6), Vector3(10.2, 0, -7.0), Vector3(17.4, 0, -6.4)],
		"bushes": [Vector3(-11.6, 0, 5.2), Vector3(0.2, 0, 5.4), Vector3(4.4, 0, 5.2), Vector3(16.4, 0, 5.2)],
		"crates": [[Vector3(-4.4, 0, ROAD_Z), 1], [Vector3(8.2, 0, ROAD_Z), 3], [Vector3(11.4, 0, 4.4), 0]],
		"relics": [["stick", Vector3(-9.8, 0, 2.6)], ["stone", Vector3(4.6, 0, 2.6)]],
		"enemies": [["guardian", Vector3(-2.0, 0.05, 2.6)], ["cactus", Vector3(-1.6, 0.05, -1.4)], ["cactus", Vector3(6.4, 0.05, 3.6)], ["slime_sand", Vector3(3.8, 0.05, 1.2)], ["scorpion", Vector3(12.6, 0.05, 1.8)], ["slime_sand", Vector3(14.0, 0.05, 3.6)]],
	},
	"fragua": {
		"title": "La Fragua", "ground": "ash", "trees": ["tree_red"], "tufts": 0,
		"light": {"sun_color": "ff9a6a", "sun_energy": 0.8, "ambient_color": "8a6ab0", "ambient_energy": 0.7, "fog_color": "ff9060", "background": "38243c"},
		"west": ["desierto", "Este"], "east": ["aldea", "Este"],
		"lava": [0.0, 10.6],
		"houses": [[-7.4, -5.2, "roof_red"], [5.3, -5.4, "roof_red"]],
		"shrine": Vector3(15.2, 0, -4.8),
		"lamps": [Vector3(-3.6, 0, 1.4), Vector3(3.6, 0, 0.1), Vector3(7.0, 0, 1.4), Vector3(14.2, 0, 0.1)],
		"groves": [Vector3(-11.4, 0, -6.8), Vector3(-3.6, 0, -6.6), Vector3(2.6, 0, -7.0), Vector3(8.3, 0, -6.8), Vector3(18.0, 0, -6.6)],
		"bushes": [],
		"crates": [[Vector3(-5.6, 0, 4.0), 4], [Vector3(5.4, 0, 3.6), 4]],
		"relics": [["stick", Vector3(-10.0, 0, 2.4)], ["board", Vector3(5.2, 0, 1.8)]],
		"magnet": Vector3(-8.4, 0, 1.2),
		"enemies": [["guardian", Vector3(-4.0, 0.05, -1.2)], ["guardian", Vector3(15.0, 0.05, -1.8)], ["slime_lava", Vector3(-6.0, 0.05, 2.6)], ["plant_fire", Vector3(5.4, 0.05, -1.6)], ["slime_lava", Vector3(6.0, 0.05, 2.6)], ["golem_ember", Vector3(14.6, 0.05, 3.0)], ["plant_fire", Vector3(17.0, 0.05, 3.2)]],
	},
}

const TEMPLE_DOOR := Vector3(3.4, 0, 3.9)

var boxes := {}
var quads := {}


func _initialize() -> void:
	var wanted := OS.get_cmdline_user_args()
	load_materials()
	if wanted.is_empty() or wanted.has("aldea"):
		build_aldea()
	if wanted.is_empty() or wanted.has("templo"):
		build_templo()
	for id: String in TOWNS:
		if wanted.is_empty() or wanted.has(id):
			rng.seed = hash(id)
			build_town(id, TOWNS[id])
	quit()


func load_materials() -> void:
	for file in DirAccess.get_files_at("res://materials"):
		mats[file.get_basename()] = load("res://materials/" + file)
	for tile in ["snow", "sand", "ash"]:
		var m: StandardMaterial3D = mats["grass"].duplicate()
		m.albedo_texture = load("res://art/tiles/%s.png" % tile)
		mats[tile] = store(m, "res://materials/%s.tres" % tile)
	var lava := ShaderMaterial.new()
	lava.shader = load("res://shaders/lava.gdshader")
	lava.set_shader_parameter("lava_texture", load("res://art/tiles/lava.png"))
	mats["lava"] = store(lava, "res://materials/lava.tres")
	var veil := StandardMaterial3D.new()
	veil.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	veil.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	veil.albedo_color = Color(0.45, 1.3, 1.25, 0.45)
	mats["portal"] = store(veil, "res://materials/portal.tres")
	var red: StandardMaterial3D = veil.duplicate()
	red.albedo_color = Color(1.5, 0.35, 0.45, 0.5)
	mats["portal_boss"] = store(red, "res://materials/portal_boss.tres")


# Equal pieces share one mesh, so towns weigh less and draw in batches.
func block(parent: Node, id: String, size: Vector3, at: Vector3, material: String, solid := false, turn := Vector3.ZERO) -> MeshInstance3D:
	var n := super(parent, id, size, at, material, solid, turn)
	var key := [size, material]
	if not boxes.has(key):
		boxes[key] = n.mesh
	n.mesh = boxes[key]
	return n


func billboard(parent: Node, id: String, at: Vector3, flip := false, size := 1.0) -> MeshInstance3D:
	size = snappedf(size, 0.1)
	var n := super(parent, id, at, flip, size)
	var key := [id, size]
	if not quads.has(key):
		quads[key] = n.mesh
	n.mesh = quads[key]
	return n


# Only the sun casts shadows in these towns.
func omni(parent: Node, at: Vector3, color: Color, energy: float, reach: float, _shadows := false) -> void:
	super(parent, at, color, energy, reach, false)


func start_level(title: String, light := {}) -> Node3D:
	boxes.clear()
	quads.clear()
	blocked.clear()
	root_node = Node3D.new()
	root_node.name = "Level"
	root_node.set_script(load("res://scripts/levels/level.gd"))
	root_node.set("title", title)
	for id: String in light:
		root_node.set(id, Color(light[id]) if light[id] is String else light[id])
	return root_node


func build_aldea() -> void:
	start_level("Aldea del Arroyo")
	root_node.add_child((load("res://scenes/world.tscn") as PackedScene).instantiate())
	portal("Este", Vector3(18.25, 0, -0.45), "cerezo", "Oeste", Vector3(-0.4, 0.1, 1.6))
	portal("Templo", TEMPLE_DOOR, "templo", "Salida")
	redden(root_node.get_node("Templo"))
	place_things({
		"relics": [["stick", Vector3(1.7, 0.05, 2.0)], ["stone", Vector3(-0.9, 0.05, -1.8)], ["board", Vector3(1.8, 0.05, -2.0)], ["stick", Vector3(8.2, 0.0, 3.4)], ["stone", Vector3(16.2, 0.0, 2.4)], ["board", Vector3(-5.6, 0.0, 1.6)]],
		"magnet": Vector3(0.4, 0.0, -0.8),
		"energy": Vector3(-2.0, 0.0, -0.9),
		"enemies": [["slime", Vector3(-8.5, 0.05, 3.2)], ["slime", Vector3(6.0, 0.05, 4.2)], ["slime", Vector3(16.0, 0.05, -3.0)], ["plant", Vector3(-11.5, 0.05, 1.0)], ["plant", Vector3(17.5, 0.05, 4.5)]],
	})
	save_scene(root_node, "res://scenes/levels/aldea.tscn")


func redden(gate: Node) -> void:
	(gate.get_node("Veil") as MeshInstance3D).material_override = mats["portal_boss"]
	for light in gate.find_children("*", "OmniLight3D", true, false):
		light.light_color = Color("ff5a6a")


## The arena of the boss. Everything its armours ask for is inside: metal to make, lamps, boards and lava.
func build_templo() -> void:
	start_level("Templo de las Eras", {"sun_color": "e0b8ff", "sun_energy": 0.95, "ambient_color": "8070c8", "ambient_energy": 0.75, "fog_color": "c090ff", "background": "2a1c44", "camera_minimum": Vector2(-9.0, -4.0), "camera_maximum": Vector2(14.0, 3.5)})
	build_ground("ash", [8.0])
	var t := group("Temple", root_node)
	block(t, "PathFloor", Vector3(18.0, 0.1, 9.4), Vector3(-2.9, 0.004, 0.9), "cobble")
	block(t, "PathIsland", Vector3(8.6, 0.1, 9.4), Vector3(14.2, 0.004, 0.9), "cobble")
	town_lava(8.0)
	for i in 9:
		var x := -13.0 + i * 4.0
		if absf(x - 8.0) < 2.4:
			continue
		var tall: float = [4.2, 3.4, 4.6, 2.6][i % 4]
		block(t, "Base", Vector3(1.3, 0.4, 1.3), Vector3(x, 0.2, -5.4), "stone_wall", true)
		block(t, "Column", Vector3(0.85, tall, 0.85), Vector3(x, tall * 0.5, -5.4), "stone_wall", true)
		block(t, "Capital", Vector3(1.2, 0.34, 1.2), Vector3(x, tall + 0.1, -5.4), "gold" if i % 2 == 0 else "stone_wall")
	block(t, "Wall", Vector3(20.6, 1.5, 0.7), Vector3(-4.2, 0.75, -6.6), "stone_wall", true)
	block(t, "Wall", Vector3(10.0, 1.5, 0.7), Vector3(14.8, 0.75, -6.6), "stone_wall", true)
	portal("Salida", Vector3(-12.2, 0, -1.6), "aldea", "Templo")
	var props := group("Props", root_node)
	for at: Vector3 in [Vector3(-9.4, 0, -3.6), Vector3(-4.6, 0, -3.8), Vector3(0.4, 0, -3.8), Vector3(5.2, 0, -3.6), Vector3(-7.6, 0, 5.4), Vector3(-1.4, 0, 5.6), Vector3(4.8, 0, 5.4), Vector3(11.4, 0, -3.6), Vector3(16.8, 0, -3.6)]:
		lamp(props, at)
	for at: Vector3 in [Vector3(-6.4, 0, 2.6), Vector3(-5.2, 0, -1.8), Vector3(-2.2, 0, 3.8), Vector3(4.6, 0, 3.4)]:
		var c := abstract_group("AbstractCrate", props, at, "abstract_crate", "Caja", Vector3(0, 0.45, 0), Vector3(0.9, 0.9, 0.9))
		block(c, "Mesh", Vector3.ONE * 0.9, Vector3(0, 0.45, 0), "crate", true)
	town_limits()
	place_things({
		"relics": [["stick", Vector3(-10.4, 0.05, 2.2)], ["board", Vector3(-9.2, 0.05, 3.6)], ["stone", Vector3(-10.8, 0.05, 4.2)], ["board", Vector3(2.8, 0.05, 4.6)], ["stick", Vector3(12.0, 0.05, 4.2)]],
		"magnet": Vector3(-9.4, 0.0, 0.6),
		"energy": Vector3(-10.8, 0.0, 0.9),
	})
	var boss: Node3D = (load("res://scenes/enemy.tscn") as PackedScene).instantiate()
	boss.name = "Boss"
	boss.set_script(load("res://scripts/combat/boss.gd"))
	boss.position = Vector3(0, 0.05, 0)
	root_node.add_child(boss)
	var bar := CanvasLayer.new()
	bar.name = "BossBar"
	bar.set_script(load("res://scripts/combat/boss_bar.gd"))
	root_node.add_child(bar)
	save_scene(root_node, "res://scenes/levels/templo.tscn")


func build_town(id: String, town: Dictionary) -> void:
	start_level(town.title, town.light)
	var channels: Array[float] = []
	for entry: Array in town.get("streams", []):
		channels.append(entry[0])
	for x: float in town.get("lava", []):
		channels.append(x)
	build_ground(town.ground, channels)
	for entry: Array in town.get("streams", []):
		town_stream(entry[0], entry[1])
	for x: float in town.get("lava", []):
		town_lava(x)
	for x: float in town.get("walls", []):
		town_wall(x)
	for i in town.houses.size():
		var house: Array = town.houses[i]
		build_house("House%d" % (i + 1), Vector3(house[0], 0, house[1]), Vector3(rng.randf_range(4.4, 5.2), 2.8, 3.6), house[2])
	if town.has("well"):
		build_well(town.well)
	if town.has("shrine"):
		build_shrine(town.shrine)
	portal("Oeste", Vector3(-13.4, 0, -0.45), town.west[0], town.west[1])
	portal("Este", Vector3(17.6, 0, -0.45), town.east[0], town.east[1])
	var props := group("Props", root_node)
	for at: Vector3 in town.lamps:
		lamp(props, at)
		blocked.append(Rect2(at.x - 0.3, at.z - 0.3, 0.6, 0.6))
	for entry: Array in town.crates:
		var at: Vector3 = entry[0]
		var c := abstract_group("AbstractCrate", props, at, "abstract_crate", "Caja", Vector3(0, 0.45, 0), Vector3(0.9, 0.9, 0.9))
		c.set("matter_index", entry[1])
		block(c, "Mesh", Vector3.ONE * 0.9, Vector3(0, 0.45, 0), "crate", true)
		blocked.append(Rect2(at.x - 0.6, at.z - 0.6, 1.2, 1.2))
	town_trees(town, channels)
	if town.tufts > 0:
		town_tufts(town, channels)
	town_limits()
	place_things(town)
	save_scene(root_node, "res://scenes/levels/%s.tscn" % id)


func build_ground(ground: String, channels: Array[float]) -> void:
	var t := group("Terrain", root_node)
	var left := -36.0
	for x in channels + [39.0]:
		var right: float = x - 1.55
		block(t, "Ground", Vector3(right - left, 2, 51), Vector3((left + right) * 0.5, -1, -7.5), ground, true)
		var from := maxf(left, -14.8)
		var to := minf(right, 19.0)
		var road := Rect2(from, ROAD_Z - 1.1, to - from, 2.2)
		blocked.append(road)
		block(t, "Path", Vector3(road.size.x, 0.1, road.size.y), Vector3(road.get_center().x, 0.002, ROAD_Z), "cobble")
		left = x + 1.55
	for x in channels:
		for side in [-1.5, 1.5]:
			block(t, "Bank", Vector3(0.3, 1.5, 51), Vector3(x + side, -0.72, -7.5), "stone_wall")
		block(t, "Bed", Vector3(4, 0.2, 51), Vector3(x, -1.6, -7.5), "cobble")


func town_stream(x: float, frozen: bool) -> void:
	var stream := abstract_group("Stream", root_node, Vector3(x, 0, -6), "abstract_water", "Agua", Vector3.ZERO, Vector3(3.5, 2.0, 40))
	if frozen:
		stream.set_meta("frozen", true)
	var plane := PlaneMesh.new()
	plane.size = Vector2(3.1, 48)
	plane.material = mats["water"]
	var surface := MeshInstance3D.new()
	surface.name = "Surface"
	surface.mesh = plane
	surface.position.y = -0.42
	stream.add_child(surface)
	block(stream, "Ice", Vector3(3.0, 0.5, 48), Vector3(0, -0.28, 0), "ice")
	collider(stream, Vector3(3.1, 0.5, 40), Vector3(0, -0.27, 0))
	var body: StaticBody3D = stream.get_node("Body")
	body.name = "IceBody"
	body.set_meta("slippery", true)
	(body.get_node("Shape") as CollisionShape3D).disabled = true
	banks(stream)
	steam(stream, Vector3(0, -0.7, 4), Vector3(1.4, 0.1, 12), 400, 0.17)


func town_lava(x: float) -> void:
	var flow := group("Lava", root_node, Vector3(x, 0, -6))
	flow.set_script(load("res://scripts/levels/lava.gd"))
	var plane := PlaneMesh.new()
	plane.size = Vector2(3.1, 48)
	plane.material = mats["lava"]
	var surface := MeshInstance3D.new()
	surface.name = "Surface"
	surface.mesh = plane
	surface.position.y = -0.42
	flow.add_child(surface)
	banks(flow)
	for z in [0.0, 6.5, 13.0]:
		omni(flow, Vector3(0, 0.6, z), Color("ff7a30"), 1.6, 5.0)


func banks(parent: Node3D) -> void:
	var barriers := group("Barriers", parent)
	for side in [-1.55, 1.55]:
		collider(barriers, Vector3(0.2, 3, 40), Vector3(side, 0.8, 0))
	for wall in barriers.get_children():
		wall.collision_layer = 4


func town_wall(x: float) -> void:
	var w := group("Wall", root_node, Vector3(x, 0, 0))
	for span: Vector2 in [Vector2(-8.6, ROAD_Z - 0.6), Vector2(ROAD_Z + 0.6, 7.9)]:
		var length := span.y - span.x
		var middle := (span.x + span.y) * 0.5
		block(w, "Stone", Vector3(0.7, 1.5, length), Vector3(0, 0.75, middle), "stone_wall", true)
		block(w, "Top", Vector3(0.9, 0.16, length), Vector3(0, 1.56, middle), "stone_wall")
	blocked.append(Rect2(x - 0.6, -8.6, 1.2, 16.5))


func portal(id: String, at: Vector3, town: String, door: String, arrival := Vector3(0, 0.1, 1.6)) -> void:
	var p := group(id, root_node, at)
	p.set_script(load("res://scripts/levels/portal.gd"))
	p.set("town", town)
	p.set("door", door)
	p.set("arrival", arrival)
	for x in [-0.95, 0.95]:
		block(p, "Pillar", Vector3(0.36, 2.5, 0.42), Vector3(x, 1.25, 0), "stone_wall", true)
	block(p, "Lintel", Vector3(2.6, 0.34, 0.54), Vector3(0, 2.6, 0), "stone_wall")
	quad(p, "Veil", "portal", Vector2(1.54, 2.43), Vector3(0, 1.215, -0.1))
	(p.get_node("Veil") as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	collider(p, Vector3(1.6, 2.5, 0.2), Vector3(0, 1.25, -0.6))
	omni(p, Vector3(0, 1.2, 0.5), Color("6ff5e8"), 1.2, 3.4)
	blocked.append(Rect2(at.x - 1.4, at.z - 0.9, 2.8, 2.0))


func town_trees(town: Dictionary, channels: Array[float]) -> void:
	var trees := group("Trees", root_node)
	var kinds: Array = town.trees
	for spot: Vector3 in town.groves:
		var kind: String = kinds[rng.randi() % kinds.size()]
		var living := abstract_group("LivingTree", trees, spot, "abstract_tree", "Árbol", Vector3(0, 1, 0), Vector3(0.6, 2, 0.4))
		living.set("kind", kind)
		var crown := group("Visual", living)
		billboard(crown, kind, Vector3.ZERO, rng.randf() < 0.5).name = "Front"
		billboard(crown, kind, Vector3(rng.randf_range(-0.25, 0.25), -0.02, -0.45), rng.randf() < 0.5).name = "Back"
		collider(living, Vector3(0.6, 3, 0.4), Vector3(0, 1.5, 0))
		blocked.append(Rect2(spot.x - 0.5, spot.z - 0.4, 1.0, 0.8))
	for spot: Vector3 in town.bushes:
		billboard(trees, "bush", spot, rng.randf() < 0.5, rng.randf_range(0.9, 1.2))
		collider(trees, Vector3(1.1, 1.2, 0.4), spot + Vector3(0, 0.6, 0))
		blocked.append(Rect2(spot.x - 0.7, spot.z - 0.3, 1.4, 0.6))
	# Background rows are out of reach: no colliders and no scripts.
	for row in 4:
		var x := -22.0 + row * 0.9
		while x < 27.0:
			var clear := true
			for channel in channels:
				clear = clear and absf(x - channel) > 2.1
			if clear:
				billboard(trees, kinds[rng.randi() % kinds.size()], Vector3(x, 0, -9.6 - row * 2.2 + rng.randf_range(-0.6, 0.6)), rng.randf() < 0.5, rng.randf_range(1.0, 1.3))
			x += rng.randf_range(1.9, 2.8)


func town_tufts(town: Dictionary, channels: Array[float]) -> void:
	var grass := group("Grass", root_node)
	for kind in range(1, 6):
		var id := "tuft_%d" % kind
		var texture: Texture2D = load("res://art/props/%s.png" % id)
		var mesh := QuadMesh.new()
		mesh.size = Vector2(texture.get_width(), texture.get_height()) / TEXELS
		mesh.center_offset = Vector3(0, mesh.size.y * 0.5 - 0.02, 0)
		mesh.material = mats[id]
		if town.has("tuft_tint"):
			mesh.material = mats[id].duplicate()
			mesh.material.set_shader_parameter("tint", Color(town.tuft_tint))
		var spots: Array[Vector3] = []
		while spots.size() < (town.tufts if kind < 3 else town.tufts / 4):
			var at := Vector3(rng.randf_range(-16.0, 21.0), 0, rng.randf_range(-9.0, 9.5))
			var clear := true
			for channel in channels:
				clear = clear and absf(at.x - channel) > 1.9
			for r in blocked:
				clear = clear and not r.grow(0.12).has_point(Vector2(at.x, at.z))
			if clear:
				spots.append(at)
		var multi := MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.mesh = mesh
		multi.instance_count = spots.size()
		for i in spots.size():
			multi.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * rng.randf_range(0.8, 1.15)), spots[i]))
		var n := MultiMeshInstance3D.new()
		n.name = id.to_pascal_case()
		n.multimesh = multi
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_to_group("tufts", true)
		grass.add_child(n)


func town_limits() -> void:
	var l := group("Limits", root_node)
	collider(l, Vector3(1, 8, 20), Vector3(-15.5, 3, 0))
	collider(l, Vector3(1, 8, 20), Vector3(19.6, 3, 0))
	collider(l, Vector3(40, 8, 1), Vector3(2, 3, 7.9))
	collider(l, Vector3(40, 8, 1), Vector3(2, 3, -8.8))


func place_things(town: Dictionary) -> void:
	for entry: Array in town.get("relics", []):
		var relic: Node3D = (load("res://scenes/relic.tscn") as PackedScene).instantiate()
		relic.name = "Relic" + (entry[0] as String).capitalize()
		relic.set("kind", entry[0])
		relic.position = entry[1]
		root_node.add_child(relic, true)
	if town.has("magnet"):
		var pickup := build_magnet_pickup()
		pickup.position = town.magnet
		root_node.add_child(pickup)
	if town.has("energy"):
		var orb := group("EnergyPickup", root_node, town.energy)
		orb.set_script(load("res://scripts/energy/energy_pickup.gd"))
	for entry: Array in town.get("enemies", []):
		var enemy: Node3D = (load("res://scenes/%s.tscn" % ("guardian" if entry[0] == "guardian" else "enemy")) as PackedScene).instantiate()
		enemy.name = (entry[0] as String).capitalize()
		if entry[0] != "guardian":
			enemy.set("kind", entry[0])
		enemy.position = entry[1]
		root_node.add_child(enemy, true)
