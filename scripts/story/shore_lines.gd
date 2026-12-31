class_name ShoreLines
## The carp hangs between them. He says that eating it gives it a reason; the small one is not so sure.

const HIM := StoryScene.HIM
const YOU := StoryScene.YOU

const PARTS := [
	{"say": [[HIM, "¡Ja! Mira lo que saqué."], [YOU, "¡No puede respirar!"], [HIM, "Es un pez, peque. No exageres."]]},
	{"say": [[HIM, "¿Sabes qué era este pez hace un rato? Nada. Daba vueltas en el agua."], [HIM, "Hoy me lo como, y por fin existe para algo. Le estoy dando una razón."]],
		"ask": {"id": "gracias", "text": "Debería darme las gracias. ¿O no?", "options": [
			["Él no te lo pidió", [[HIM, "Las cosas no piden. Las cosas sirven."]]],
			["Ya tenía una razón", [[HIM, "¿Cuál? ¿Dar vueltas? Eso no es una razón. Es perder el tiempo."]]],
			["...", [[HIM, "Eso pensé."]]],
		]}},
	{"say": [[YOU, "Con la pelota dijiste que primero uno está, y después le encuentran un para qué."], [HIM, "Exacto. Y a este se lo encontré yo."], [HIM, "El que agarra la cosa decide para qué es."]]},
	{"say": [[YOU, "Pero la pelota no respira."], [HIM, "..."]],
		"ask": {"id": "respira", "text": "¿Y eso qué cambia?", "options": [
			["Que le duele", [[HIM, "A mí me duele el hambre. Y la caña la tengo yo."]]],
			["Que quiere irse", [[HIM, "Querer no le sirve de nada. Está en mi anzuelo."]]],
			["No lo sé", [[HIM, "Entonces no discutas lo que no sabes."]]],
		]}},
	{"say": [[HIM, "Así funciona todo. El grande le da un propósito al pequeño."], [YOU, "¿Y a ti quién te lo da?"], [HIM, "A mí nadie. Yo soy el que pesca."]]},
	{"say": [],
		"ask": {"id": "dueño", "text": "¿O quieres que te busque uno a ti también?", "options": [
			["Yo no soy tuyo", [[HIM, "Eres mi peque. Es casi lo mismo."]]],
			["Lo busco yo", [[HIM, "Suerte. Al que busca mucho, alguien lo encuentra primero."]]],
			["¿Y si te pescan a ti?", [[HIM, "..."], [HIM, "No hay nadie más grande que yo."]]],
		]}},
	{"say": [[YOU, "Ya no se mueve."], [HIM, "¿Ves? Ya está cumpliendo."], [HIM, "Vamos. Se nos apaga el fuego."]]},
]
