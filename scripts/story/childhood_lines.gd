class_name ChildhoodLines
## What the two brothers say while they play. Every part is said by whoever has the ball, before throwing it:
## the even ones belong to the older one and the odd ones to the player.

const HIM := StoryScene.HIM
const YOU := StoryScene.YOU

const PARTS := [
	{"say": [[HIM, "¡Eh, peque! ¿Manos listas?"], [HIM, "Ponte donde caiga y agárrala cuando el aro se cierre. ¡Ahí va!"]]},
	{"say": [[HIM, "¡Eso! Ahora devuélvemela."]]},
	{"say": [[HIM, "Oye... ¿para qué sirve esta pelota?"], [YOU, "¡Para jugar!"], [HIM, "Ya. ¿Y de noche, cuando nadie juega con ella?"]]},
	{"say": [[YOU, "De noche está en el baúl."]],
		"ask": {"id": "noche", "text": "Pero ahí no sirve para nada. ¿Sigue siendo una pelota?", "options": [
			["Sí, es la misma", [[HIM, "Entonces no le hace falta servir para ser."]]],
			["No, es solo cuero", [[HIM, "Entonces cada mañana la hacemos pelota otra vez. Qué trabajo."]]],
			["Está esperando", [[HIM, "Esperando... Como si supiera que vamos a volver."]]],
		]}},
	{"say": [[HIM, "Dicen que todo existe para algo. La silla, para sentarse. El martillo, para clavar."], [YOU, "¿Y las piedras?"], [HIM, "Las piedras... Oye, esa es trampa."]]},
	{"say": [[YOU, "Una piedra no sabe para qué es. Y ahí está, tan tranquila."], [HIM, "Primero está. Y después llega alguien y le encuentra un para qué."]]},
	{"say": [[HIM, "Mira esta costura. Antes de ser pelota fue un saco de harina."]]},
	{"say": [],
		"ask": {"id": "saco", "text": "Le cambiaron el propósito. ¿Sigue siendo la misma cosa?", "options": [
			["Es otra cosa", [[HIM, "Entonces lo que somos depende de lo que hacemos."]]],
			["Es la misma", [[HIM, "Entonces hay algo en ella que no cambia, haga lo que haga."]]],
			["Es las dos", [[HIM, "Las dos... Eso no se me había ocurrido."]]],
		]}},
	{"say": [[HIM, "¿Y si algo no sirve para nada? ¿Debería existir?"], [YOU, "¿Quién decide si sirve?"], [HIM, "..."], [HIM, "Haces unas preguntas muy grandes para tu tamaño."]]},
	{"say": [],
		"ask": {"id": "yo", "text": "Y tú, peque, ¿para qué existes?", "options": [
			["Para jugar contigo", [[HIM, "Ja. Pues hoy estás cumpliendo de sobra."]]],
			["Todavía no lo sé", [[HIM, "Yo tampoco sé para qué estoy yo. Y aquí estamos los dos."]]],
			["¿Tiene que ser para algo?", [[HIM, "No lo sé. Pero guárdate esa pregunta. Vale más que una respuesta."]]],
		]}},
	{"say": [[HIM, "Venga, la última. ¡Esta va bien alta!"]]},
]
const MISSED := ["¡Casi! Agárrala justo cuando el aro se cierre.", "¡Se te escapó! Ve por ella, no muerde.", "¡Uy! Corre, que se va."]
const FAR := ["¡Eso iba para mí, no para la cerca!", "¡Qué fuerza! Ya voy, ya voy.", "Un poco más y la mandas al río."]
