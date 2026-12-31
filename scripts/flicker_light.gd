class_name FlickerLight
extends OmniLight3D

@export var amount := 0.12

const SHINE := 1.2

var base_energy := 1.0
var offset := 0.0
var drain := 0.0
## Street lamps are nearly out by day.
var share := 1.0
var taken := false
var dimmed: Array[Dictionary] = []
var motion: Tween


func _ready() -> void:
	add_to_group("flicker_lights")
	base_energy = light_energy
	offset = global_position.x * 3.7 + global_position.z


func _process(_delta: float) -> void:
	var t := Time.get_ticks_msec() * 0.001 + offset
	light_energy = base_energy * share * (1.0 - drain) * (1.0 + amount * (sin(t * 7.0) * 0.5 + sin(t * 13.3) * 0.5))


func is_free() -> bool:
	return not taken and base_energy > 0.05


## Darkens the light and whatever glows next to it: the glass of a lamp, a window, a crystal.
func put_out() -> void:
	taken = true
	for mesh: MeshInstance3D in get_parent().find_children("*", "MeshInstance3D", true, false):
		var material := mesh.get_active_material(0) as StandardMaterial3D
		if material == null or not material.emission_enabled or mesh.global_position.distance_to(global_position) > SHINE:
			continue
		var dark: StandardMaterial3D = material.duplicate()
		dimmed.append({"mesh": mesh, "before": mesh.material_override, "dark": dark, "albedo": material.albedo_color, "shine": material.emission_energy_multiplier})
		mesh.material_override = dark
	fade(1.0, 0.25)


func come_back() -> void:
	fade(0.0, 0.35)
	motion.chain().tween_callback(func() -> void:
		for item in dimmed:
			item.mesh.material_override = item.before
		dimmed.clear()
		taken = false)


func fade(amount_gone: float, time: float) -> void:
	if motion:
		motion.kill()
	motion = create_tween().set_parallel()
	motion.tween_property(self, "drain", amount_gone, time)
	for item in dimmed:
		motion.tween_property(item.dark, "albedo_color", item.albedo.lerp(Color(0.16, 0.16, 0.24), amount_gone), time)
		motion.tween_property(item.dark, "emission_energy_multiplier", item.shine * (1.0 - amount_gone), time)
