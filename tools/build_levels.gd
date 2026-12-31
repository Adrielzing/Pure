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

const YARD_PATH := Vector2(-5.15, -3.05)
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
	if wanted.is_empty() or wanted.has("ruinas"):
		rng.seed = hash("ruinas")
		build_ruinas()
	if wanted.is_empty() or wanted.has("lago"):
		rng.seed = hash("lago")
		build_lago()
	if wanted.is_empty() or wanted.has("patio"):
		rng.seed = hash("patio")
		build_patio()
	if wanted.is_empty() or wanted.has("orilla"):
		rng.seed = hash("orilla")
		build_orilla()
	if wanted.is_empty() or wanted.has("coto"):
		rng.seed = hash("coto")
		build_coto()
	if wanted.is_empty() or wanted.has("manzano"):
		rng.seed = hash("manzano")
		build_manzano()
	if wanted.is_empty() or wanted.has("valle"):
		rng.seed = hash("valle")
		build_valle()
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
	for entry: Array in [["charred", "wood_dark", "5a4a50"], ["rubble", "stone_wall", "8c8088"], ["plaster_burnt", "plaster", "8a7a78"], ["roof_burnt", "roof_red", "6e5a62"], ["wood_burnt", "wood", "80686a"]]:
		var burnt: StandardMaterial3D = mats[entry[1]].duplicate()
		burnt.albedo_color = Color(entry[2])
		mats[entry[0]] = store(burnt, "res://materials/%s.tres" % entry[0])
	mats["ember"] = plain(Color("ff7a2c"), "ember", 2.2)
	mats["soot"] = plain(Color("241c26"), "soot")
	for id: String in ["tree_dead_1", "tree_dead_2"]:
		mats[id] = sprite_material("res://art/props/%s.png" % id, 0.008, "res://materials/%s.tres" % id)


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
	portal("Oeste", Vector3(-13.2, 0, 2.2), "ruinas", "Este")
	portal("Lago", Vector3(8.0, 0, 4.2), "lago", "Oeste", Vector3(0, 0.1, 1.2))
	redden(root_node.get_node("Templo"))
	place_things({
		"relics": [["stick", Vector3(1.7, 0.05, 2.0)], ["stone", Vector3(-0.9, 0.05, -1.8)], ["board", Vector3(1.8, 0.05, -2.0)], ["stick", Vector3(5.4, 0.0, 5.8)], ["stone", Vector3(16.2, 0.0, 2.4)], ["board", Vector3(-5.6, 0.0, 1.6)]],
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
	var span: Vector2 = town.get("span", Vector2(-22.0, 27.0))
	for row: int in town.get("rows", 4):
		var x := span.x + row * 0.9
		while x < span.y:
			var clear := true
			for channel in channels:
				clear = clear and absf(x - channel) > 2.1
			if clear:
				billboard(trees, kinds[rng.randi() % kinds.size()], Vector3(x, 0, town.get("back", -9.6) - row * 2.2 + rng.randf_range(-0.6, 0.6)), rng.randf() < 0.5, rng.randf_range(1.0, 1.3))
			x += rng.randf_range(1.9, 2.8)


func town_tufts(town: Dictionary, channels: Array[float]) -> void:
	var grass := group("Grass", root_node)
	var span: Vector2 = town.get("meadow", Vector2(-16.0, 21.0))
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
			var at := Vector3(rng.randf_range(span.x, span.y), 0, rng.randf_range(-9.0, 9.5))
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


## A town that burned down. Nothing blocks the way: the danger is what moved in afterwards.
func build_ruinas() -> void:
	start_level("Pueblo en Ruinas", {"sun_color": "ffa884", "sun_energy": 0.95, "ambient_color": "8078ac", "ambient_energy": 0.72, "fog_color": "c08878", "background": "3a2c40"})
	var t := group("Terrain", root_node)
	block(t, "Ground", Vector3(75, 2, 51), Vector3(1.5, -1, -7.5), "ash", true)
	# What is left of the road: slabs with holes between them.
	var x := -12.6
	while x < 18.6:
		var wide := rng.randf_range(1.0, 2.4)
		var deep := rng.randf_range(1.3, 2.2)
		if rng.randf() < 0.82:
			block(t, "Path", Vector3(wide, 0.1, deep), Vector3(x + wide * 0.5, 0.002 + rng.randf() * 0.012, ROAD_Z + rng.randf_range(-0.3, 0.3)), "cobble")
		x += wide + rng.randf_range(0.0, 0.35)
	block(t, "Path", Vector3(4.2, 0.1, 3.4), Vector3(2.8, 0.004, -1.9), "cobble")
	wreck("Wreck1", Vector3(-9.6, 0, -5.2), Vector3(5.0, 2.8, 3.6), true)
	wreck("Wreck2", Vector3(-3.4, 0, -5.4), Vector3(4.4, 2.6, 3.4), false)
	wreck("Wreck3", Vector3(9.2, 0, -5.3), Vector3(4.8, 2.9, 3.6), true)
	wreck("Wreck4", Vector3(15.4, 0, -5.2), Vector3(4.6, 2.6, 3.4), false)
	last_house(Vector3(3.0, 0, -5.4))
	broken_well(Vector3(-1.4, 0, 3.6))
	broken_gate(Vector3(-13.4, 0, -0.45))
	portal("Este", Vector3(17.6, 0, -0.45), "aldea", "Oeste")
	var props := group("Props", root_node)
	lamp(props, Vector3(5.6, 0, -0.9))
	lamp(props, Vector3(14.4, 0, 2.6))
	for at: Vector3 in [Vector3(-6.6, 0, -0.9), Vector3(10.6, 0, 2.6)]:
		fallen_lamp(props, at)
	broken_cart(props, Vector3(8.0, 0, 3.9))
	for at: Vector3 in [Vector3(-9.4, 0, 3.8), Vector3(1.8, 0, 2.9), Vector3(12.2, 0, -1.6)]:
		var c := abstract_group("AbstractCrate", props, at, "abstract_crate", "Caja", Vector3(0, 0.45, 0), Vector3(0.9, 0.9, 0.9))
		block(c, "Mesh", Vector3.ONE * 0.9, Vector3(0, 0.45, 0), "crate", true)
	for i in 6:
		var post := -8.6 + i * 1.25
		if i != 2:
			block(props, "FencePost", Vector3(0.16, rng.randf_range(0.4, 0.95), 0.16), Vector3(post, 0.35, 5.6), "charred", false, Vector3(0, 0, rng.randf_range(-14, 14)))
	for at: Vector3 in [Vector3(-11.8, 0, 5.4), Vector3(4.6, 0, 5.6), Vector3(16.6, 0, 5.2)]:
		rubble(props, at, 9, 1.0)
	for at: Vector3 in [Vector3(-7.8, 0, 2.6), Vector3(11.8, 0, 5.4)]:
		fire(props, at, 0.8)
	burnt_trees()
	var embers := particles("Embers", root_node, Vector3(1.5, 2.0, -1.0), 90, 6.0, Color("ff9a4a"), 0.05, true)
	var m := embers.process_material as ParticleProcessMaterial
	m.emission_box_extents = Vector3(16, 2.0, 7)
	m.direction = Vector3(0.5, 1, 0)
	m.spread = 40.0
	m.initial_velocity_min = 0.15
	m.initial_velocity_max = 0.55
	town_limits()
	place_things({
		"relics": [["stick", Vector3(12.8, 0, 1.6)], ["stone", Vector3(-4.6, 0, 2.2)], ["board", Vector3(-10.6, 0, 1.8)]],
		"enemies": [["slime_lava", Vector3(6.6, 0.05, 2.4)], ["guardian", Vector3(-4.8, 0.05, -1.8)], ["plant_fire", Vector3(9.6, 0.05, -2.2)], ["golem_ember", Vector3(-10.4, 0.05, 3.0)], ["slime_lava", Vector3(-3.4, 0.05, 4.8)]],
	})
	save_scene(root_node, "res://scenes/levels/ruinas.tscn")


## Walls bitten off at uneven heights, the roof fallen in and the chimney still up.
func wreck(id: String, at: Vector3, size: Vector3, burning: bool) -> void:
	var w := group(id, root_node, at)
	var half := size * 0.5
	block(w, "Floor", Vector3(size.x, 0.14, size.z), Vector3(0, 0.07, 0), "soot")
	block(w, "Base", Vector3(size.x + 0.2, 0.5, 0.3), Vector3(0, 0.25, -half.z), "rubble")
	for side in [-1.0, 1.0]:
		block(w, "Base", Vector3(0.3, 0.5, size.z), Vector3(side * half.x, 0.25, 0), "rubble")
		block(w, "Base", Vector3(size.x * 0.3, 0.5, 0.3), Vector3(side * size.x * 0.35, 0.25, half.z), "rubble")
	var pieces := 9
	for i in pieces:
		var wide := size.x / pieces
		var high := rng.randf_range(1.0, size.y) if i % 4 != 1 else rng.randf_range(0.5, 1.2)
		block(w, "Wall", Vector3(wide, high, 0.24), Vector3(-half.x + wide * (i + 0.5), high * 0.5, -half.z), "plaster_burnt")
	for side in [-1.0, 1.0]:
		for i in 5:
			var deep := size.z / 5.0
			var high: float = lerpf(size.y * 0.85, 0.5, i / 4.0) * rng.randf_range(0.65, 1.05)
			block(w, "Wall", Vector3(0.24, high, deep), Vector3(side * half.x, high * 0.5, -half.z + deep * (i + 0.5)), "plaster_burnt")
		block(w, "Corner", Vector3(0.26, size.y + 0.2, 0.26), Vector3(side * half.x, size.y * 0.5, -half.z), "charred", false, Vector3(0, 0, rng.randf_range(-3, 3)))
		var stump := rng.randf_range(0.8, 1.9)
		block(w, "Corner", Vector3(0.24, stump, 0.24), Vector3(side * half.x, stump * 0.5, half.z), "charred", false, Vector3(rng.randf_range(-6, 6), 0, rng.randf_range(-6, 6)))
	var way := 1.0 if rng.randf() < 0.5 else -1.0
	block(w, "Roof", Vector3(size.x * 0.52, 0.18, size.z * 0.72), Vector3(way * size.x * 0.2, 0.95, -0.3), "roof_burnt", false, Vector3(38, 0, way * 14))
	for i in 5:
		block(w, "Beam", Vector3(0.17, rng.randf_range(1.8, 3.0), 0.17), Vector3(rng.randf_range(-half.x, half.x) * 0.75, rng.randf_range(0.5, 1.1), rng.randf_range(-0.7, 0.9)), "charred", false, Vector3(rng.randf_range(-65, 65), 0, rng.randf_range(30, 75) * (1.0 if i % 2 == 0 else -1.0)))
	block(w, "Chimney", Vector3(0.75, size.y + 1.0, 0.7), Vector3(-way * size.x * 0.3, (size.y + 1.0) * 0.5, -half.z + 0.5), "rubble")
	rubble(w, Vector3(way * -0.6, 0, half.z - 0.2), 12, half.x * 0.7, false)
	if burning:
		fire(w, Vector3(-way * 0.5, 0.1, 0.5), 1.3)
	else:
		smoke(w, Vector3(0, 0.6, 0))
	collider(w, Vector3(size.x + 0.3, 4, size.z + 0.3), Vector3(0, 2, 0))
	blocked.append(Rect2(at.x - half.x - 0.3, at.z - half.z, size.x + 0.6, size.z + 0.8))


## Scorched but standing, and the only one that can still be entered.
func last_house(at: Vector3) -> void:
	build_house("House1", at, Vector3(4.8, 2.8, 3.6), "roof_burnt")
	var h := root_node.get_node("House1")
	var swaps := {"plaster": "plaster_burnt", "wood_dark": "charred", "stone_wall": "rubble", "wood": "wood_burnt"}
	for mesh: MeshInstance3D in h.find_children("*", "MeshInstance3D", true, false):
		var id: String = mesh.mesh.surface_get_material(0).resource_path.get_file().get_basename()
		if swaps.has(id):
			mesh.material_override = mats[swaps[id]]
		if id.begins_with("tuft"):
			mesh.free()
	var windows := h.find_children("Window*", "MeshInstance3D", true, false)
	for i in windows.size():
		var spot: Vector3 = windows[i].position
		if i == 0:
			windows[i].material_override = mats["soot"]
			for tilt in [-24.0, 18.0]:
				block(h, "Plank", Vector3(1.35, 0.17, 0.07), spot + Vector3(0, tilt * 0.008, 0.07), "wood_burnt", false, Vector3(0, 0, tilt))
	(h.find_children("Glow*", "OmniLight3D", true, false)[0] as Node).free()
	# A bite out of the roof, with the rafters showing.
	block(h, "Hole", Vector3(1.5, 0.08, 1.1), Vector3(-1.1, 3.78, 1.02), "soot", false, Vector3(37.3, 0, 0))
	for i in 3:
		block(h, "Rafter", Vector3(0.12, 0.1, 1.3), Vector3(-1.6 + i * 0.5, 3.83, 1.03), "charred", false, Vector3(37.3, 0, 0))
	rubble(h, Vector3(-2.1, 0, 2.3), 7, 0.5)


func rubble(parent: Node, at: Vector3, count: int, reach: float, solid := true) -> void:
	for i in count:
		var size := rng.randf_range(0.14, 0.46)
		var spot := at + Vector3(rng.randf_range(-reach, reach), size * 0.35, rng.randf_range(-0.45, 0.45))
		block(parent, "Rubble", Vector3(size * 1.3, size, size), spot, ["rubble", "rubble", "plaster_burnt", "charred"][rng.randi() % 4], false, Vector3(rng.randf_range(-25, 25), rng.randf_range(0, 90), rng.randf_range(-25, 25)))
	if solid:
		collider(parent, Vector3(reach * 1.7, 1.2, 0.7), at + Vector3(0, 0.6, 0))


func fire(parent: Node, at: Vector3, size: float) -> void:
	var f := group("Fire", parent, at)
	for i in 3:
		block(f, "Log", Vector3(0.7, 0.13, 0.13) * size, Vector3(0, 0.08, 0), "charred", false, Vector3(0, i * 60.0, 6))
	block(f, "Coals", Vector3(0.4, 0.08, 0.36) * size, Vector3(0, 0.08, 0), "ember")
	var flames := particles("Flames", f, Vector3(0, 0.12, 0), 34, 0.75, Color("ff8a2c"), 0.15 * size, true)
	var m := flames.process_material as ParticleProcessMaterial
	m.emission_box_extents = Vector3(0.2, 0.03, 0.12) * size
	m.direction = Vector3.UP
	m.spread = 9.0
	m.initial_velocity_min = 0.6 * size
	m.initial_velocity_max = 1.35 * size
	m.scale_min = 0.5
	m.scale_max = 1.3
	smoke(f, Vector3(0, 0.9 * size, 0))
	omni(f, Vector3(0, 0.6, 0.3), Color("ff7a30"), 2.0 * size, 4.6 * size)


func broken_well(at: Vector3) -> void:
	var w := group("DryWell", root_node, at)
	for entry: Array in [[Vector3(1.7, 0.75, 0.3), Vector3(0, 0.38, -0.7)], [Vector3(0.3, 0.6, 1.1), Vector3(-0.7, 0.3, 0)], [Vector3(0.3, 0.3, 1.1), Vector3(0.7, 0.15, 0)], [Vector3(0.7, 0.45, 0.3), Vector3(-0.5, 0.22, 0.7)]]:
		block(w, "Stone", entry[0], entry[1], "rubble")
	block(w, "Dry", Vector3(1.1, 0.06, 1.1), Vector3(0, 0.05, 0), "soot")
	block(w, "Post", Vector3(0.14, 1.7, 0.14), Vector3(-0.72, 0.85, 0), "charred", false, Vector3(0, 0, 7))
	block(w, "Post", Vector3(0.14, 0.7, 0.14), Vector3(0.72, 0.35, 0), "charred", false, Vector3(0, 0, -12))
	block(w, "Roof", Vector3(1.8, 0.1, 0.95), Vector3(1.0, 0.3, 0.75), "roof_burnt", false, Vector3(16, 24, 12))
	collider(w, Vector3(1.7, 2, 1.7), Vector3(0, 1, 0))


## The gate to the west does not lead anywhere any more.
func broken_gate(at: Vector3) -> void:
	var g := group("BrokenGate", root_node, at)
	block(g, "Pillar", Vector3(0.36, 2.3, 0.42), Vector3(-0.95, 1.15, 0), "rubble", true)
	block(g, "Pillar", Vector3(0.36, 1.1, 0.42), Vector3(0.95, 0.55, 0), "rubble", true)
	block(g, "Lintel", Vector3(2.3, 0.34, 0.5), Vector3(0.35, 0.75, 0.25), "rubble", false, Vector3(0, 14, -34))
	rubble(g, Vector3(0.2, 0, 0.2), 8, 0.9)


func fallen_lamp(parent: Node, at: Vector3) -> void:
	var l := group("FallenLamp", parent, at)
	block(l, "Foot", Vector3(0.36, 0.2, 0.36), Vector3(0, 0.1, 0), "rubble")
	block(l, "Pole", Vector3(0.1, 0.6, 0.1), Vector3(0, 0.45, 0), "iron", false, Vector3(0, 0, -18))
	block(l, "Pole", Vector3(1.5, 0.1, 0.1), Vector3(1.0, 0.07, 0.15), "iron", false, Vector3(0, -9, 0))
	block(l, "Glass", Vector3(0.3, 0.22, 0.24), Vector3(1.85, 0.12, 0.28), "soot", false, Vector3(0, -9, 0))
	collider(l, Vector3(0.36, 1.2, 0.36), Vector3(0, 0.6, 0))


func broken_cart(parent: Node, at: Vector3) -> void:
	var c := group("Cart", parent, at)
	block(c, "Bed", Vector3(1.9, 0.12, 1.0), Vector3(0, 0.42, 0), "wood_burnt", false, Vector3(0, 8, 17))
	for z in [-0.5, 0.5]:
		block(c, "Side", Vector3(1.8, 0.3, 0.08), Vector3(0, 0.62, z), "wood_burnt", false, Vector3(0, 8, 17))
	for entry: Array in [[Vector3(0.75, 0.42, 0.62), 0.0], [Vector3(-1.4, 0.07, 0.5), 90.0]]:
		var wheel := CylinderMesh.new()
		wheel.top_radius = 0.42
		wheel.bottom_radius = 0.42
		wheel.height = 0.1
		wheel.radial_segments = 10
		wheel.material = mats["charred"]
		var n := MeshInstance3D.new()
		n.name = "Wheel"
		n.mesh = wheel
		n.position = entry[0]
		n.rotation_degrees.x = 90.0 - entry[1]
		c.add_child(n, true)
	collider(c, Vector3(1.9, 1.4, 1.0), Vector3(0, 0.7, 0))


func burnt_trees() -> void:
	var trees := group("Trees", root_node)
	for spot: Vector3 in [Vector3(-12.8, 0, -5.8), Vector3(-6.4, 0, -6.6), Vector3(6.2, 0, -6.4), Vector3(12.3, 0, -6.8), Vector3(18.4, 0, -5.4), Vector3(-13.6, 0, 3.4), Vector3(6.4, 0, 6.6), Vector3(19.4, 0, 6.8)]:
		billboard(trees, "tree_dead_%d" % rng.randi_range(1, 2), spot, rng.randf() < 0.5)
		collider(trees, Vector3(0.5, 3, 0.4), spot + Vector3(0, 1.5, 0))
	for row in 4:
		var x := -22.0 + row * 0.9
		while x < 27.0:
			billboard(trees, "tree_dead_%d" % rng.randi_range(1, 2), Vector3(x, 0, -9.6 - row * 2.2 + rng.randf_range(-0.6, 0.6)), rng.randf() < 0.5, rng.randf_range(1.0, 1.3))
			x += rng.randf_range(1.9, 3.2)


const LAKE := Vector3(1.5, 0, -3.9)
const LAKE_HALF := Vector2(8.9, 4.75)
const LAKE_STEP := 0.5
const PIER := Rect2(1.7, -3.4, 1.6, 4.6)
const PIER_END := Rect2(0.9, -5.0, 3.2, 1.6)


## A quiet place to fish: no enemies, a round shore of sand, a pier and a boat.
func build_lago() -> void:
	start_level("Lago Sereno", {"sun_color": "ffe0b4", "sun_energy": 1.45, "ambient_color": "8ea2e0", "ambient_energy": 0.62, "fog_color": "ffe2c4", "background": "566a90"})
	lake_shore()
	lake_water()
	build_pier()
	rowboat(Vector3(5.6, -0.4, -1.5))
	build_house("House1", Vector3(-11.3, 0, -5.2), Vector3(4.4, 2.7, 3.4), "roof_blue")
	var t: Node3D = root_node.get_node("Terrain")
	for slab: Rect2 in [Rect2(-14.4, 2.6, 17.9, 1.7), Rect2(-12.0, -2.9, 1.5, 5.5), Rect2(1.7, 1.2, 1.6, 1.4)]:
		block(t, "Path", Vector3(slab.size.x, 0.1, slab.size.y), Vector3(slab.get_center().x, 0.003, slab.get_center().y), "cobble")
		blocked.append(slab)
	portal("Oeste", Vector3(-13.6, 0, 2.2), "aldea", "Lago")
	var props := group("Props", root_node)
	for at: Vector3 in [Vector3(-9.4, 0, 1.9), Vector3(0.9, 0, 2.1), Vector3(12.6, 0, 1.4)]:
		lamp(props, at)
		blocked.append(Rect2(at.x - 0.3, at.z - 0.3, 0.6, 0.6))
	for at: Vector3 in [Vector3(4.2, 0, 1.9), Vector3(-8.5, 0, -3.4)]:
		billboard(props, "barrel", at)
		collider(props, Vector3(0.8, 1.6, 0.5), at + Vector3(0, 0.8, 0))
	town_trees({
		"trees": ["tree_green", "tree_green", "tree_gold"],
		"groves": [Vector3(-14.4, 0, -2.4), Vector3(-8.0, 0, -7.6), Vector3(11.4, 0, -7.2), Vector3(14.0, 0, -4.6), Vector3(17.4, 0, -6.4), Vector3(17.6, 0, 0.6)],
		"bushes": [Vector3(-10.8, 0, 6.0), Vector3(-4.0, 0, 6.3), Vector3(7.4, 0, 5.4), Vector3(13.4, 0, 4.6), Vector3(17.6, 0, 5.6)],
	}, [] as Array[float])
	town_tufts({"tufts": 170}, [] as Array[float])
	town_limits()
	place_things({"relics": [["board", Vector3(-6.4, 0, 3.4)], ["stick", Vector3(9.6, 0, 3.0)]]})
	save_scene(root_node, "res://scenes/levels/lago.tscn")


## Half of the width of the water at each step from north to south, with a small wobble so it is no perfect oval.
func lake_width(row: int) -> float:
	var z := (row + 0.5) * LAKE_STEP - LAKE_HALF.y + 0.25
	if absf(z) > LAKE_HALF.y - 0.2:
		return 0.0
	return snappedf(LAKE_HALF.x * sqrt(1.0 - pow(z / LAKE_HALF.y, 2)) + sin(row * 1.7) * 0.22, 1.0 / 12.0)


func lake_rows() -> int:
	return int((LAKE_HALF.y * 2.0 - 0.5) / LAKE_STEP)


func row_z(row: int) -> float:
	return LAKE.z + (row + 0.5) * LAKE_STEP - LAKE_HALF.y + 0.25


func lake_shore() -> void:
	var t := group("Terrain", root_node)
	var north := row_z(-1) - LAKE_STEP * 0.5
	var south := row_z(lake_rows()) + LAKE_STEP * 0.5
	block(t, "Ground", Vector3(75, 2, north + 33.0), Vector3(1.5, -1, (north - 33.0) * 0.5), "grass", true)
	block(t, "Ground", Vector3(75, 2, 18.0 - south), Vector3(1.5, -1, (18.0 + south) * 0.5), "grass", true)
	block(t, "Bed", Vector3(20, 0.2, 11), LAKE + Vector3(0, -1.6, 0), "sand")
	for row in range(-1, lake_rows() + 1):
		var wide := lake_width(row)
		var sand := maxf(wide, maxf(lake_width(row - 1), lake_width(row + 1))) + 0.5
		var z := row_z(row)
		for side: float in [-1.0, 1.0]:
			var edge := 37.5
			block(t, "Ground", Vector3(edge - sand, 2, LAKE_STEP), Vector3(LAKE.x + side * (edge + sand) * 0.5, -1, z), "grass", true)
			block(t, "Sand", Vector3(sand - wide, 2, LAKE_STEP), Vector3(LAKE.x + side * (sand + wide) * 0.5, -1, z), "sand", true)
		blocked.append(Rect2(LAKE.x - sand, z - LAKE_STEP * 0.5, sand * 2.0, LAKE_STEP))


func lake_water() -> void:
	var size := LAKE_HALF * 2.0
	var lake := abstract_group("Lake", root_node, LAKE, "abstract_water", "Agua del lago", Vector3.ZERO, Vector3(size.x, 2.0, size.y))
	lake.set("half", LAKE_HALF)
	lake.set("wave_reach", 20.0)
	var plane := PlaneMesh.new()
	plane.size = size + Vector2(0.6, 0.2)
	plane.material = mats["water"]
	var surface := MeshInstance3D.new()
	surface.name = "Surface"
	surface.mesh = plane
	surface.position.y = -0.42
	lake.add_child(surface)
	block(lake, "Ice", Vector3(plane.size.x, 0.5, plane.size.y), Vector3(0, -0.28, 0), "ice")
	collider(lake, Vector3(plane.size.x, 0.5, plane.size.y), Vector3(0, -0.27, 0))
	var body: StaticBody3D = lake.get_node("Body")
	body.name = "IceBody"
	body.set_meta("slippery", true)
	(body.get_node("Shape") as CollisionShape3D).disabled = true
	steam(lake, Vector3(0, -0.7, 0), Vector3(7.5, 0.1, 3.6), 500, 0.17)
	# The water itself is the wall that keeps walkers out, open where the pier goes.
	var barriers := group("Barriers", lake)
	for row in lake_rows():
		var wide := lake_width(row)
		var z := row_z(row)
		var spans: Array[Vector2] = [Vector2(LAKE.x - wide, LAKE.x + wide)]
		for deck: Rect2 in [PIER, PIER_END]:
			if z > deck.position.y and z < deck.end.y:
				spans = [Vector2(LAKE.x - wide, deck.position.x), Vector2(deck.end.x, LAKE.x + wide)]
		for span: Vector2 in spans:
			if span.y - span.x > 0.05:
				collider(barriers, Vector3(span.y - span.x, 3, LAKE_STEP), Vector3((span.x + span.y) * 0.5, 0.8, z) - LAKE)
	for wall in barriers.get_children():
		wall.collision_layer = 4
	var pads := group("LilyPads", root_node)
	for at: Vector3 in [Vector3(-4.6, 0, -1.9), Vector3(-3.9, 0, -1.4), Vector3(-5.2, 0, -2.6), Vector3(7.6, 0, -5.4), Vector3(8.3, 0, -4.8), Vector3(-1.8, 0, -7.2), Vector3(-1.1, 0, -7.4)]:
		var wide := rng.randf_range(0.42, 0.66)
		block(pads, "Pad", Vector3(wide, 0.03, wide * 0.8), at + Vector3(0, -0.39, 0), "leaf")
		block(pads, "Pad", Vector3(wide * 0.7, 0.03, wide * 1.05), at + Vector3(0, -0.388, 0), "leaf")
	var reeds := group("Reeds", root_node)
	for row in lake_rows():
		for side in [-1.0, 1.0]:
			if rng.randf() < 0.6:
				billboard(reeds, "tuft_%d" % rng.randi_range(1, 3), Vector3(LAKE.x + side * (lake_width(row) + 0.12), 0, row_z(row)), rng.randf() < 0.5, rng.randf_range(1.1, 1.5))


func build_pier(lit := true) -> void:
	var p := group("Pier", root_node)
	for deck: Rect2 in [PIER, PIER_END]:
		var middle := Vector3(deck.get_center().x, 0, deck.get_center().y)
		block(p, "Deck", Vector3(deck.size.x, 0.16, deck.size.y), middle + Vector3(0, 0.03, 0), "wood", true)
		for x in [deck.position.x + 0.1, deck.end.x - 0.1]:
			block(p, "Beam", Vector3(0.14, 0.18, deck.size.y), Vector3(x, -0.12, middle.z), "wood_dark")
	for x in [PIER.position.x, PIER.end.x]:
		for z in [-0.4, -2.2]:
			block(p, "Post", Vector3(0.2, 1.7, 0.2), Vector3(x, -0.45, z), "wood_dark")
	for x in [PIER_END.position.x, PIER_END.end.x]:
		for z in [PIER_END.position.y, PIER_END.end.y]:
			block(p, "Post", Vector3(0.2, 2.1, 0.2), Vector3(x, -0.35, z), "wood_dark")
	if not lit:
		return
	var light := Vector3(PIER_END.position.x, 0.8, PIER_END.position.y)
	block(p, "Lantern", Vector3(0.24, 0.28, 0.24), light, "lamp")
	block(p, "LanternTop", Vector3(0.32, 0.08, 0.32), light + Vector3(0, 0.18, 0), "iron")
	omni(p, light + Vector3(0, 0.1, 0.3), Color("ffc070"), 1.3, 4.0)


func rowboat(at: Vector3) -> void:
	var b := abstract_group("Boat", root_node, at, "abstract_boat", "Bote", Vector3(0, 0.4, 0), Vector3(3.6, 1.0, 1.4))
	b.rotation_degrees.y = 14.0
	block(b, "Bottom", Vector3(1.9, 0.08, 0.8), Vector3(0, 0.04, 0), "wood_dark")
	for z in [-0.42, 0.42]:
		block(b, "Side", Vector3(2.0, 0.36, 0.08), Vector3(0, 0.2, z), "wood")
	for side in [-1.0, 1.0]:
		block(b, "Bow", Vector3(0.62, 0.38, 0.08), Vector3(side * 1.18, 0.23, 0.21), "wood", false, Vector3(0, side * 42.0, 0))
		block(b, "Bow", Vector3(0.62, 0.38, 0.08), Vector3(side * 1.18, 0.23, -0.21), "wood", false, Vector3(0, side * -42.0, 0))
	for x in [-0.45, 0.5]:
		block(b, "Seat", Vector3(0.26, 0.06, 0.8), Vector3(x, 0.28, 0), "wood")
	block(b, "Oar", Vector3(1.7, 0.06, 0.08), Vector3(0.1, 0.42, 0.3), "wood_dark", false, Vector3(0, -12, 5))


## The yard of the first scene: grass, the house, a fence all around and room to play.
func build_patio() -> void:
	start_level("El patio de casa", {"sun_color": "ffc98a", "sun_energy": 1.6, "ambient_color": "a898d0", "ambient_energy": 0.62, "fog_color": "ffd8a0", "background": "6a5878",
		"camera_minimum": Vector2(-4.0, 0.0), "camera_maximum": Vector2(4.0, 3.2)})
	var t := group("Terrain", root_node)
	block(t, "Ground", Vector3(75, 2, 51), Vector3(1.5, -1, -7.5), "grass", true)
	block(t, "Path", Vector3(1.5, 0.1, 1.7), Vector3(-4.4, 0.003, -2.2), "cobble")
	blocked.append(Rect2(YARD_PATH.x, YARD_PATH.y, 1.5, 1.7))
	build_house("House1", Vector3(-4.4, 0, -5.0), Vector3(5.0, 2.8, 3.6), "roof_red")
	var props := group("Props", root_node)
	yard_fence(props, Vector3(-8.3, 0, -2.9), Vector3(-8.3, 0, 6.2))
	yard_fence(props, Vector3(8.3, 0, -2.9), Vector3(8.3, 0, 6.2))
	yard_fence(props, Vector3(-0.8, 0, -2.9), Vector3(8.3, 0, -2.9))
	clothes_line(props, Vector3(1.6, 0, -4.4))
	for at: Vector3 in [Vector3(-7.4, 0, -2.4), Vector3(-1.2, 0, -3.6)]:
		billboard(props, "barrel", at)
		collider(props, Vector3(0.8, 1.6, 0.5), at + Vector3(0, 0.8, 0))
		blocked.append(Rect2(at.x - 0.5, at.z - 0.4, 1.0, 0.8))
	block(props, "Crate", Vector3.ONE * 0.8, Vector3(7.3, 0.4, -2.2), "crate", true, Vector3(0, 8, 0))
	blocked.append(Rect2(6.8, -2.7, 1.0, 1.0))
	town_trees({
		"trees": ["tree_green", "tree_gold", "tree_green"],
		"groves": [Vector3(6.2, 0, -5.6), Vector3(-10.4, 0, -3.6), Vector3(10.6, 0, -2.8), Vector3(-11.6, 0, 2.6), Vector3(11.4, 0, 3.0)],
		"bushes": [Vector3(3.8, 0, -3.8), Vector3(-9.8, 0, 5.4), Vector3(9.8, 0, 5.6)],
	}, [] as Array[float])
	town_tufts({"tufts": 190}, [] as Array[float])
	var l := group("Limits", root_node)
	collider(l, Vector3(1, 8, 20), Vector3(-8.6, 3, 0))
	collider(l, Vector3(1, 8, 20), Vector3(8.6, 3, 0))
	collider(l, Vector3(40, 8, 1), Vector3(0, 3, 5.4))
	collider(l, Vector3(40, 8, 1), Vector3(0, 3, -2.9))
	save_scene(root_node, "res://scenes/levels/patio.tscn")


## The lake again, years before: no village around it, only woods and an evening sun.
func build_orilla() -> void:
	start_level("La orilla", {"sun_color": "ffa868", "sun_energy": 1.7, "ambient_color": "a08cd0", "ambient_energy": 0.6, "fog_color": "ffc08c", "background": "6a4e74",
		"camera_minimum": Vector2(-6.0, -9.5), "camera_maximum": Vector2(9.0, 3.5)})
	lake_shore()
	lake_water()
	build_pier(false)
	town_trees({
		"trees": ["tree_gold", "tree_green", "tree_gold"],
		"groves": [Vector3(-9.6, 0, -6.6), Vector3(-13.0, 0, -3.0), Vector3(11.4, 0, -7.2), Vector3(14.0, 0, -4.6), Vector3(17.4, 0, -6.4)],
		"bushes": [Vector3(-10.8, 0, 0.6), Vector3(12.8, 0, -1.0)],
	}, [] as Array[float])
	town_tufts({"tufts": 170}, [] as Array[float])
	town_limits()
	save_scene(root_node, "res://scenes/levels/orilla.tscn")


const POND := Rect2(-13.0, -5.0, 6.0, 4.6)
## The big lake at the end of the run: from its shore to where nobody gets.
const WATERS := Rect2(34.0, -9.0, 156.0, 22.0)


## A pond with an owner, a path full of things to go around and a lake that cuts the way.
func build_coto() -> void:
	start_level("El coto privado", {"sun_color": "ffd49a", "sun_energy": 1.65, "ambient_color": "9aa4dc", "ambient_energy": 0.6, "fog_color": "ffe0b0", "background": "5c6a90",
		"camera_minimum": Vector2(-10.5, -3.0), "camera_maximum": Vector2(172.0, 2.6)})
	var t := group("Terrain", root_node)
	for piece: Rect2 in [Rect2(-40, -33, 27, 51), Rect2(POND.position.x, -33, POND.size.x, 33 + POND.position.y), Rect2(POND.position.x, POND.end.y, POND.size.x, 18 - POND.end.y),
			Rect2(POND.end.x, -33, WATERS.position.x - POND.end.x, 51), Rect2(WATERS.position.x, -33, WATERS.size.x, 33 + WATERS.position.y)]:
		block(t, "Ground", Vector3(piece.size.x, 2, piece.size.y), Vector3(piece.get_center().x, -1, piece.get_center().y), "grass", true)
	for water: Rect2 in [POND, WATERS]:
		block(t, "Bed", Vector3(water.size.x, 0.2, water.size.y), Vector3(water.get_center().x, -1.9, water.get_center().y), "sand")
		blocked.append(water)
	block(t, "Sand", Vector3(1.6, 0.1, 13), Vector3(WATERS.position.x - 0.8, -0.03, 1.5), "sand")
	block(t, "Sand", Vector3(WATERS.size.x, 0.1, 0.7), Vector3(WATERS.get_center().x, -0.03, WATERS.position.y - 0.35), "sand")
	for i in Trespass.LANE.size() - 1:
		var from: Vector2 = Trespass.LANE[i]
		var to: Vector2 = Trespass.LANE[i + 1]
		var steps := ceili(from.distance_to(to) / 0.9)
		for step in steps:
			var at := from.lerp(to, float(step) / steps)
			block(t, "Path", Vector3(0.95, 0.08, 1.0), Vector3(at.x, 0.0, at.y + rng.randf_range(-0.1, 0.1)), "cobble")
			blocked.append(Rect2(at.x - 0.5, at.y - 0.5, 1.0, 1.0))
	still_water("Pond", POND, "Estanque")
	still_water("Lake", WATERS, "Lago")
	pond_edge()
	coto_obstacles()
	town_trees({
		"trees": ["tree_green", "tree_green", "tree_gold"], "span": Vector2(-24.0, 186.0), "back": -10.6,
		"groves": [Vector3(-15.0, 0, -6.4), Vector3(-5.2, 0, -7.0), Vector3(1.2, 0, -5.6), Vector3(5.6, 0, -7.2), Vector3(11.0, 0, -5.4), Vector3(17.6, 0, -6.2), Vector3(23.4, 0, -5.6), Vector3(29.4, 0, -6.6)],
		"bushes": [Vector3(-3.4, 0, -4.8), Vector3(4.6, 0, 5.4), Vector3(11.2, 0, 5.2), Vector3(17.2, 0, 4.8), Vector3(23.0, 0, 5.0), Vector3(29.6, 0, 4.6), Vector3(30.8, 0, -3.4)],
	}, [] as Array[float])
	town_tufts({"tufts": 260, "meadow": Vector2(-18.0, 33.0)}, [] as Array[float])
	var reeds := group("Reeds", root_node)
	for i in 100:
		billboard(reeds, "tuft_%d" % rng.randi_range(1, 3), Vector3(WATERS.position.x + rng.randf_range(0.0, 140.0), 0, WATERS.position.y - 0.12), rng.randf() < 0.5, rng.randf_range(1.1, 1.5))
	var l := group("Limits", root_node)
	collider(l, Vector3(1, 8, 24), Vector3(-6.9, 3, 0))
	collider(l, Vector3(200, 8, 1), Vector3(90, 3, 5.0))
	collider(l, Vector3(200, 8, 1), Vector3(90, 3, -4.4))
	save_scene(root_node, "res://scenes/levels/coto.tscn")


## The other shore, at the end of the day. The apple tree is put there by the scene, because it changes.
func build_manzano() -> void:
	start_level("La otra orilla", {"sun_color": "ff9e5c", "sun_energy": 1.7, "ambient_color": "a486cc", "ambient_energy": 0.62, "fog_color": "ffb27c", "background": "6c4a72",
		"camera_minimum": Vector2(-3.0, -4.0), "camera_maximum": Vector2(14.0, 2.6)})
	var water := Rect2(-60, -9, 60, 24)
	var t := group("Terrain", root_node)
	block(t, "Ground", Vector3(60, 2, 51), Vector3(30, -1, -7.5), "grass", true)
	block(t, "Ground", Vector3(60, 2, 24), Vector3(-30, -1, -21), "grass", true)
	block(t, "Bed", Vector3(60, 0.2, 24), Vector3(-30, -1.9, 3), "sand")
	for row in 40:
		var wide := 1.5 + sin(row * 0.7) * 0.3
		block(t, "Sand", Vector3(snappedf(wide, 1.0 / 12.0), 0.1, 0.6), Vector3(wide * 0.5, -0.03, -8.7 + row * 0.6), "sand")
	blocked.append(water)
	blocked.append(Rect2(0, -9, 1.6, 24))
	blocked.append(Rect2(Lesson.TREE.x - 0.5, Lesson.TREE.z - 0.4, 1.0, 0.8))
	still_water("Lake", water, "Lago")
	block(t, "Log", Vector3(1.9, 0.42, 0.46), Vector3(3.0, 0.2, -3.0), "wood_dark", true, Vector3(0, 12, 0))
	town_trees({
		"trees": ["tree_gold", "tree_green", "tree_gold"], "span": Vector2(-34.0, 32.0), "back": -10.4,
		"groves": [Vector3(3.4, 0, -6.6), Vector3(14.6, 0, -5.8), Vector3(16.4, 0, -1.6)],
		"bushes": [Vector3(5.6, 0, -4.9), Vector3(12.6, 0, -3.8), Vector3(12.8, 0, 3.4)],
	}, [] as Array[float])
	town_tufts({"tufts": 190, "meadow": Vector2(0.0, 24.0)}, [] as Array[float])
	var reeds := group("Reeds", root_node)
	for i in 26:
		billboard(reeds, "tuft_%d" % rng.randi_range(1, 3), Vector3(-rng.randf_range(0.0, 26.0), 0, water.position.y - 0.12), rng.randf() < 0.5, rng.randf_range(1.1, 1.5))
	var l := group("Limits", root_node)
	collider(l, Vector3(1, 8, 24), Vector3(12.0, 3, 0))
	collider(l, Vector3(40, 8, 1), Vector3(4, 3, 2.4))
	collider(l, Vector3(40, 8, 1), Vector3(4, 3, -3.2))
	save_scene(root_node, "res://scenes/levels/manzano.tscn")


const FOLD := Rect2(-8.4, 3.0, 8.0, 4.0)
const MEADOW := Rect2(17.0, 2.6, 9.0, 4.4)


## The valley where they live: green as far as one can see, with fields, animals and four houses' worth of neighbours.
func build_valle() -> void:
	start_level("El valle verde", {"sun_color": "fff0c4", "sun_energy": 1.6, "ambient_color": "a4b8dc", "ambient_energy": 0.68, "fog_color": "e8f4d0", "background": "86b4d0",
		"camera_minimum": Vector2(-11.0, -9.5), "camera_maximum": Vector2(23.0, 3.4)})
	var t := group("Terrain", root_node)
	block(t, "Ground", Vector3(120, 2, 60), Vector3(5, -1, -12), "grass", true)
	for hill: Array in [[-19.0, -21.0, 15.0, 4.6], [0.0, -25.0, 20.0, 6.4], [17.0, -22.0, 14.0, 4.8], [34.0, -24.0, 18.0, 6.0], [-36.0, -24.0, 17.0, 6.0]]:
		mound(t, Vector3(hill[0], -0.4, hill[1]), hill[2], hill[3])
	for slab: Rect2 in [Rect2(-13.6, 0.0, 35.0, 1.3), Rect2(-10.7, -3.0, 1.4, 3.0), Rect2(3.4, -3.0, 1.4, 3.0), Rect2(11.9, -3.0, 1.4, 3.0)]:
		block(t, "Path", Vector3(slab.size.x, 0.1, slab.size.y), Vector3(slab.get_center().x, 0.003, slab.get_center().y), "cobble")
		blocked.append(slab)
	build_house("House1", Vector3(-10.0, 0, -5.0), Vector3(5.0, 2.8, 3.6), "roof_red")
	build_house("House2", Vector3(4.1, 0, -5.0), Vector3(4.8, 2.8, 3.6), "roof_blue")
	build_house("House3", Vector3(12.6, 0, -5.0), Vector3(4.8, 2.8, 3.6), "roof_red")
	windmill(Vector3(-3.0, 0, -5.4))
	var props := group("Props", root_node)
	yard_fence(props, Vector3(FOLD.position.x, 0, FOLD.position.y), Vector3(-5.2, 0, FOLD.position.y))
	yard_fence(props, Vector3(-3.4, 0, FOLD.position.y), Vector3(FOLD.end.x, 0, FOLD.position.y))
	yard_fence(props, Vector3(FOLD.position.x, 0, FOLD.position.y), Vector3(FOLD.position.x, 0, FOLD.end.y))
	yard_fence(props, Vector3(FOLD.end.x, 0, FOLD.position.y), Vector3(FOLD.end.x, 0, FOLD.end.y))
	collider(props, Vector3(3.2, 2, 0.2), Vector3(-6.8, 1, FOLD.position.y))
	collider(props, Vector3(3.0, 2, 0.2), Vector3(-1.9, 1, FOLD.position.y))
	for x: float in [FOLD.position.x, FOLD.end.x]:
		collider(props, Vector3(0.2, 2, FOLD.size.y), Vector3(x, 1, FOLD.get_center().y))
	field(Rect2(4.6, 3.1, 6.6, 3.6))
	for at: Vector3 in [Vector3(15.2, 0, -4.2), Vector3(16.0, 0, -3.5), Vector3(-13.6, 0, -3.2)]:
		block(props, "Hay", Vector3(0.95, 0.7, 0.75), at + Vector3(0, 0.35, 0), "paper", true, Vector3(0, rng.randf_range(-14, 14), 0))
		block(props, "HayBand", Vector3(0.12, 0.72, 0.77), at + Vector3(0, 0.355, 0), "clay", false)
		blocked.append(Rect2(at.x - 0.7, at.z - 0.6, 1.4, 1.2))
	for at: Vector3 in [Vector3(7.2, 0, -3.2), Vector3(-6.7, 0, -3.3)]:
		billboard(props, "barrel", at)
		collider(props, Vector3(0.8, 1.6, 0.5), at + Vector3(0, 0.8, 0))
	overlook(Homecoming.OVERLOOK)
	for at: Vector3 in [Vector3(-7.4, 0, -0.5), Vector3(1.9, 0, -0.5), Vector3(10.6, 0, 1.8), Vector3(19.6, 0, -0.6)]:
		lamp(props, at)
		blocked.append(Rect2(at.x - 0.3, at.z - 0.3, 0.6, 0.6))
	town_trees({
		"trees": ["tree_green"], "rows": 1, "back": -13.0, "span": Vector2(-34.0, 46.0),
		"groves": [Vector3(-15.0, 0, -6.4), Vector3(0.4, 0, -7.6), Vector3(8.5, 0, -6.6), Vector3(17.6, 0, -7.0), Vector3(26.4, 0, -5.2), Vector3(-13.6, 0, 4.6)],
		"bushes": [Vector3(-6.0, 0, -5.2), Vector3(1.6, 0, 4.0), Vector3(13.4, 0, 3.6), Vector3(15.6, 0, 5.8), Vector3(18.4, 0, -4.6)],
	}, [] as Array[float])
	town_tufts({"tufts": 420, "meadow": Vector2(-17.0, 29.0)}, [] as Array[float])
	var l := group("Limits", root_node)
	collider(l, Vector3(1, 8, 24), Vector3(-14.6, 3, 0))
	collider(l, Vector3(1, 8, 24), Vector3(26.6, 3, 0))
	collider(l, Vector3(60, 8, 1), Vector3(6, 3, 7.6))
	collider(l, Vector3(60, 8, 1), Vector3(6, 3, -8.0))
	save_scene(root_node, "res://scenes/levels/valle.tscn")


## A round green hill, far away.
func mound(parent: Node, at: Vector3, wide: float, high: float) -> void:
	var ball := SphereMesh.new()
	ball.radius = 1.0
	ball.height = 2.0
	ball.radial_segments = 40
	ball.rings = 20
	# The tiles have hard corners in mind: on a slope that is neither side nor top they would turn black.
	var turf: StandardMaterial3D = mats["grass"].duplicate()
	turf.uv1_triplanar_sharpness = 4.0
	ball.material = turf
	var n := MeshInstance3D.new()
	n.name = "Hill"
	n.mesh = ball
	n.scale = Vector3(wide, high, 8.0)
	n.position = at
	parent.add_child(n, true)


## The sails are turned by the scene.
func windmill(at: Vector3) -> void:
	var w := group("Windmill", root_node, at)
	for i in 4:
		var wide := 2.5 - i * 0.28
		block(w, "Tower", Vector3(wide, 1.15, wide), Vector3(0, 0.57 + i * 1.12, 0), "stone_wall" if i == 0 else "plaster", i == 0)
	block(w, "Cap", Vector3(2.0, 0.24, 2.0), Vector3(0, 4.55, 0), "wood_dark")
	block(w, "Roof", Vector3(1.6, 0.5, 1.6), Vector3(0, 4.9, 0), "roof_red")
	block(w, "RoofTop", Vector3(0.9, 0.4, 0.9), Vector3(0, 5.3, 0), "roof_red")
	quad(w, "Entry", "door", Vector2(28, 42) / TEXELS * 0.9, Vector3(0, 0.8, 1.26))
	quad(w, "Window", "window", Vector2(24, 28) / TEXELS * 0.7, Vector3(0, 2.75, 1.0))
	var sails := group("Sails", w, Vector3(0, 4.1, 1.15))
	block(sails, "Hub", Vector3(0.34, 0.34, 0.4), Vector3.ZERO, "wood_dark")
	for i in 4:
		var arm := group("Arm", sails)
		arm.rotation.z = i * PI * 0.5
		block(arm, "Spar", Vector3(0.1, 2.5, 0.08), Vector3(0, 1.3, 0.05), "wood")
		block(arm, "Cloth", Vector3(0.52, 1.8, 0.03), Vector3(0.3, 1.55, 0.04), "linen")
		for k in 4:
			block(arm, "Slat", Vector3(0.56, 0.05, 0.05), Vector3(0.28, 0.75 + k * 0.53, 0.07), "wood")
	blocked.append(Rect2(at.x - 1.5, at.z - 1.5, 3.0, 3.0))


## Rows of dug earth with green on top: carrots and cabbages.
func field(area: Rect2) -> void:
	var f := group("Field", root_node)
	blocked.append(area.grow(0.2))
	for row in 4:
		var z := area.position.y + 0.5 + row * 0.9
		block(f, "Row", Vector3(area.size.x, 0.16, 0.5), Vector3(area.get_center().x, 0.04, z), "wood_dark")
		var x := area.position.x + 0.35
		while x < area.end.x - 0.2:
			if row % 2 == 0:
				block(f, "Root", Vector3(0.12, 0.12, 0.12), Vector3(x, 0.14, z), "clay")
				for lean: float in [-22.0, 0.0, 22.0]:
					block(f, "Leaf", Vector3(0.05, 0.32, 0.05), Vector3(x + lean * 0.004, 0.32, z), "leaf", false, Vector3(0, 0, -lean))
			else:
				block(f, "Cabbage", Vector3(0.36, 0.2, 0.36), Vector3(x, 0.2, z), "leaf", false, Vector3(0, rng.randf_range(0, 90), 0))
				block(f, "Heart", Vector3(0.2, 0.2, 0.2), Vector3(x, 0.27, z), "paper", false, Vector3(0, rng.randf_range(0, 90), 0))
			x += 0.62 if row % 2 == 0 else 0.78


## A low step of earth with a stump on it, from where the whole valley is seen.
func overlook(at: Vector3) -> void:
	var o := group("Overlook", root_node, at)
	block(o, "Stump", Vector3(0.95, 0.5, 0.8), Vector3(0, 0.25, 0), "wood_dark", true)
	block(o, "Rings", Vector3(0.85, 0.04, 0.7), Vector3(0, 0.51, 0), "wood")
	for i in 5:
		var turn := PI * (0.95 + i * 0.28)
		block(o, "Stone", Vector3(0.5, rng.randf_range(0.5, 1.3), 0.42), Vector3(cos(turn) * 2.0, 0.3, sin(turn) * 1.5), "stone_wall", true, Vector3(0, rng.randf_range(-20, 20), 0))
	blocked.append(Rect2(at.x - 0.7, at.z - 0.6, 1.4, 1.2))


## Water with straight shores that can be frozen as any other.
func still_water(id: String, area: Rect2, title: String) -> void:
	var middle := Vector3(area.get_center().x, 0, area.get_center().y)
	var water := abstract_group(id, root_node, middle, "abstract_water", title, Vector3.ZERO, Vector3(area.size.x, 2.0, area.size.y))
	water.set("half", area.size * 0.5)
	water.set("wave_reach", minf(maxf(area.size.x, area.size.y), 44.0))
	var plane := PlaneMesh.new()
	plane.size = area.size
	plane.material = mats["water"]
	var surface := MeshInstance3D.new()
	surface.name = "Surface"
	surface.mesh = plane
	surface.position.y = -0.42
	water.add_child(surface)
	block(water, "Ice", Vector3(area.size.x, 0.5, area.size.y), Vector3(0, -0.28, 0), "ice")
	collider(water, Vector3(area.size.x, 0.5, area.size.y), Vector3(0, -0.27, 0))
	var body: StaticBody3D = water.get_node("Body")
	body.name = "IceBody"
	body.set_meta("slippery", true)
	(body.get_node("Shape") as CollisionShape3D).disabled = true
	steam(water, Vector3(0, -0.7, 0), Vector3(area.size.x * 0.5, 0.1, area.size.y * 0.5), 60, 0.17)
	var barriers := group("Barriers", water)
	collider(barriers, Vector3(area.size.x, 3, area.size.y), Vector3(0, 0.8, 0))
	barriers.get_child(0).set("collision_layer", 4)


## Stones around the pond, a fence behind it and the sign that nobody listens to.
func pond_edge() -> void:
	var p := group("PondEdge", root_node)
	var corner := POND.position
	for z: float in [corner.y, POND.end.y]:
		for i in 9:
			block(p, "Stone", Vector3(0.62, 0.3, 0.4), Vector3(corner.x + 0.35 + i * 0.66, rng.randf_range(-0.06, 0.0), z), "stone_wall", false, Vector3(0, rng.randf_range(-7, 7), 0))
	for x: float in [corner.x, POND.end.x]:
		for i in 7:
			block(p, "Stone", Vector3(0.4, 0.3, 0.6), Vector3(x, rng.randf_range(-0.06, 0.0), corner.y + 0.35 + i * 0.65), "stone_wall", false, Vector3(0, rng.randf_range(-7, 7), 0))
	yard_fence(p, Vector3(-17.0, 0, -5.9), Vector3(-5.6, 0, -5.9))
	for at: Vector3 in [Vector3(-11.8, 0, -4.1), Vector3(-10.9, 0, -4.4), Vector3(-8.2, 0, -1.2), Vector3(-12.2, 0, -1.4)]:
		block(p, "Pad", Vector3(0.56, 0.03, 0.42), at + Vector3(0, -0.39, 0), "leaf")
		block(p, "Pad", Vector3(0.38, 0.03, 0.56), at + Vector3(0, -0.388, 0), "leaf")
	var s := group("Sign", root_node, Vector3(-5.5, 0, -4.2))
	for x: float in [-0.5, 0.5]:
		block(s, "Post", Vector3(0.12, 1.5, 0.12), Vector3(x, 0.75, -0.05), "wood_dark")
	block(s, "Board", Vector3(1.7, 0.85, 0.1), Vector3(0, 1.3, 0.04), "wood")
	var words := Label3D.new()
	words.name = "Words"
	words.text = "PROHIBIDO\nPESCAR"
	words.font = load("res://art/fonts/Jersey15.ttf")
	words.font_size = 96
	words.outline_size = 0
	words.line_spacing = -22
	words.pixel_size = 0.0038
	words.modulate = Color("4a1f2c")
	words.position = Vector3(0, 1.3, 0.1)
	s.add_child(words)
	blocked.append(Rect2(-6.5, -4.6, 2.0, 0.8))


## Each one leaves a single way through, which is where the path goes.
func coto_obstacles() -> void:
	var o := group("Obstacles", root_node)
	yard_fence(o, Vector3(2.0, 0, -4.4), Vector3(2.0, 0, 1.0))
	yard_fence(o, Vector3(2.0, 0, 3.4), Vector3(2.0, 0, 5.0))
	collider(o, Vector3(0.3, 2, 5.4), Vector3(2.0, 1, -1.7))
	collider(o, Vector3(0.3, 2, 1.6), Vector3(2.0, 1, 4.2))
	for part: Vector2 in [Vector2(-4.4, -2.0), Vector2(0.4, 5.0)]:
		block(o, "Wall", Vector3(0.6, 0.9, part.y - part.x), Vector3(8.0, 0.45, (part.x + part.y) * 0.5), "stone_wall", true)
		block(o, "WallTop", Vector3(0.76, 0.12, part.y - part.x + 0.1), Vector3(8.0, 0.94, (part.x + part.y) * 0.5), "stone_wall")
		blocked.append(Rect2(7.5, part.x, 1.0, part.y - part.x))
	for at: Vector3 in [Vector3(14.0, 0, -4.0), Vector3(14.1, 0, -3.1), Vector3(13.9, 0, -2.2), Vector3(14.1, 0, -1.3), Vector3(14.0, 0, -0.4), Vector3(14.0, 0, 3.9), Vector3(14.1, 0, 4.7)]:
		billboard(o, "barrel", at)
		collider(o, Vector3(0.8, 1.6, 0.95), at + Vector3(0, 0.8, 0))
		blocked.append(Rect2(at.x - 0.5, at.z - 0.5, 1.0, 1.0))
	for part: Vector2 in [Vector2(-4.4, -1.9), Vector2(0.9, 5.0)]:
		for y: float in [0.24, 0.66]:
			block(o, "Log", Vector3(0.46, 0.42, part.y - part.x - y * 0.4), Vector3(20.0, y, (part.x + part.y) * 0.5), "wood_dark" if y < 0.5 else "wood", y < 0.5)
		collider(o, Vector3(0.5, 2, part.y - part.x), Vector3(20.0, 1, (part.x + part.y) * 0.5))
		blocked.append(Rect2(19.6, part.x, 0.8, part.y - part.x))
	for z: float in [-3.9, -2.9, -1.9, -0.9, 3.7, 4.7]:
		block(o, "Crate", Vector3.ONE * 0.86, Vector3(26.0, 0.43, z), "crate", true, Vector3(0, rng.randf_range(-9, 9), 0))
		blocked.append(Rect2(25.4, z - 0.6, 1.2, 1.2))


func yard_fence(parent: Node, from: Vector3, to: Vector3) -> void:
	var length := from.distance_to(to)
	var along_x := absf(to.x - from.x) > absf(to.z - from.z)
	var posts := roundi(length / 1.3)
	for i in posts + 1:
		block(parent, "FencePost", Vector3(0.16, 0.95, 0.16), from.lerp(to, float(i) / posts) + Vector3(0, 0.47, 0), "wood_dark")
	for y in [0.4, 0.75]:
		block(parent, "FenceRail", Vector3(length, 0.1, 0.08) if along_x else Vector3(0.08, 0.1, length), (from + to) * 0.5 + Vector3(0, y, 0), "wood")
	var corner := from.min(to)
	blocked.append(Rect2(corner.x - 0.2, corner.z - 0.2, absf(to.x - from.x) + 0.4, absf(to.z - from.z) + 0.4))


func clothes_line(parent: Node, at: Vector3) -> void:
	var c := group("ClothesLine", parent, at)
	for x in [-1.9, 1.9]:
		block(c, "Pole", Vector3(0.12, 2.0, 0.12), Vector3(x, 1.0, 0), "wood_dark")
	block(c, "Rope", Vector3(3.8, 0.04, 0.04), Vector3(0, 1.92, 0), "linen")
	var x := -1.4
	for cloth: Array in [["cloth_red", 0.7, 0.8], ["linen", 0.9, 1.1], ["cloth_teal", 0.6, 0.7]]:
		block(c, "Cloth", Vector3(cloth[1], cloth[2], 0.05), Vector3(x + cloth[1] * 0.5, 1.92 - cloth[2] * 0.5, 0), cloth[0])
		x += cloth[1] + 0.25
