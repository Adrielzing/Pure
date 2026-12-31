class_name Library
## What each book says. Two pages show at a time; "fish" draws one of Fish.SPECIES, or of Gifts.ICONS, at the foot of
## the page.

const BOOKS := {
	"pescador": {
		"title": "Diario del Pescador", "cover": Color("28507e"), "icon": "lucio",
		"pages": [
			{"title": "Diario del Pescador", "text": "Si encontraste este libro, es que ya cruzaste el lago.\n\nAquí anoté todo lo que el agua me enseñó.", "fish": "trucha"},
			{"title": "Las sombras", "text": "Mira el agua antes de lanzar. Cada sombra es un pez, y las grandes dan pelea.\n\nLanza cerca, nunca encima: se asustan.", "fish": "bagre"},
			{"title": "La paciencia", "text": "El corcho tiembla una, dos, hasta tres veces. Eso no es nada.\n\nCuando se hunda de golpe, ¡ahí sí!", "fish": "carpa"},
			{"title": "La pelea", "text": "Cuando el pez tire fuerte, suelta. Cuando descanse, jala.\n\nPerdí muchos hilos antes de aprenderlo.", "fish": "lucio"},
			{"title": "La sombra dorada", "text": "La vi tres veces, y tres veces fue un pez distinto.\n\nJuraría que depende de la época de la caña.", "fish": "caballero"},
			{"title": "Cuando hiela", "text": "Una mañana el lago amaneció de cristal. Abrí un hoyo y salió un pez frío como la luna.\n\nNadie me creyó.", "fish": "hielo"},
		],
	},
	"abuela": {
		"title": "Cuaderno de la abuela", "cover": Color("2a6a72"), "icon": "guante",
		"pages": [
			{"title": "Para quien venga", "text": "Hubo cuatro dones, y cuatro familias que los cuidaban.\n\nEste cuaderno es de la nuestra.", "fish": "guante"},
			{"title": "El guante", "text": "Muestra las piezas de las cosas y deja cambiarlas: color, tamaño, materia.\n\nNo crea nada. Solo reordena.", "fish": "manzana"},
			{"title": "De mano en mano", "text": "Fue de mi madre, y antes de la suya. Nadie lo eligió.\n\nSe hereda, como la nariz.", "fish": "arbol"},
			{"title": "Lo que no supe", "text": "Cambiar es fácil. Devolver, no.\n\nUna vez volví agua un jarrón. Todavía lo extraño.", "fish": "hielo"},
			{"title": "Los otros tres", "text": "Un ojo, unas piedras y un destello. Eran de otras casas.\n\nHoy nadie sabe dónde están.", "fish": "ojo_cerrado"},
			{"title": "Si ahora es tuyo", "text": "No preguntes qué puede hacer.\n\nPregunta para qué.", "fish": "guante"},
		],
	},
	"hermano": {
		"title": "PRIVADO", "cover": Color("3a5a9a"), "icon": "hielo",
		"pages": [
			{"title": "PRIVADO", "text": "Si estás leyendo esto, peque, me debes una manzana.", "fish": "manzana"},
			{"title": "Lo que volví hielo", "text": "1. La sopa.\n2. El balde.\n3. Un pedazo de lago.\n4. La sopa, otra vez.", "fish": "sopa"},
			{"title": "Lo que pude devolver", "text": "(Esta página está vacía.)", "fish": "ojo_cerrado"},
			{"title": "Lo de hoy", "text": "Peque vio las piezas a la primera. Yo tardé un año.\n\nNo se lo dije. Me dio un poco de envidia, y mucho orgullo.", "fish": "guante"},
		],
	},
	"recetas": {
		"title": "Recetas de mamá", "cover": Color("a83a44"), "icon": "pan",
		"pages": [
			{"title": "Pan del valle", "text": "Harina, agua, sal y no abrir el horno cada cinco minutos.\n\nLo digo por alguien.", "fish": "pan"},
			{"title": "Sopa de trucha", "text": "Una trucha, dos papas y una cebolla.\n\nSi está congelada, preguntar quién fue.", "fish": "sopa"},
			{"title": "Tarta de manzana", "text": "Seis manzanas. Sirven de cualquier forma, menos en agua.", "fish": "manzana"},
			{"title": "Para días tristes", "text": "Pan caliente y alguien al lado.\n\nNo hace falta hablar.", "fish": "pan"},
		],
	},
	"ojo": {
		"title": "El Ojo del Tiempo", "cover": Color("5a3a86"), "icon": "ojo",
		"pages": [
			{"title": "El Ojo del Tiempo", "text": "Este dibujo es copia de otro más viejo.\n\nEl original ya no existe.", "fish": "ojo"},
			{"title": "Lo que muestra", "text": "Cada objeto tuvo otras vidas.\n\nEl Ojo deja ver lo que fue, y también lo que será.", "fish": "espada"},
			{"title": "La rama", "text": "Esta rama fue espada en otra época. En otra será luz.\n\nEl Ojo la trae de vuelta, por un rato.", "fish": "rama"},
			{"title": "Quién lo cuidaba", "text": "Una familia del norte. Dicen que dormían poco.\n\nVeían demasiado.", "fish": "ojo"},
			{"title": "Perdido", "text": "Una noche el Ojo se cerró. En la mañana ya no estaba.\n\nEllos tampoco.", "fish": "ojo_cerrado"},
			{"title": "Nota al margen", "text": "Si lo encuentras cerrado, no lo fuerces.\n\nSe abre cuando hay algo que ver.", "fish": "ojo_cerrado"},
		],
	},
	"iman": {
		"title": "Las piedras que llaman", "cover": Color("7a4a34"), "icon": "iman",
		"pages": [
			{"title": "Las piedras", "text": "Dos piedras engarzadas, una roja y una azul.\n\nParecen joyas. No lo son.", "fish": "iman"},
			{"title": "Roja y azul", "text": "Una llama al metal. La otra lo aleja.\n\nJuntas se pelean, como hermanos.", "fish": "iman_azul"},
			{"title": "Lo que pesa más", "text": "Si el hierro no se mueve, te mueves tú.\n\nQue nadie diga que no avisé.", "fish": "espada"},
			{"title": "Quién las cuidaba", "text": "Una familia de herreros del desierto.\n\nLevantaban puentes sin tocarlos.", "fish": "iman"},
			{"title": "Perdidas", "text": "El taller ardió. Entre las cenizas apareció todo.\n\nTodo, menos las piedras.", "fish": "ojo_cerrado"},
			{"title": "Nota del granero", "text": "De noche, los clavos apuntan al este.\n\nAlgo los llama todavía.", "fish": "iman"},
		],
	},
	"destello": {
		"title": "El Destello", "cover": Color("b8842c"), "icon": "destello",
		"pages": [
			{"title": "El Destello", "text": "Un sol del tamaño de una nuez.\n\nCabe en la mano y no quema. Casi.", "fish": "destello"},
			{"title": "Cómo se llena", "text": "Bebe la luz de un fuego, de un farol o del mediodía.\n\nDespués la suelta de golpe.", "fish": "destello"},
			{"title": "Quién lo cuidaba", "text": "Una familia de fareros.\n\nGuiaban barcos sin encender el faro.", "fish": "destello"},
			{"title": "Perdido", "text": "La última farera subió esta colina con él.\n\nSe vio una luz enorme. Nadie bajó.", "fish": "ojo_cerrado"},
			{"title": "Por eso está aquí", "text": "Dejo este libro donde pasó.\n\nSi vuelve a brillar, que alguien lo anote.", "fish": "arbol"},
		],
	},
}
