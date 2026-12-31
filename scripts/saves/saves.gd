class_name Saves
## Every game lives in its own file: three for the story and one for the test world.
## Nothing is written while no game is open, as in the title or in the tests.

const TEST := "prueba"
const SLOTS: Array[String] = ["partida_1", "partida_2", "partida_3"]
const CHAPTERS := {"infancia": "Infancia", "mundo": "Mundo abierto"}
const TOWN_OF := {"infancia": "patio", "mundo": "aldea"}
## The story goes on in the next place when the last scene there was is over.
const NEXT := {"patio": "orilla", "orilla": "coto", "coto": "manzano", "manzano": "valle"}
const RELIC := preload("res://scenes/relic.tscn")
## Where clothes were kept before there were games to save. The test world inherits them.
const OLD_WARDROBE := "user://wardrobe.cfg"

static var folder := "user://"
static var slot := ""
static var data := {}


static func path(id: String) -> String:
	return folder + id + ".cfg"


## What a file holds, or nothing if there is no file or it cannot be read.
static func peek(id: String) -> Dictionary:
	var file := ConfigFile.new()
	if not FileAccess.file_exists(path(id)) or file.load(path(id)) != OK:
		return {}
	var kept: Variant = file.get_value("game", "data", {})
	return kept if kept is Dictionary and CHAPTERS.has(kept.get("chapter", "")) else {}


## The game played last, or nothing.
static func latest() -> String:
	var best := ""
	var newest := 0.0
	for id: String in SLOTS + [TEST]:
		var when: float = peek(id).get("when", 0.0)
		if when > newest:
			newest = when
			best = id
	return best


static func title(id: String) -> String:
	return "Mundo de prueba" if id == TEST else "Partida %d" % (SLOTS.find(id) + 1)


static func summary(id: String) -> String:
	var kept := peek(id)
	if kept.is_empty():
		return title(id) + "  -  vacía"
	return "%s  -  %s, %d min" % [title(id), CHAPTERS[kept.chapter], int(kept.get("seconds", 0.0) / 60.0)]


static func start(id: String, chapter: String) -> void:
	slot = id
	data = {"chapter": chapter, "town": TOWN_OF[chapter], "seconds": 0.0, "found": [], "worn": {}}
	if id == TEST:
		inherit_wardrobe()
	wake()
	write()


static func open(id: String) -> void:
	slot = id
	data = peek(id)
	if not Levels.TOWNS.has(data.get("town", "")):
		data.town = TOWN_OF[data.chapter]
	if is_story() and data.get("done", false):
		data.done = false
		data.part = 0 if NEXT.has(data.town) else Homecoming.Part.EXPLORE
		data.town = NEXT.get(data.town, data.town)
	wake()


## Back to the title: the next game must not find anything of this one.
static func close() -> void:
	slot = ""
	data = {}
	wake()


static func inherit_wardrobe() -> void:
	var file := ConfigFile.new()
	if file.load(OLD_WARDROBE) != OK:
		return
	data.found = file.get_value("wardrobe", "found", [])
	for piece: String in Garments.SLOTS:
		if file.has_section_key("worn", piece):
			data.worn[piece] = file.get_value("worn", piece)


## What outlives a scene, set before the world of this game loads.
static func wake() -> void:
	Wardrobe.restore(data.get("found", []), data.get("worn", {}))
	Person.met = data.get("met", {}).duplicate()


static func is_story() -> bool:
	return data.get("chapter", "") == "infancia"


## Abilities go first, so that what was already found is not lying in the town again.
static func give(player: Player) -> void:
	for id: String in ["Magnet", "Energy"]:
		var kept: Dictionary = data.get(id.to_lower(), {})
		if kept.get("owned", false):
			var ability := player.get_node(id)
			ability.owned = true
			if kept.has("pole"):
				ability.pole = kept.pole
			ability.equip.call_deferred(kept.get("equipped", true))
	var fishing: Fishing = player.get_node("Fishing")
	fishing.caught = data.get("caught", {}).duplicate()
	fishing.basket = data.get("basket", {}).duplicate()


static func place(player: Player) -> void:
	if data.has("at"):
		player.global_position = data.at
		player.last_safe = data.at
	var combat := player.get_node("Combat")
	combat.health = clampi(data.get("health", combat.TOTAL), 1, combat.TOTAL)
	combat.life_circle.show_health.call_deferred(combat.health, combat.TOTAL)
	var eye := player.get_node("TimeEye")
	for kind: String in data.get("carried", []):
		var relic: Relic = RELIC.instantiate()
		relic.kind = kind
		Levels.room().add_child(relic)
		relic.global_position = player.global_position
		eye.take(relic)


static func capture() -> void:
	var levels := Levels.main
	if not is_instance_valid(levels) or not is_instance_valid(levels.level) or is_story():
		return
	var player := levels.player
	var combat := player.get_node("Combat")
	if not levels.travelling and not combat.dead:
		data.town = levels.town
		data.at = levels.inside.global_position + Vector3(0, 0.1, 1.0) if levels.inside else player.last_safe
		data.health = combat.health
	var magnet: Magnet = player.get_node("Magnet")
	var energy: Energy = player.get_node("Energy")
	var fishing: Fishing = player.get_node("Fishing")
	var eye := player.get_node("TimeEye")
	data.magnet = {"owned": magnet.owned, "equipped": magnet.equipped, "pole": magnet.pole}
	data.energy = {"owned": energy.owned, "equipped": energy.equipped}
	data.caught = fishing.caught.duplicate()
	data.basket = fishing.basket.duplicate()
	data.carried = [eye.held, eye.shield].filter(func(relic: Relic) -> bool: return relic != null).map(func(relic: Relic) -> String: return relic.kind)
	data.found = Wardrobe.found.keys()
	data.worn = Wardrobe.worn.duplicate()
	data.met = Person.met.duplicate()


static func save() -> bool:
	if slot == "":
		return false
	capture()
	return write()


## Written aside first, so a game cut in the middle never spoils the file.
static func write() -> bool:
	data.when = Time.get_unix_time_from_system()
	var file := ConfigFile.new()
	file.set_value("game", "data", data)
	if file.save(path(slot) + ".new") != OK:
		return false
	return DirAccess.rename_absolute(path(slot) + ".new", path(slot)) == OK
