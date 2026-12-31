extends Abstractable

@export var kind := "tree_green"

const TEXELS := 24.0
const BRANCH := "res://scenes/relic.tscn"
const BRANCH_CHANCE := 0.35
const BRANCH_LIMIT := 3
const LEAF_COLORS := {"tree_pink": Color("f5a3c0"), "tree_green": Color("7fae4a"), "tree_gold": Color("f0b040"), "tree_red": Color("d0503c"), "tree_snow": Color("eef6ff")}

var base_height := {}
var grown := 1.0
var rustle: Tween

static var leaves := {}


func define() -> void:
	add_to_group("trees")
	var seasons := [
		{"label": "Primavera", "value": "tree_pink"},
		{"label": "Verano", "value": "tree_green"},
		{"label": "Otoño", "value": "tree_gold"},
		{"label": "Otoño tardío", "value": "tree_red"},
		{"label": "Invierno", "value": "tree_snow"},
	]
	var current := 0
	for i in seasons.size():
		if seasons[i].value == kind:
			current = i
	add_property("season", "Estación", seasons, current)
	add_property("age", "Tamaño", [{"label": "Brote", "value": 0.35}, {"label": "Adulto", "value": 1.0}, {"label": "Gigante", "value": 1.55}], 1)
	for mesh: MeshInstance3D in [$Visual/Front, $Visual/Back]:
		base_height[mesh] = mesh.mesh.size.y / mesh.get_active_material(0).get_shader_parameter("albedo_texture").get_height()


func sound(_id: String) -> String:
	return "leaves"


func apply(id: String) -> void:
	var tween := create_tween()
	if id == "season":
		tween.tween_property($Visual, "scale", Vector3(1.08, 0.86, 1.0), 0.1)
		tween.tween_callback(change_leaves)
	else:
		# The new size is redrawn at the same pixel size, then eased in from the old one.
		var size: float = value("age")
		change_leaves()
		$Visual.scale *= grown / size
		if size > grown:
			outgrow(size)
		grown = size
	tween.tween_property($Visual, "scale", Vector3.ONE, 0.6).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


## The trunk pushes from below: the zone is as wide as its roots, not as its leaves.
func outgrow(size: float) -> void:
	Outgrowth.burst(self, global_position + Vector3.UP * 0.5, 0.5, (size - grown) * 0.45, true)


## A blow shakes the leaves and sometimes knocks a branch down.
func strike(from: Vector3) -> void:
	if rustle and rustle.is_running():
		return
	var way := 1.0 if from.x <= global_position.x else -1.0
	rustle = create_tween()
	Sfx.at("leaves", global_position)
	Sfx.at("block_wood", global_position)
	for lean: float in [-0.07, 0.05, -0.025, 0.0]:
		rustle.tween_property($Visual, "rotation:z", lean * way, 0.07)
	Effects.burst(get_parent(), global_position + Vector3(0, 1.9 * value("age"), 0.3), LEAF_COLORS[value("season")], 14, 2.2, -3.0)
	if randf() < BRANCH_CHANCE * value("age"):
		drop_branch(from)


func drop_branch(from: Vector3) -> void:
	# Saplings have no branches to give, and the ground should not fill up with them.
	var loose := get_tree().get_nodes_in_group("branches").filter(func(branch: Relic) -> bool: return not branch.held)
	if value("age") < 1.0 or loose.size() >= BRANCH_LIMIT:
		return
	var spot: Variant = branch_spot(from)
	if spot == null:
		return
	var branch: Relic = load(BRANCH).instantiate()
	branch.loose = true
	Levels.room().add_child(branch)
	branch.tumble(global_position + Vector3(0, 2.0, 0.3), spot)


func branch_spot(from: Vector3) -> Variant:
	var toward := Vector3(from.x - global_position.x, 0, from.z - global_position.z).normalized()
	var space := get_world_3d().direct_space_state
	for turn: float in [randf_range(-0.9, 0.9), 0.0, 0.8, -0.8]:
		var spot := global_position + toward.rotated(Vector3.UP, turn) * 1.1
		var query := PhysicsRayQueryParameters3D.create(spot + Vector3.UP * 0.8, spot + Vector3.DOWN * 0.4, 1)
		query.exclude = [get_tree().get_first_node_in_group("player").get_rid()]
		var hit := space.intersect_ray(query)
		if not hit.is_empty() and hit.normal.y > 0.95 and absf(hit.position.y - global_position.y) < 0.3 and not hit.collider.has_meta("slippery"):
			return hit.position
	return null


func change_leaves() -> void:
	var material := leaves_at(value("season"), value("age"))
	var texture: Texture2D = material.get_shader_parameter("albedo_texture")
	for mesh: MeshInstance3D in base_height:
		var quad := QuadMesh.new()
		quad.size = Vector2(texture.get_size()) * base_height[mesh]
		quad.center_offset = Vector3(0, quad.size.y * 0.5, 0)
		quad.material = material
		mesh.mesh = quad


static func leaves_at(season: String, size: float) -> ShaderMaterial:
	var original: ShaderMaterial = load("res://materials/%s.tres" % season)
	if is_equal_approx(size, 1.0):
		return original
	var id := "%s:%.2f" % [season, size]
	if not leaves.has(id):
		var image: Image = original.get_shader_parameter("albedo_texture").get_image()
		image.convert(Image.FORMAT_RGBA8)
		var wanted := Vector2i((Vector2(image.get_size()) * size).round())
		if size > 1.0:
			image = smooth_double(image)
		image.resize(wanted.x, wanted.y, Image.INTERPOLATE_NEAREST)
		var material: ShaderMaterial = original.duplicate()
		material.set_shader_parameter("albedo_texture", ImageTexture.create_from_image(image))
		leaves[id] = material
	return leaves[id]


## Doubles pixel art while keeping its edges crisp (the Scale2x rule).
static func smooth_double(image: Image) -> Image:
	var w := image.get_width()
	var h := image.get_height()
	var out := Image.create(w * 2, h * 2, false, Image.FORMAT_RGBA8)
	for y in h:
		for x in w:
			var c := image.get_pixel(x, y)
			var up := image.get_pixel(x, maxi(y - 1, 0))
			var down := image.get_pixel(x, mini(y + 1, h - 1))
			var left := image.get_pixel(maxi(x - 1, 0), y)
			var right := image.get_pixel(mini(x + 1, w - 1), y)
			var differ := up != down and left != right
			out.set_pixel(x * 2, y * 2, left if differ and left == up else c)
			out.set_pixel(x * 2 + 1, y * 2, right if differ and up == right else c)
			out.set_pixel(x * 2, y * 2 + 1, left if differ and left == down else c)
			out.set_pixel(x * 2 + 1, y * 2 + 1, right if differ and down == right else c)
	return out
