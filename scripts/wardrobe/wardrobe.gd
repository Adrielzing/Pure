class_name Wardrobe
## What has been found and what is worn. Saves keeps it with the rest of the game.

const START := {"head": "", "cape": "capa_viajero", "scarf": "bufanda_roja"}
## The scarf also hides the neck, so there is always one.
const NEEDED := ["scarf"]

static var found := {}
static var worn := {}


static func prepare() -> void:
	if worn.is_empty():
		restore([], {})


static func restore(kept: Array, wearing: Dictionary) -> void:
	found = {}
	worn = START.duplicate()
	for id: String in START.values() + kept:
		if Garments.ALL.has(id):
			found[id] = true
	for slot: String in worn:
		var id: String = wearing.get(slot, worn[slot])
		if (id == "" and not NEEDED.has(slot)) or found.has(id):
			worn[slot] = id


static func find(id: String) -> void:
	found[id] = true
	Saves.save()


static func wear(id: String) -> void:
	worn[Garments.ALL[id].slot] = id
	Saves.save()


## What can go in a slot: what was found, and nothing at all.
static func choices(slot: String) -> Array:
	var list := Garments.of_slot(slot).filter(func(id: String) -> bool: return found.has(id))
	return list if NEEDED.has(slot) else [""] + list


static func change(slot: String, step: int) -> void:
	var list := choices(slot)
	worn[slot] = list[wrapi(list.find(worn[slot]) + step, 0, list.size())]
	Saves.save()
