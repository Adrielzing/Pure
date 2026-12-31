class_name Level
extends Node3D

@export var title := ""
@export var camera_minimum := Vector2(-9.0, -9.5)
@export var camera_maximum := Vector2(13.0, 3.5)
@export_group("Luz")
@export var sun_color := Color("ffcf9e")
@export var sun_energy := 1.35
@export var ambient_color := Color("8890d0")
@export var ambient_energy := 0.55
@export var fog_color := Color("ffd9b0")
@export var background := Color("4a4a72")


func enter() -> void:
	light_up()
	HouseDoor.furnish(self, Levels.main.town)
	AbstractSolid.furnish(self)
	Campfire.furnish(self, Levels.main.town)
	Rest.furnish(self, Levels.main.town)
	Person.furnish(self, Levels.main.town, "calle")
	Chest.furnish(self, Levels.main.town, "calle")
	Shoal.fill(self, Levels.main.town)
	Childhood.furnish(self, Levels.main.town)
	Shore.furnish(self, Levels.main.town)
	Trespass.furnish(self, Levels.main.town)
	Lesson.furnish(self, Levels.main.town)
	Homecoming.furnish(self, Levels.main.town)
	for water in find_children("*", "Node3D", true, false):
		if water.has_meta("frozen"):
			water.change(water.properties[0], 1, water.global_position)


func light_up() -> void:
	var sun: DirectionalLight3D = get_tree().get_first_node_in_group("sun")
	sun.light_color = sun_color
	sun.light_energy = sun_energy
	var environment: Environment = get_tree().get_first_node_in_group("world_environment").environment
	environment.ambient_light_color = ambient_color
	environment.ambient_light_energy = ambient_energy
	environment.volumetric_fog_albedo = fog_color
	environment.background_color = background


func door(id: String) -> Portal:
	for portal: Portal in find_children("*", "Portal", true, false):
		if portal.name == id:
			return portal
	return null
