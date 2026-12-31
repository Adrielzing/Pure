class_name Garments
## Everything the traveler can wear and where each thing is hidden. What has no town is worn from the start.
## How loose a hat sits goes from 0 to 1; bend is how much its tip sways.
## The colors of a cape are its cloth, folds, shine, lining and hem.

const SLOTS := {"head": "Cabeza", "cape": "Capa", "scarf": "Bufanda"}
## Same order as the sheet drawn by tools/make_garments_art.gd.
const HATS: Array[String] = ["banda", "paja", "flores", "gorro", "turbante", "mago", "gafas", "corona"]
const HAT := Vector2i(32, 54)
const HEADROOM := 14
const SHEET := preload("res://art/wardrobe/hats.png")

const ALL := {
	"banda": {"slot": "head", "loose": 0.1, "bend": 0.0, "name": "Banda del valiente", "about": "Roja, apretada y con placa. Da ganas de correr.", "town": "aldea", "place": "calle", "at": Vector3(-6.8, 0, 5.8)},
	"paja": {"slot": "head", "loose": 1.0, "bend": 0.0, "name": "Sombrero de paja", "about": "Don Beto tiene uno igual. Este huele menos a pescado.", "town": "lago", "place": "calle", "at": Vector3(14.8, 0, 6.0)},
	"flores": {"slot": "head", "loose": 0.5, "bend": 0.0, "name": "Corona de flores", "about": "Nunca se marchita. Nadie sabe por qué.", "town": "cerezo", "place": "calle", "at": Vector3(-14.0, 0, 3.0)},
	"gorro": {"slot": "head", "loose": 0.4, "bend": 0.5, "name": "Gorro de nieve", "about": "Con pompón y orejeras. El frío ni se entera de ti.", "town": "nevado", "place": "calle", "at": Vector3(-14.0, 0, 3.0)},
	"turbante": {"slot": "head", "loose": 0.35, "bend": 0.35, "name": "Turbante del oasis", "about": "Fresco de día, abrigado de noche y elegante siempre.", "town": "desierto", "place": "calle", "at": Vector3(6.8, 0, 6.0)},
	"mago": {"slot": "head", "loose": 0.85, "bend": 1.0, "name": "Sombrero de hechicero", "about": "No da poderes. Pero nadie tiene que saberlo.", "town": "cerezo", "place": "biblioteca"},
	"gafas": {"slot": "head", "loose": 0.15, "bend": 0.0, "name": "Gafas de forja", "about": "Protegen de las chispas y de las miradas.", "town": "fragua", "place": "calle", "at": Vector3(-10.8, 0, 5.6)},
	"corona": {"slot": "head", "loose": 0.75, "bend": 0.0, "name": "Corona olvidada", "about": "Era de alguien importante. Ahora es tuya.", "town": "ruinas", "place": "ruina"},
	"capa_viajero": {"slot": "cape", "name": "Capa del viajero", "about": "La de siempre. Ha visto más caminos que tú.", "colors": ["209089", "175a70", "52c9a0", "153f61", "f2bd52"]},
	"capa_carmesi": {"slot": "cape", "name": "Capa carmesí", "about": "Se quedó en la taberna una noche de fiesta.", "colors": ["b82c40", "7a1c42", "e8605a", "4c1838", "f2bd52"], "town": "aldea", "place": "taberna"},
	"capa_olas": {"slot": "cape", "name": "Capa de olas", "about": "Se mueve como el agua, aunque no haya viento.", "colors": ["2f74c8", "2454a0", "8fdcf0", "183a78", "f4fbff"], "pattern": "waves", "town": "lago", "place": "pescador"},
	"capa_petalos": {"slot": "cape", "name": "Capa de pétalos", "about": "Cosida con la primavera del pueblo de los cerezos.", "colors": ["f08cb0", "c45c94", "ffc4d8", "8c4080", "fff0f4"], "pattern": "petals", "town": "cerezo", "place": "taller"},
	"capa_noche": {"slot": "cape", "name": "Capa de la noche", "about": "Si miras bien, las estrellas parpadean.", "colors": ["34307c", "231e5a", "5a58b8", "18143c", "a8b4ff"], "pattern": "stars", "town": "nevado", "place": "biblioteca"},
	"capa_real": {"slot": "cape", "name": "Capa del sultán", "about": "Púrpura y oro. Pesa un poco, impresiona bastante.", "colors": ["7c3aa0", "562478", "b070d0", "3a1858", "ffd35a"], "pattern": "stripes", "town": "desierto", "place": "hogar"},
	"capa_brasas": {"slot": "cape", "name": "Capa de brasas", "about": "El borde sigue ardiendo. Calma, no quema.", "colors": ["3a2c38", "261c2a", "6a4448", "1c1420", "ff8a30"], "pattern": "embers", "town": "fragua", "place": "taller"},
	"capa_rota": {"slot": "cape", "name": "Capa del último", "about": "Rota, pero sigue volando. Como el pueblo.", "colors": ["6c6a80", "4a4860", "9896a8", "302e44", "4a4860"], "pattern": "torn", "town": "ruinas", "place": "calle", "at": Vector3(15.2, 0, 6.0)},
	"bufanda_roja": {"slot": "scarf", "name": "Bufanda roja", "about": "Tejida en casa. No se cambia por nada. O sí.", "colors": ["681a49", "c7303f", "f5654a", "ffb278"]},
	"bufanda_mostaza": {"slot": "scarf", "name": "Bufanda mostaza", "about": "La tejió la abuela Rosa. Dice que comas.", "colors": ["7a3a20", "c8822a", "f0b03a", "ffe49a"], "town": "aldea", "place": "hogar"},
	"bufanda_hielo": {"slot": "scarf", "name": "Bufanda de escarcha", "about": "Fría al tacto y calentita por dentro.", "colors": ["2f4a8c", "5a9cd8", "a8e4f6", "ffffff"], "town": "nevado", "place": "taberna"},
	"bufanda_sombra": {"slot": "scarf", "name": "Bufanda de sombra", "about": "Para llegar sin que te oigan. O para verte mejor.", "colors": ["100c1c", "2a2440", "4a4468", "7a74a0"], "town": "fragua", "place": "hogar"},
}
## Where the chest stands in each kind of room.
const ROOMS := {"hogar": Vector3(3.6, 0, 1.6), "taberna": Vector3(-2.4, 0, 1.2), "pescador": Vector3(-3.6, 0, 1.6), "biblioteca": Vector3(-4.0, 0, -1.6), "taller": Vector3(4.0, 0, -1.2), "ruina": Vector3(-4.0, 0, 1.2)}

static var icons := {}


static func of_slot(slot: String) -> Array:
	return ALL.keys().filter(func(id: String) -> bool: return ALL[id].slot == slot)


static func colors(id: String) -> Array[Color]:
	var list: Array[Color] = []
	for code: String in ALL[id].colors:
		list.append(Color(code))
	return list


static func icon(id: String) -> Texture2D:
	if not icons.has(id):
		match ALL[id].slot:
			"head": icons[id] = hat_icon(id)
			"cape": icons[id] = cape_icon(id)
			"scarf": icons[id] = scarf_icon(id)
	return icons[id]


static func hat_icon(id: String) -> Texture2D:
	var cell := SHEET.get_image().get_region(Rect2i(HAT.x * 2 if id == "banda" else 0, HATS.find(id) * HAT.y, HAT.x, HAT.y))
	var used := cell.get_used_rect()
	var image := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	cell.convert(Image.FORMAT_RGBA8)
	image.blit_rect(cell, used, (Vector2i(32, 32) - used.size) / 2)
	if id == "banda":
		image.fill_rect(Rect2i(7, 18, 3, 7), Color("a82c4c"))
		image.fill_rect(Rect2i(10, 18, 3, 5), Color("d23a44"))
	return ImageTexture.create_from_image(image)


static func cape_icon(id: String) -> Texture2D:
	var tones := colors(id)
	var image := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	for y in range(5, 28):
		var half := 5 + (y - 5) / 3
		for x in range(-half, half):
			var fold := posmod(x + 1, 6)
			image.set_pixel(16 + x, y, tones[4] if y == 27 or y == 5 else (tones[1] if fold == 0 else (tones[2] if fold == 3 and y % 9 < 6 else tones[0])))
	return ImageTexture.create_from_image(image)


static func scarf_icon(id: String) -> Texture2D:
	var tones := colors(id)
	var image := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	for x in range(6, 26):
		for y in range(9, 15):
			image.set_pixel(x, y, tones[3] if y == 9 else (tones[2] if y < 13 else tones[1]))
	for y in range(15, 27):
		for x in range(8, 14):
			image.set_pixel(x, y, tones[2] if x < 11 else (tones[1] if x < 13 else tones[0]))
	return ImageTexture.create_from_image(image)
