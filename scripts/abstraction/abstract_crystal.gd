extends Abstractable

const HOURS := {"sunset": 18.5, "night": 22.0, "day": 11.0}

var material: StandardMaterial3D
var energy := 1.0

@onready var crystal: Node3D = $"../Crystal"
@onready var glow: OmniLight3D = $"../Glow"
@onready var motes: GPUParticles3D = $"../Motes"


func define() -> void:
	add_property("hour", "Hora del mundo", [{"label": "Atardecer", "value": "sunset"}, {"label": "Noche", "value": "night"}, {"label": "Día", "value": "day"}])
	add_property("color", "Color", [
		{"label": "Celeste", "value": Color("6fd8ff"), "swatch": Color("6fd8ff")},
		{"label": "Rojo", "value": Color("ff5a50"), "swatch": Color("ff5a50")},
		{"label": "Dorado", "value": Color("ffd257"), "swatch": Color("ffd257")},
		{"label": "Verde", "value": Color("67ff9a"), "swatch": Color("67ff9a")},
		{"label": "Violeta", "value": Color("b27bff"), "swatch": Color("b27bff")},
	])
	add_property("power", "Energía", [{"label": "Estable", "value": 1.0}, {"label": "Desbordada", "value": 2.4}, {"label": "Dormida", "value": 0.15}])
	energy = glow.light_energy
	for half: MeshInstance3D in crystal.get_children():
		if material == null:
			material = half.get_active_material(0).duplicate()
		half.material_override = material
	motes.material_override = motes.draw_pass_1.surface_get_material(0).duplicate()


func visuals() -> Array[Node]:
	return crystal.get_children()


func apply(id: String) -> void:
	if id == "hour":
		Daytime.hurry_to(HOURS[value("hour")], 2.4, self)
		return
	var tween := create_tween().set_parallel()
	var color: Color = value("color")
	var power: float = value("power")
	tween.tween_property(material, "albedo_color", color, 0.4)
	tween.tween_property(material, "emission", color, 0.4)
	tween.tween_property(material, "emission_energy_multiplier", power, 0.4)
	tween.tween_property(glow, "light_color", color, 0.4)
	tween.tween_property(glow, "base_energy", energy * power, 0.4)
	tween.tween_property(glow, "omni_range", 7.0 * sqrt(power), 0.4)
	motes.material_override.albedo_color = Color(color * 1.4, 1.0)
	motes.speed_scale = maxf(power, 0.4)
