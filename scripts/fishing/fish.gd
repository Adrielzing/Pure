class_name Fish
extends Node3D
## A fish seen from above as a shadow. It wanders, comes to a bait, flees, or is dragged by the line.

enum Mood { ROAM, LURED, HOOKED, FLEE }

## In the order of the columns of art/fishing/fish.png. Power goes from 0 (no fight) to 1.
const SPECIES := {
	"sardina": {"name": "Sardinita", "size": 0.55, "power": 0.2, "heal": 1},
	"trucha": {"name": "Trucha de arroyo", "size": 0.8, "power": 0.45, "heal": 2},
	"carpa": {"name": "Carpa dorada", "size": 0.85, "power": 0.5, "heal": 2},
	"bagre": {"name": "Bagre bigotudo", "size": 1.15, "power": 0.75, "heal": 3},
	"cerezo": {"name": "Pez cerezo", "size": 0.75, "power": 0.4, "heal": 2},
	"hielo": {"name": "Pez de hielo", "size": 0.8, "power": 0.5, "heal": 3},
	"lucio": {"name": "Lucio gigante", "size": 1.45, "power": 1.0, "heal": 4},
	"caballero": {"name": "Pez caballero", "size": 1.0, "power": 0.8, "heal": 5},
	"sol": {"name": "Pez del Sol", "size": 1.0, "power": 0.8, "heal": 5},
	"neon": {"name": "Pez neón", "size": 1.0, "power": 0.8, "heal": 5},
}
## A golden shadow turns out to be a different fish in each era.
const RARE := {0: "caballero", 1: "sol", 3: "neon"}
const SHEET := preload("res://art/fishing/fish.png")
const SHADOW := preload("res://art/fishing/shadow.png")
const ROAM_SPEED := 0.55
const LURE_SPEED := 1.1
const FLEE_SPEED := 3.4
const SHY := 0.5

var species := "sardina"
var rare := false
var water: Node3D
var mood := Mood.ROAM
var goal := Vector3.ZERO
var heading := 0.0
var rest := 0.0
var clock := randf() * 10.0
var body: MeshInstance3D
var look: StandardMaterial3D


static func flat(texture: Texture2D, size: Vector2) -> MeshInstance3D:
	var plane := PlaneMesh.new()
	plane.size = size
	var paint := StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	paint.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	paint.albedo_texture = texture
	plane.material = paint
	var mesh := MeshInstance3D.new()
	mesh.mesh = plane
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mesh


static func icon(id: String) -> AtlasTexture:
	var atlas := AtlasTexture.new()
	atlas.atlas = SHEET
	atlas.region = Rect2(SPECIES.keys().find(id) * 32, 0, 32, 32)
	return atlas


func _ready() -> void:
	add_to_group("fish")
	var size: float = SPECIES[species].size
	body = flat(SHADOW, Vector2(size, size * 0.5) * 1.2)
	look = (body.mesh as PlaneMesh).material
	look.uv1_scale = Vector3(0.5, 1, 1)
	look.albedo_color = Color("ffcf4a", 0.0) if rare else Color("0c1c34", 0.0)
	add_child(body)
	heading = randf() * TAU
	goal = global_position


func _physics_process(delta: float) -> void:
	clock += delta
	global_position.y = Waters.level_of(water) + 0.02
	visible = Waters.fishable(water)
	var speed := 0.0
	match mood:
		Mood.ROAM:
			rest -= delta
			if away_from(goal) < 0.12:
				if rest <= 0.0:
					rest = randf_range(0.6, 2.6)
					goal = Waters.wander(water, global_position, 3.2)
			else:
				speed = ROAM_SPEED
		Mood.LURED:
			speed = LURE_SPEED * clampf(away_from(goal) * 1.5, 0.0, 1.0)
		Mood.FLEE:
			speed = FLEE_SPEED
			if away_from(goal) < 0.2:
				mood = Mood.ROAM
	if speed > 0.02:
		swim(speed, delta)
	var beat := 9.0 if mood == Mood.HOOKED or mood == Mood.FLEE else 3.0
	look.uv1_offset.x = 0.5 * (int(clock * beat) % 2)
	look.albedo_color.a = move_toward(look.albedo_color.a, 0.85 if rare else 0.72, delta)
	body.rotation.y = -heading


func swim(speed: float, delta: float) -> void:
	var way := goal - global_position
	heading = rotate_toward(heading, atan2(way.z, way.x), delta * (9.0 if mood == Mood.FLEE else 4.0))
	var step := way.normalized() * minf(speed * delta, Vector2(way.x, way.z).length())
	global_position += Vector3(step.x, 0, step.z)


func away_from(point: Vector3) -> float:
	return Vector2(point.x - global_position.x, point.z - global_position.z).length()


func lure(point: Vector3) -> void:
	mood = Mood.LURED
	goal = point


func flee(from: Vector3) -> void:
	mood = Mood.FLEE
	goal = Waters.wander(water, global_position, 4.0, from)


func about() -> Dictionary:
	return SPECIES[species]
