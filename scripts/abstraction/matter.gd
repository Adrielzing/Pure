class_name Matter
## The five materials things can be made of, shared by lamps, bridges, boats, doors and barrels.

const NAMES := {"wood": "Madera", "stone": "Piedra", "ice": "Hielo", "iron": "Hierro", "gold": "Oro"}
const DUST := {"wood": Color("b98a55"), "stone": Color("b7aeb0"), "ice": Color("bfeaff"), "iron": Color("b9c3d4"), "gold": Color("ffd35a")}
const SOUNDS := {"wood": "crate_wood", "stone": "crate_stone", "ice": "crate_ice", "iron": "crate_metal", "gold": "crate_metal"}
## From dark to light, to repaint a drawing without losing its shades.
const RAMPS := {
	"stone": [Color("2c2733"), Color("5b5564"), Color("8a8390"), Color("b7aeb0"), Color("dcd5d0")],
	"ice": [Color("2f5f8f"), Color("5fa3cf"), Color("93cfeb"), Color("c4ecfb"), Color("f4fdff")],
	"iron": [Color("23212e"), Color("4b5265"), Color("717c92"), Color("a3afc2"), Color("e6edf6")],
	"gold": [Color("5a2f1c"), Color("a8651f"), Color("e0a02c"), Color("ffd35a"), Color("fff2a8")],
}
const TEXTURES := {"wood": "wood", "wood_dark": "wood_dark", "stone": "stone_wall", "ice": "ice"}

static var surfaces := {}
static var drawings := {}


## The choices for Abstractable.add_property, starting with the material the thing is made of.
static func options(first: String) -> Array:
	var list := [{"label": NAMES[first], "value": first}]
	for id: String in NAMES:
		if id != first:
			list.append({"label": NAMES[id], "value": id})
	return list


## "still" things share the pattern of the ground around them; on moving ones it must travel along.
static func surface(id: String, still := true) -> StandardMaterial3D:
	var key := "%s:%s" % [id, still]
	if not surfaces.has(key):
		var look := StandardMaterial3D.new()
		look.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		look.uv1_triplanar = true
		look.uv1_triplanar_sharpness = 60.0
		look.uv1_world_triplanar = still
		look.roughness = 0.95
		look.metallic_specular = 0.2
		if TEXTURES.has(id):
			look.albedo_texture = load("res://art/tiles/%s.png" % TEXTURES[id])
			look.uv1_scale = Vector3.ONE * 0.5
		else:
			look.albedo_texture = CrateFaces.material("iron_plate" if id == "iron" else "gold", 1.0).albedo_texture
			look.metallic = 0.35
			look.roughness = 0.42
		if id == "ice":
			look.roughness = 0.12
			look.metallic_specular = 0.8
		surfaces[key] = look
	return surfaces[key]


## The same drawing in another material; in wood it stays as it was painted.
static func repaint(texture: Texture2D, id: String) -> Texture2D:
	if not RAMPS.has(id):
		return texture
	var key := "%s:%s" % [texture.resource_path, id]
	if not drawings.has(key):
		var image := texture.get_image()
		if image.is_compressed():
			image.decompress()
		image.convert(Image.FORMAT_RGBA8)
		var low := 1.0
		var high := 0.0
		for y in image.get_height():
			for x in image.get_width():
				if image.get_pixel(x, y).a > 0.5:
					low = minf(low, image.get_pixel(x, y).get_luminance())
					high = maxf(high, image.get_pixel(x, y).get_luminance())
		var ramp: Array = RAMPS[id]
		for y in image.get_height():
			for x in image.get_width():
				var pixel := image.get_pixel(x, y)
				if pixel.a > 0.5:
					var shade := (pixel.get_luminance() - low) / maxf(high - low, 0.01)
					image.set_pixel(x, y, ramp[mini(int(shade * ramp.size()), ramp.size() - 1)])
		drawings[key] = ImageTexture.create_from_image(image)
	return drawings[key]


## A splinter that flies off, rolls and disappears.
static func chip(world: Node, at: Vector3, id: String, look: Vector3) -> void:
	var piece := RigidBody3D.new()
	piece.collision_layer = 0
	piece.collision_mask = 1
	var size := Vector3(randf_range(0.08, 0.16), randf_range(0.25, 0.5), 0.06)
	var solid := CollisionShape3D.new()
	solid.shape = BoxShape3D.new()
	solid.shape.size = size
	piece.add_child(solid)
	var mesh := MeshInstance3D.new()
	mesh.mesh = BoxMesh.new()
	mesh.mesh.size = size
	mesh.material_override = surface(id, false)
	piece.add_child(mesh)
	world.add_child(piece)
	piece.global_position = at + Vector3(randf_range(-0.3, 0.3), randf_range(-0.3, 0.4), 0.15)
	piece.linear_velocity = Vector3(randf_range(-1.6, 1.6), randf_range(1.5, 3.2), randf_range(0.6, 2.0)) + look * 0.8
	piece.angular_velocity = Vector3(randf_range(-6, 6), randf_range(-6, 6), randf_range(-6, 6))
	var gone := piece.create_tween()
	gone.tween_interval(randf_range(1.8, 2.6))
	gone.tween_property(mesh, "scale", Vector3.ONE * 0.01, 0.3)
	gone.tween_callback(piece.queue_free)
