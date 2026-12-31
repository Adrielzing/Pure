extends Abstractable

## How much thicker the pole gets in each material.
const THICK := {"iron": 1.0, "wood": 1.5, "stone": 1.9, "ice": 1.6, "gold": 1.1}

var glass: StandardMaterial3D
var energy := 1.0
var shine := 2.0


func define() -> void:
	add_to_group("anchors")
	add_property("state", "Estado", [{"label": "Encendido", "value": 1.0}, {"label": "Apagado", "value": 0.0}])
	add_property("matter", "Material", Matter.options("iron"))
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
	$Glow.add_to_group("street_lamps")


func _process(_delta: float) -> void:
	glass.emission_energy_multiplier = shine * $Glow.share


func is_active(id: String) -> bool:
	return id in ["state", "matter"] or value("state") > 0.0


func sound(id: String) -> String:
	if id == "matter":
		return Matter.SOUNDS[value("matter")]
	return "switch" if id == "state" else "change"


func apply(id: String) -> void:
	if id == "matter":
		rebuild()
		return
	var lit: float = value("state")
	var color: Color = value("color")
	var tween := create_tween().set_parallel()
	tween.tween_property($Glow, "base_energy", energy * lit * value("power"), 0.3)
	tween.tween_property($Glow, "light_color", color, 0.3)
	tween.tween_property($Glow, "omni_range", 5.5 * sqrt(value("power")), 0.3)
	tween.tween_property(glass, "albedo_color", color.lightened(0.3) if lit > 0.0 else Color("4a4652"), 0.3)
	tween.tween_property(glass, "emission", color, 0.3)
	tween.tween_property(self, "shine", 2.0 * lit * sqrt(value("power")), 0.3)


## Only iron answers to the magnet, as with the crates.
func rebuild() -> void:
	var matter: String = value("matter")
	if matter == "iron":
		add_to_group("anchors")
	else:
		remove_from_group("anchors")
	# In iron it goes back to how it was built, with thin dark metal over a stone foot.
	$Pole.material_override = null if matter == "iron" else Matter.surface(matter)
	for part: MeshInstance3D in [$Cap, $Tip, $Foot]:
		part.material_override = null if matter == "iron" else Matter.surface("wood_dark" if matter == "wood" else matter)
	var grow := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	grow.tween_property($Pole, "scale", Vector3(THICK[matter], 1.0, THICK[matter]), 0.35)
	Effects.burst(get_parent(), global_position + Vector3(0, 1.2, 0.1), Matter.DUST[matter], 16, 2.0)
