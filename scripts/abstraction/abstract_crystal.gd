extends Abstractable

const HOURS := {
	"sunset": {"sun": Color("ffcf9e"), "energy": 1.35, "ambient": Color("8890d0"), "fill": 0.55, "fog": Color("ffd9b0")},
	"night": {"sun": Color("7f9cff"), "energy": 0.65, "ambient": Color("6a78d8"), "fill": 0.85, "fog": Color("7f90d8")},
	"day": {"sun": Color("fff6e4"), "energy": 1.75, "ambient": Color("b4c6ff"), "fill": 0.8, "fog": Color("eaf2ff")},
}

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
	var tween := create_tween().set_parallel()
	if id == "hour":
		var hour: Dictionary = HOURS[value("hour")]
		var sun: DirectionalLight3D = get_tree().get_first_node_in_group("sun")
		var environment: Environment = get_tree().get_first_node_in_group("world_environment").environment
		tween.tween_property(sun, "light_color", hour.sun, 1.6)
		tween.tween_property(sun, "light_energy", hour.energy, 1.6)
		tween.tween_property(environment, "ambient_light_color", hour.ambient, 1.6)
		tween.tween_property(environment, "ambient_light_energy", hour.fill, 1.6)
		tween.tween_property(environment, "volumetric_fog_albedo", hour.fog, 1.6)
		return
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
