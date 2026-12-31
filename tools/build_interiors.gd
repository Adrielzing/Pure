extends "res://tools/build_levels.gd"
## Builds the rooms behind the doors into scenes/interiors. Which house has which room is in HouseDoor.ROOMS.
## godot --headless --path . --script tools/build_interiors.gd              (all)
## godot --headless --path . --script tools/build_interiors.gd -- pescador  (only some)

const WIDE := 10.0
const DEEP := 5.6
const HIGH := 3.1
const BACK := -DEEP * 0.5

var wall := "plaster"
var frame := "wood_dark"


## Height of the seat of a stool.
const STOOL := 0.465


func _initialize() -> void:
	load_materials()
	for entry: Array in [["cloth_red", "a83a44"], ["cloth_blue", "3a5a9a"], ["cloth_teal", "2a8a86"], ["linen", "efe2c8"], ["clay", "b8683e"], ["leaf", "5f8a3e"], ["paper", "e8d8a8"]]:
		var cloth := plain(Color(entry[1]), entry[0]) as StandardMaterial3D
		cloth.roughness = 0.95
		ResourceSaver.save(cloth, "res://materials/%s.tres" % entry[0])
		mats[entry[0]] = cloth
	DirAccess.make_dir_recursive_absolute("res://scenes/interiors")
	var wanted := OS.get_cmdline_user_args()
	for id: String in ["hogar", "taberna", "taller", "biblioteca", "ruina", "pescador", "familia"]:
		if wanted.is_empty() or wanted.has(id):
			call(id)
	quit()


func start(heart: Vector3, floor_kind := "wood") -> Node3D:
	boxes.clear()
	quads.clear()
	root_node = Node3D.new()
	root_node.name = "Room"
	var r := group("Shell", root_node)
	block(r, "Floor", Vector3(WIDE, 0.3, DEEP), Vector3(0, -0.15, 0), floor_kind, true)
	block(r, "FloorEdge", Vector3(WIDE + 0.6, 0.5, 0.3), Vector3(0, -0.3, DEEP * 0.5 + 0.12), "wood_dark")
	block(r, "Back", Vector3(WIDE + 0.6, HIGH, 0.3), Vector3(0, HIGH * 0.5, BACK - 0.15), wall, true)
	block(r, "Skirting", Vector3(WIDE, 0.55, 0.08), Vector3(0, 0.27, BACK + 0.04), "wood")
	block(r, "Rail", Vector3(WIDE, 0.1, 0.12), Vector3(0, 0.58, BACK + 0.06), frame)
	block(r, "Top", Vector3(WIDE + 0.7, 0.2, 0.5), Vector3(0, HIGH, BACK - 0.05), frame)
	for side in [-1.0, 1.0]:
		block(r, "Side", Vector3(0.3, HIGH, DEEP), Vector3(side * (WIDE * 0.5 + 0.15), HIGH * 0.5, 0), wall, true)
		block(r, "SideTop", Vector3(0.44, 0.2, DEEP + 0.2), Vector3(side * (WIDE * 0.5 + 0.15), HIGH, 0), frame)
		block(r, "Post", Vector3(0.24, HIGH, 0.24), Vector3(side * WIDE * 0.5, HIGH * 0.5, BACK + 0.1), frame)
		block(r, "Post", Vector3(0.2, HIGH, 0.16), Vector3(side * 1.75, HIGH * 0.5, BACK + 0.05), frame)
	collider(r, Vector3(WIDE + 1.0, 4, 0.3), Vector3(0, 2, DEEP * 0.5 + 0.25))
	block(r, "Mat", Vector3(1.5, 0.04, 0.7), Vector3(0, 0.02, DEEP * 0.5 - 0.4), "cloth_teal")
	block(r, "MatEdge", Vector3(1.66, 0.03, 0.82), Vector3(0, 0.012, DEEP * 0.5 - 0.4), "gold")
	omni(r, Vector3(0, 1.0, DEEP * 0.5 - 0.2), Color("bfe6ff"), 0.7, 2.6)
	var spot := Marker3D.new()
	spot.name = "Heart"
	spot.position = heart
	root_node.add_child(spot)
	return group("Furniture", root_node)


func finish(id: String) -> void:
	save_scene(root_node, "res://scenes/interiors/%s.tscn" % id)


func daylight(parent: Node, x: float) -> void:
	quad(parent, "Window", "window", Vector2(24, 28) / TEXELS * 1.1, Vector3(x, 1.75, BACK + 0.02))
	omni(parent, Vector3(x, 1.7, BACK + 0.8), Color("ffd08a"), 0.8, 3.2)


func rug(parent: Node, at: Vector3, size: Vector2, color: String) -> void:
	block(parent, "Rug", Vector3(size.x, 0.03, size.y), at + Vector3(0, 0.012, 0), "linen")
	block(parent, "Rug", Vector3(size.x - 0.24, 0.03, size.y - 0.24), at + Vector3(0, 0.02, 0), color)
	block(parent, "Rug", Vector3(size.x - 0.8, 0.03, size.y - 0.8), at + Vector3(0, 0.028, 0), "gold")
	block(parent, "Rug", Vector3(size.x - 0.92, 0.03, size.y - 0.92), at + Vector3(0, 0.034, 0), color)


func table(parent: Node, at: Vector3, size := Vector2(1.6, 0.9), cloth := "") -> void:
	var t := group("Table", parent, at)
	block(t, "Top", Vector3(size.x, 0.1, size.y), Vector3(0, 0.72, 0), "wood")
	block(t, "Apron", Vector3(size.x - 0.16, 0.12, size.y - 0.16), Vector3(0, 0.62, 0), "wood_dark")
	for x in [-1.0, 1.0]:
		for z in [-1.0, 1.0]:
			block(t, "Leg", Vector3(0.12, 0.68, 0.12), Vector3(x * (size.x * 0.5 - 0.12), 0.34, z * (size.y * 0.5 - 0.12)), "wood_dark")
	if cloth != "":
		block(t, "Cloth", Vector3(size.x * 0.42, 0.02, size.y + 0.04), Vector3(0, 0.78, 0), cloth)
		block(t, "ClothFall", Vector3(size.x * 0.42, 0.24, 0.03), Vector3(0, 0.67, size.y * 0.5 + 0.02), cloth)
	collider(t, Vector3(size.x, 1.4, size.y), Vector3(0, 0.7, 0))


func stool(parent: Node, at: Vector3) -> void:
	var s := group("Stool", parent, at)
	block(s, "Seat", Vector3(0.46, 0.09, 0.42), Vector3(0, 0.42, 0), "wood")
	for x in [-0.16, 0.16]:
		block(s, "Leg", Vector3(0.08, 0.4, 0.32), Vector3(x, 0.2, 0), "wood_dark")
	collider(s, Vector3(0.44, 1.0, 0.4), Vector3(0, 0.5, 0))


func candle(parent: Node, at: Vector3, shine := 0.9) -> void:
	var c := group("Candle", parent, at)
	block(c, "Dish", Vector3(0.18, 0.03, 0.18), Vector3(0, 0.015, 0), "gold")
	block(c, "Wax", Vector3(0.08, 0.17, 0.08), Vector3(0, 0.11, 0), "linen")
	block(c, "Flame", Vector3(0.05, 0.09, 0.05), Vector3(0, 0.24, 0), "lamp")
	omni(c, Vector3(0, 0.4, 0.15), Color("ffb45e"), shine, 3.0)


func pot(parent: Node, at: Vector3, plant := false, size := 1.0) -> void:
	var p := group("Pot", parent, at)
	block(p, "Clay", Vector3(0.3, 0.3, 0.3) * size, Vector3(0, 0.15 * size, 0), "clay")
	block(p, "Lip", Vector3(0.36, 0.07, 0.36) * size, Vector3(0, 0.3 * size, 0), "clay")
	if plant:
		for i in 3:
			billboard(p, "tuft_%d" % (3 + i), Vector3(-0.1 + i * 0.1, 0.3 * size, 0.02 * i), i == 1, 0.8)


func shelf(parent: Node, at: Vector3, wide: float, things: Array) -> void:
	var s := group("Shelf", parent, at)
	block(s, "Board", Vector3(wide, 0.08, 0.34), Vector3.ZERO, "wood")
	for side in [-1.0, 1.0]:
		block(s, "Bracket", Vector3(0.08, 0.2, 0.26), Vector3(side * (wide * 0.5 - 0.15), -0.12, 0), "wood_dark")
	for i in things.size():
		var x := (float(i) + 0.5) / things.size() * wide - wide * 0.5
		if things[i] == "pot":
			pot(s, Vector3(x, 0.04, 0), false, 0.8)
		elif things[i] == "plant":
			pot(s, Vector3(x, 0.04, 0), true, 0.8)
		else:
			block(s, "Thing", Vector3(0.2, 0.26, 0.2), Vector3(x, 0.17, 0), things[i])


func bed(parent: Node, at: Vector3, color: String) -> void:
	var b := group("Bed", parent, at)
	block(b, "Frame", Vector3(1.3, 0.34, 2.1), Vector3(0, 0.2, 0), "wood")
	block(b, "Head", Vector3(1.4, 1.05, 0.12), Vector3(0, 0.52, -1.05), "wood_dark")
	block(b, "Foot", Vector3(1.4, 0.55, 0.12), Vector3(0, 0.28, 1.05), "wood_dark")
	block(b, "Mattress", Vector3(1.18, 0.18, 1.96), Vector3(0, 0.44, 0), "linen")
	block(b, "Pillow", Vector3(0.82, 0.16, 0.42), Vector3(0, 0.58, -0.72), "linen", false, Vector3(-10, 0, 0))
	block(b, "Blanket", Vector3(1.26, 0.2, 1.3), Vector3(0, 0.47, 0.32), color)
	block(b, "Fold", Vector3(1.27, 0.06, 0.24), Vector3(0, 0.57, -0.3), "linen")
	collider(b, Vector3(1.35, 1.2, 2.15), Vector3(0, 0.6, 0))


func fireplace(parent: Node, x: float) -> void:
	var f := group("Fireplace", parent, Vector3(x, 0, BACK + 0.36))
	for side in [-1.0, 1.0]:
		block(f, "Jamb", Vector3(0.42, 1.25, 0.7), Vector3(side * 0.78, 0.62, 0), "stone_wall")
	block(f, "Hearth", Vector3(2.2, 0.12, 1.0), Vector3(0, 0.06, 0.15), "stone_wall")
	block(f, "Inside", Vector3(1.2, 1.2, 0.1), Vector3(0, 0.65, -0.28), "soot")
	block(f, "Mantel", Vector3(2.3, 0.2, 0.85), Vector3(0, 1.34, 0.03), "wood_dark")
	block(f, "Breast", Vector3(1.6, HIGH - 1.4, 0.5), Vector3(0, 1.4 + (HIGH - 1.4) * 0.5, -0.1), "stone_wall")
	collider(f, Vector3(2.2, 2.4, 0.95), Vector3(0, 1.2, 0.1))
	for i in 2:
		block(f, "Log", Vector3(0.75, 0.15, 0.15), Vector3(0, 0.2 + i * 0.12, 0.02), "charred", false, Vector3(0, 14 - i * 30, 0))
	block(f, "Coals", Vector3(0.72, 0.07, 0.34), Vector3(0, 0.15, 0.02), "ember")
	var flames := particles("Flames", f, Vector3(0, 0.3, 0.04), 30, 0.6, Color("ff8a2c"), 0.13, true)
	var m := flames.process_material as ParticleProcessMaterial
	m.emission_box_extents = Vector3(0.24, 0.02, 0.05)
	m.direction = Vector3.UP
	m.spread = 7.0
	m.initial_velocity_min = 0.5
	m.initial_velocity_max = 1.05
	omni(f, Vector3(0, 0.7, 0.7), Color("ff8a3c"), 2.6, 5.6)


func barrel(parent: Node, at: Vector3) -> void:
	billboard(parent, "barrel", at)
	collider(parent, Vector3(0.8, 1.6, 0.5), at + Vector3(0, 0.8, 0))


func box(parent: Node, at: Vector3, size := 0.8) -> void:
	block(parent, "Crate", Vector3.ONE * size, at + Vector3(0, size * 0.5, 0), "crate", true)


func picture(parent: Node, x: float, color: String) -> void:
	block(parent, "Frame", Vector3(0.9, 0.7, 0.06), Vector3(x, 1.95, BACK + 0.04), "gold")
	block(parent, "Canvas", Vector3(0.74, 0.54, 0.06), Vector3(x, 1.95, BACK + 0.06), color)
	block(parent, "Hill", Vector3(0.74, 0.2, 0.06), Vector3(x, 1.78, BACK + 0.07), "leaf")


func hogar() -> void:
	var f := start(Vector3(-2.3, 0.05, 0.5))
	fireplace(f, 0.0)
	daylight(f, -3.3)
	daylight(f, 3.3)
	bed(f, Vector3(-4.1, 0, -1.5), "cloth_red")
	block(f, "Nightstand", Vector3(0.6, 0.6, 0.5), Vector3(-2.95, 0.3, BACK + 0.35), "wood", true)
	candle(f, Vector3(-2.95, 0.6, BACK + 0.35))
	rug(f, Vector3(0, 0, 0.1), Vector2(3.0, 1.7), "cloth_red")
	table(f, Vector3(3.2, 0, -0.3), Vector2(1.7, 0.9), "cloth_blue")
	candle(f, Vector3(3.2, 0.79, -0.3))
	pot(f, Vector3(3.75, 0.77, -0.2), false, 0.6)
	stool(f, Vector3(1.95, 0, -0.3))
	stool(f, Vector3(4.45, 0, -0.3))
	shelf(f, Vector3(3.3, 1.05, BACK + 0.2), 1.9, ["pot", "clay", "plant", "gold"])
	pot(f, Vector3(-4.6, 0, 1.9), true, 1.4)
	pot(f, Vector3(4.6, 0, 1.9), true, 1.4)
	drink("chocolate", Vector3(2.65, 0.77, -0.1))
	finish("hogar")


func taberna() -> void:
	var f := start(Vector3(4.2, 0.05, 1.4))
	var bar := group("Bar", f, Vector3(-2.7, 0, -0.95))
	block(bar, "Front", Vector3(3.6, 0.95, 0.5), Vector3(0, 0.48, 0), "wood_dark")
	block(bar, "Top", Vector3(3.9, 0.1, 0.7), Vector3(0, 1.0, 0), "wood")
	collider(bar, Vector3(4.6, 1.8, 1.9), Vector3(-0.3, 0.9, -0.65))
	for i in 3:
		block(bar, "Mug", Vector3(0.16, 0.22, 0.16), Vector3(-1.1 + i * 0.5, 1.16, 0.05), ["gold", "clay", "gold"][i])
	candle(bar, Vector3(1.35, 1.05, 0))
	for i in 3:
		billboard(f, "barrel", Vector3(-4.3 + i * 0.95, 0, BACK + 0.45))
	shelf(f, Vector3(-2.9, 1.7, BACK + 0.2), 3.0, ["cloth_teal", "clay", "gold", "cloth_red", "clay", "leaf"])
	shelf(f, Vector3(-2.9, 2.3, BACK + 0.2), 3.0, ["pot", "cloth_blue", "pot", "gold", "pot"])
	fireplace(f, 1.3)
	daylight(f, 3.7)
	for at: Vector3 in [Vector3(3.3, 0, -0.7), Vector3(2.4, 0, 1.2)]:
		table(f, at, Vector2(1.2, 0.8))
		candle(f, at + Vector3(0, 0.77, 0), 0.7)
		stool(f, at + Vector3(-0.95, 0, 0))
		stool(f, at + Vector3(0.95, 0, 0))
	barrel(f, Vector3(-4.5, 0, 1.7))
	box(f, Vector3(-3.5, 0, 1.9), 0.7)
	drink("jugo", Vector3(-1.95, 1.05, -0.8))
	drink("chocolate", Vector3(3.0, 0.77, -0.5))
	finish("taberna")


func taller() -> void:
	wall = "stone_wall"
	var f := start(Vector3(-4.3, 0.05, 1.5), "cobble")
	fireplace(f, -2.9)
	block(f, "Bellows", Vector3(0.6, 0.45, 0.8), Vector3(-1.4, 0.35, BACK + 0.5), "wood", true)
	var anvil := group("Anvil", f, Vector3(-2.2, 0, -0.1))
	block(anvil, "Stump", Vector3(0.6, 0.45, 0.5), Vector3(0, 0.22, 0), "wood_dark")
	block(anvil, "Neck", Vector3(0.3, 0.16, 0.24), Vector3(0, 0.52, 0), "iron")
	block(anvil, "Head", Vector3(0.95, 0.2, 0.34), Vector3(0.06, 0.68, 0), "iron")
	block(anvil, "Work", Vector3(0.5, 0.05, 0.1), Vector3(0.1, 0.81, 0), "ember")
	collider(anvil, Vector3(0.8, 1.4, 0.5), Vector3(0, 0.7, 0))
	omni(anvil, Vector3(0.1, 1.0, 0.2), Color("ff8a3c"), 0.8, 2.0)
	table(f, Vector3(2.9, 0, BACK + 0.7), Vector2(3.2, 0.9))
	block(f, "Plank", Vector3(1.3, 0.07, 0.3), Vector3(2.4, 0.81, BACK + 0.7), "wood", false, Vector3(0, 12, 0))
	block(f, "Vise", Vector3(0.3, 0.3, 0.3), Vector3(4.0, 0.92, BACK + 0.8), "iron")
	candle(f, Vector3(3.4, 0.77, BACK + 0.6))
	block(f, "Rack", Vector3(3.0, 0.12, 0.08), Vector3(2.9, 2.15, BACK + 0.06), "wood_dark")
	for i in 6:
		var x := 1.7 + i * 0.48
		block(f, "Handle", Vector3(0.07, 0.6, 0.06), Vector3(x, 1.8, BACK + 0.12), "wood")
		block(f, "Tool", Vector3([0.3, 0.12, 0.26][i % 3], [0.16, 0.36, 0.1][i % 3], 0.08), Vector3(x, 1.48, BACK + 0.12), "iron")
	daylight(f, 0.2)
	box(f, Vector3(4.3, 0, 1.7), 0.9)
	box(f, Vector3(3.35, 0, 1.9), 0.7)
	barrel(f, Vector3(4.45, 0, 0.5))
	finish("taller")
	wall = "plaster"


func biblioteca() -> void:
	var f := start(Vector3(4.3, 0.05, 1.5))
	for x in [-3.6, 0.0, 3.6]:
		bookcase(f, Vector3(x, 0, BACK + 0.28), 2.5)
	for x in [-1.8, 1.8]:
		candle(f, Vector3(x, 1.5, BACK + 0.2), 1.2)
		block(f, "Bracket", Vector3(0.26, 0.08, 0.3), Vector3(x, 1.46, BACK + 0.18), "wood_dark")
	rug(f, Vector3(-0.3, 0, 0.1), Vector2(4.4, 1.9), "cloth_blue")
	table(f, Vector3(-0.3, 0, -0.2), Vector2(2.0, 0.9))
	candle(f, Vector3(0.4, 0.77, -0.3), 1.4)
	block(f, "Page", Vector3(0.3, 0.05, 0.36), Vector3(-0.56, 0.8, -0.15), "paper", false, Vector3(0, 0, 7))
	block(f, "Page", Vector3(0.3, 0.05, 0.36), Vector3(-0.27, 0.8, -0.15), "paper", false, Vector3(0, 0, -7))
	stool(f, Vector3(-0.3, 0, 0.75))
	for i in 5:
		block(f, "Pile", Vector3(0.42, 0.11, 0.32), Vector3(-4.2, 0.06 + i * 0.11, 0.9), ["cloth_red", "cloth_teal", "clay", "cloth_blue", "gold"][i], false, Vector3(0, i * 17.0, 0))
	collider(f, Vector3(0.5, 1.2, 0.4), Vector3(-4.2, 0.6, 0.9))
	pot(f, Vector3(-4.5, 0, 2.1), true, 1.4)
	var globe := group("Globe", f, Vector3(3.4, 0, -0.6))
	block(globe, "Stand", Vector3(0.4, 0.5, 0.4), Vector3(0, 0.25, 0), "wood_dark")
	var ball := SphereMesh.new()
	ball.radius = 0.32
	ball.height = 0.64
	ball.radial_segments = 12
	ball.rings = 6
	ball.material = mats["cloth_teal"]
	var n := MeshInstance3D.new()
	n.name = "Ball"
	n.mesh = ball
	n.position.y = 0.88
	globe.add_child(n)
	block(globe, "Ring", Vector3(0.76, 0.05, 0.1), Vector3(0, 0.88, 0), "gold", false, Vector3(0, 0, 22))
	collider(globe, Vector3(0.5, 1.4, 0.5), Vector3(0, 0.7, 0))
	finish("biblioteca")


func bookcase(parent: Node, at: Vector3, wide: float) -> void:
	var b := group("Bookcase", parent, at)
	block(b, "Backing", Vector3(wide, 2.5, 0.1), Vector3(0, 1.25, -0.18), "wood_dark")
	for side in [-1.0, 1.0]:
		block(b, "Side", Vector3(0.1, 2.5, 0.46), Vector3(side * wide * 0.5, 1.25, 0), "wood")
	for level in 5:
		var y := 0.1 + level * 0.6
		block(b, "Board", Vector3(wide, 0.08, 0.46), Vector3(0, y, 0), "wood")
		if level == 4:
			continue
		var x := -wide * 0.5 + 0.12
		while x < wide * 0.5 - 0.16:
			var thick := snappedf(rng.randf_range(0.08, 0.16), 0.04)
			var tall := snappedf(rng.randf_range(0.3, 0.46), 0.04)
			if rng.randf() < 0.88:
				block(b, "Book", Vector3(thick, tall, 0.28), Vector3(x + thick * 0.5, y + 0.04 + tall * 0.5, 0.03), ["cloth_red", "cloth_blue", "cloth_teal", "clay", "paper", "leaf"][rng.randi() % 6])
			x += thick + 0.015
	collider(b, Vector3(wide, 2.6, 0.5), Vector3(0, 1.3, 0))


func ruina() -> void:
	wall = "plaster_burnt"
	frame = "charred"
	var f := start(Vector3(-3.9, 0.05, 1.3), "wood_burnt")
	# Part of the back wall is gone, and the night shows through.
	for i in 7:
		block(f, "Gap", Vector3(0.36, [0.7, 1.5, 2.0, 2.2, 1.7, 1.2, 0.5][i], 0.06), Vector3(1.9 + i * 0.36, HIGH - [0.7, 1.5, 2.0, 2.2, 1.7, 1.2, 0.5][i] * 0.5 - 0.1, BACK + 0.03), "soot")
	for i in 3:
		block(f, "Beam", Vector3(0.2, 3.4 - i * 0.5, 0.2), Vector3(3.0 + i * 0.6, 1.25, BACK + 0.9 + i * 0.2), "charred", false, Vector3(-24, 0, 32 - i * 30))
	collider(f, Vector3(2.6, 2.4, 1.3), Vector3(3.5, 1.2, BACK + 0.75))
	rubble(f, Vector3(3.4, 0, -1.1), 14, 1.3)
	rubble(f, Vector3(-4.0, 0, BACK + 0.5), 8, 0.7)
	fire(f, Vector3(0, 0, -0.7), 0.85)
	collider(f, Vector3(0.7, 1.0, 0.5), Vector3(0, 0.5, -0.7))
	block(f, "Bedroll", Vector3(1.7, 0.12, 0.75), Vector3(-2.5, 0.06, -0.8), "cloth_blue", false, Vector3(0, 8, 0))
	block(f, "Pillow", Vector3(0.35, 0.16, 0.6), Vector3(-3.2, 0.16, -0.7), "linen", false, Vector3(0, 8, 0))
	block(f, "TableTop", Vector3(1.6, 0.1, 0.9), Vector3(3.0, 0.38, 1.1), "wood_burnt", false, Vector3(0, -12, 24))
	block(f, "TableLeg", Vector3(0.12, 0.68, 0.12), Vector3(3.55, 0.3, 1.3), "charred", false, Vector3(0, 0, 14))
	collider(f, Vector3(1.6, 1.0, 0.9), Vector3(3.0, 0.5, 1.1))
	box(f, Vector3(-1.4, 0, BACK + 0.5), 0.7)
	candle(f, Vector3(-1.4, 0.7, BACK + 0.5))
	pot(f, Vector3(-0.6, 0, BACK + 0.4))
	finish("ruina")
	wall = "plaster"
	frame = "wood_dark"


## The cabin by the lake: trophies on the wall, nets, rods and the diary on the desk.
func pescador() -> void:
	var f := start(Vector3(-2.4, 0.05, 0.9))
	bed(f, Vector3(-4.1, 0, -1.5), "cloth_teal")
	fireplace(f, -1.2)
	daylight(f, -3.2)
	table(f, Vector3(2.0, 0, -1.75), Vector2(2.0, 1.0))
	candle(f, Vector3(1.2, 0.77, -2.0), 1.2)
	pot(f, Vector3(2.8, 0.77, -2.0), true, 0.7)
	var book := group("Book", root_node, Vector3(2.0, 0.77, -1.7))
	book.set_script(load("res://scripts/books/book.gd"))
	book.set("id", "pescador")
	rug(f, Vector3(1.9, 0, 0.1), Vector2(2.8, 1.5), "cloth_blue")
	for i in 3:
		trophy(f, [6, 3, 1][i], Vector3([1.1, 2.45, 3.5][i], [2.2, 1.9, 2.4][i], BACK + 0.06))
	art(f, "net", Vector2(56, 56), Vector3(-4.4, 2.2, BACK + 0.05), 1.3)
	for i in 3:
		block(f, "Rod", Vector3(0.05, 2.3, 0.05), Vector3(4.05 + i * 0.28, 1.12, BACK + 0.35), "wood" if i != 1 else "wood_dark", false, Vector3(-9, 0, -5 + i * 4))
	barrel(f, Vector3(4.4, 0, 0.6))
	box(f, Vector3(4.4, 0, 1.8), 0.8)
	var bucket := group("Bucket", f, Vector3(3.3, 0, 1.9))
	block(bucket, "Side", Vector3(0.46, 0.4, 0.42), Vector3(0, 0.2, 0), "iron", true)
	block(bucket, "Water", Vector3(0.38, 0.03, 0.34), Vector3(0, 0.4, 0), "cloth_teal")
	pot(f, Vector3(-4.6, 0, 1.9), true, 1.4)
	stool(f, Vector3(-2.9, 0, -0.2))
	drink("te", Vector3(-2.9, STOOL, -0.2))
	finish("pescador")


## Where the brothers live: a long table, the kitchen, the trunk of the grandmother and a desk under the window.
func familia() -> void:
	var f := start(Vector3(4.2, 0.05, 1.6))
	fireplace(f, -2.6)
	daylight(f, 0.5)
	daylight(f, 3.0)
	rug(f, Vector3(0.6, 0, 0.0), Vector2(4.2, 2.0), "cloth_teal")
	table(f, Vector3(0.6, 0, -0.35), Vector2(3.2, 0.9), "cloth_red")
	var trunk := group("Trunk", f, Vector3(-4.3, 0, -2.0))
	block(trunk, "Box", Vector3(1.1, 0.5, 0.66), Vector3(0, 0.27, 0), "wood")
	block(trunk, "Lid", Vector3(1.16, 0.14, 0.72), Vector3(0, 0.58, 0), "wood_dark")
	for x: float in [-0.36, 0.36]:
		block(trunk, "Band", Vector3(0.1, 0.62, 0.74), Vector3(x, 0.35, 0), "gold")
	collider(trunk, Vector3(1.1, 1.3, 0.66), Vector3(0, 0.65, 0))
	candle(f, Vector3(-4.7, 0.65, -2.1), 0.8)
	table(f, Vector3(3.7, 0, -1.95), Vector2(1.5, 0.8))
	candle(f, Vector3(4.25, 0.77, -2.1))
	shelf(f, Vector3(1.75, 1.35, BACK + 0.2), 1.3, ["pot", "clay", "plant"])
	block(f, "Counter", Vector3(1.4, 0.85, 0.6), Vector3(4.2, 0.42, 1.0), "wood_dark", true)
	block(f, "CounterTop", Vector3(1.5, 0.08, 0.7), Vector3(4.2, 0.88, 1.0), "wood")
	pot(f, Vector3(4.65, 0.92, 0.9), true, 0.8)
	pot(f, Vector3(4.65, 0, 2.2), true, 1.4)
	stool(f, Vector3(-1.4, 0, 1.9))
	bed(f, Vector3(-4.2, 0, 1.25), "cloth_blue")
	for entry: Array in [["abuela", Vector3(-4.2, 0.65, -1.95)], ["hermano", Vector3(3.6, 0.77, -1.9)], ["recetas", Vector3(4.0, 0.92, 1.05)]]:
		var book := group("Book", root_node, entry[1])
		book.set_script(load("res://scripts/books/book.gd"))
		book.set("id", entry[0])
	finish("familia")


## A cup that can be drunk; what is in each one is in Drink.KINDS.
func drink(kind: String, at: Vector3) -> void:
	var cup := group("Drink", root_node, at)
	cup.set_script(load("res://scripts/drinks/drink.gd"))
	cup.set("kind", kind)


func trophy(parent: Node, column: int, at: Vector3) -> void:
	block(parent, "Plaque", Vector3(1.0, 0.56, 0.06), at, "wood_dark")
	block(parent, "Plaque", Vector3(0.88, 0.44, 0.07), at, "wood")
	art(parent, "fish", Vector2(32, 32), at + Vector3(0, 0, 0.05), 0.95, column, 10)


## A flat picture from art/fishing, or one column of a sheet.
func art(parent: Node, id: String, cell: Vector2, at: Vector3, wide: float, column := 0, columns := 1) -> void:
	var paint := StandardMaterial3D.new()
	paint.albedo_texture = load("res://art/fishing/%s.png" % id)
	paint.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	paint.uv1_scale = Vector3(1.0 / columns, 1, 1)
	paint.uv1_offset = Vector3(float(column) / columns, 0, 0)
	paint.roughness = 1.0
	var mesh := QuadMesh.new()
	mesh.size = Vector2(wide, wide * cell.y / cell.x)
	mesh.material = paint
	var node := MeshInstance3D.new()
	node.name = "Picture"
	node.mesh = mesh
	node.position = at
	parent.add_child(node, true)
