class_name Abstractable
extends Node3D

@export var title := "Objeto"
@export var reach_center := Vector3.ZERO
@export var reach_size := Vector3.ONE

## Makes it win over something as near, such as the water around a boat.
var appeal := 0.0

const HOLOGRAM := preload("res://materials/hologram.tres")

var properties: Array[Dictionary] = []
var touch_point := Vector3.ZERO


func _ready() -> void:
	add_to_group("abstractable")
	define()


func define() -> void:
	pass


func apply(_id: String) -> void:
	pass


func sound(_id: String) -> String:
	return "change"


func is_active(_id: String) -> bool:
	return true


func add_property(id: String, label: String, options: Array, index := 0) -> void:
	properties.append({"id": id, "label": label, "options": options, "index": index, "original": index})


func option(id: String) -> Dictionary:
	for property in properties:
		if property.id == id:
			return property.options[property.index]
	return {}


func value(id: String) -> Variant:
	return option(id).get("value")


func active_properties() -> Array[Dictionary]:
	return properties.filter(func(p: Dictionary) -> bool: return is_active(p.id))


func change(property: Dictionary, direction: int, point: Vector3) -> void:
	touch_point = point
	property.index = wrapi(property.index + direction, 0, property.options.size())
	apply(property.id)


func restore(point: Vector3) -> void:
	touch_point = point
	for property in properties:
		if property.index != property.original:
			property.index = property.original
			apply(property.id)
			Sfx.at(sound(property.id), point)


func closest_point(point: Vector3) -> Vector3:
	var local := point - global_position - reach_center
	return global_position + reach_center + local.clamp(reach_size * -0.5, reach_size * 0.5)


func visuals() -> Array[Node]:
	return find_children("*", "MeshInstance3D", true, false)


func set_highlight(amount: float) -> void:
	for mesh: MeshInstance3D in visuals():
		if not mesh.get_active_material(0) is ShaderMaterial:
			mesh.material_overlay = HOLOGRAM if amount > 0.001 else null
		mesh.set_instance_shader_parameter("highlight", amount)
