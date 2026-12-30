extends Abstractable

var glass: StandardMaterial3D
var energy := 1.0


func define() -> void:
	add_to_group("anchors")
	add_property("state", "Estado", [{"label": "Encendido", "value": 1.0}, {"label": "Apagado", "value": 0.0}])
	add_property("color", "Color", [
		{"label": "Cálido", "value": Color("ffb964"), "swatch": Color("ffb964")},
		{"label": "Azul", "value": Color("5a9bff"), "swatch": Color("5a9bff")},
		{"label": "Verde", "value": Color("5dff86"), "swatch": Color("5dff86")},
		{"label": "Rosa", "value": Color("ff6fb5"), "swatch": Color("ff6fb5")},
		{"label": "Violeta", "value": Color("a56bff"), "swatch": Color("a56bff")},
	])
	add_property("power", "Intensidad", [{"label": "Normal", "value": 1.0}, {"label": "Intensa", "value": 2.6}, {"label": "Tenue", "value": 0.4}])
	energy = $Glow.light_energy
	glass = $Glass.get_active_material(0).duplicate()
	$Glass.material_override = glass


func is_active(id: String) -> bool:
	return id == "state" or value("state") > 0.0


func sound(id: String) -> String:
	return "switch" if id == "state" else "change"


func apply(_id: String) -> void:
	var lit: float = value("state")
	var color: Color = value("color")
	var tween := create_tween().set_parallel()
	tween.tween_property($Glow, "base_energy", energy * lit * value("power"), 0.3)
	tween.tween_property($Glow, "light_color", color, 0.3)
	tween.tween_property($Glow, "omni_range", 5.5 * sqrt(value("power")), 0.3)
	tween.tween_property(glass, "albedo_color", color.lightened(0.3) if lit > 0.0 else Color("4a4652"), 0.3)
	tween.tween_property(glass, "emission", color, 0.3)
	tween.tween_property(glass, "emission_energy_multiplier", 2.0 * lit * sqrt(value("power")), 0.3)
