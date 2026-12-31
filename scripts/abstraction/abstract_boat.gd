class_name AbstractBoat
extends Abstractable
## Floats while it is light; made of something heavy it goes down to the bottom of the lake.

const FLOATS := ["wood", "ice"]
const DARK := ["Bottom", "Oar"]
const BED := -1.46
const SINK := 0.26
const RISE := 1.1
const BUBBLES := 0.35
const FOAM := Color("bfeaf5")

var home := Vector3.ZERO
var heading := 0.0
var sinking := false
var bubbles := 0.0


func define() -> void:
	add_property("matter", "Material", Matter.options("wood"))
	appeal = 0.4
	home = global_position
	heading = rotation.y


func sound(_id: String) -> String:
	return Matter.SOUNDS[value("matter")]


## It is reached for where it floats, so it can still be brought back from the bottom.
func closest_point(point: Vector3) -> Vector3:
	return home + reach_center + (point - home - reach_center).clamp(reach_size * -0.5, reach_size * 0.5)


func apply(_id: String) -> void:
	var matter: String = value("matter")
	for mesh: MeshInstance3D in visuals():
		var dark := DARK.any(func(part: String) -> bool: return mesh.name.begins_with(part))
		mesh.material_override = Matter.surface("wood_dark" if dark and matter == "wood" else matter, false)
	Effects.burst(get_parent(), Vector3(home.x, 0.1, home.z), Matter.DUST[matter], 20, 2.4)


func water() -> Node3D:
	for lake in Waters.all():
		var away := (home - lake.global_position).abs()
		if away.x < lake.half.x and away.z < lake.half.y:
			return lake
	return null


func _process(delta: float) -> void:
	var lake := water()
	var state: String = lake.value("state") if lake else "steam"
	# Ice holds it as it is, afloat or below.
	if state == "ice":
		return
	var floats: bool = state == "liquid" and value("matter") in FLOATS
	var goal := home.y if floats else BED
	var before := position.y
	position.y = move_toward(position.y, goal, delta * (RISE if floats else SINK))
	var moving := not is_equal_approx(position.y, before)
	if moving and not sinking and not floats:
		splash()
	elif moving and floats and position.y > home.y - 0.05 and before < home.y - 0.05:
		splash()
	sinking = moving and not floats
	bubbles -= delta
	if moving and state == "liquid" and bubbles <= 0.0:
		bubbles = BUBBLES
		Effects.burst(get_parent(), Vector3(home.x + randf_range(-1.0, 1.0), home.y + 0.05, home.z + randf_range(-0.4, 0.4)), FOAM, 6, 1.2, -1.0)
	rock(floats)


func rock(floats: bool) -> void:
	var t := Time.get_ticks_msec() * 0.001
	var sway := 0.03 if floats else (0.16 if sinking else 0.0)
	rotation = Vector3(lerpf(rotation.x, sin(t * 1.3) * sway, 0.08), heading, lerpf(rotation.z, sin(t * 0.9 + 1.0) * sway + (0.0 if floats else 0.2), 0.05))


func splash() -> void:
	var at := Vector3(home.x, home.y + 0.1, home.z)
	Sfx.at("splash", at)
	Effects.burst(get_parent(), at, FOAM, 30, 3.6)
	Effects.ring(get_parent(), at, FOAM, 2.0)
