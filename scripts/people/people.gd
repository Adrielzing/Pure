class_name People
## Who lives where and what they have to say. "topics" are what can be asked; "again" greets whoever comes back.
## A line may hold {peces}, {total}: how many kinds of fish were caught, and how many there are.

## Same order as the sheet drawn by tools/make_people_art.gd.
const ROWS: Array[String] = ["rosa", "tito", "marta", "beto", "lia", "noa", "amir", "bruna", "eco", "mama", "papa", "hermano", "olmo", "vera", "nico", "flora"]
const ALL := {
	"rosa": {
		"name": "Abuela Rosa", "town": "aldea", "place": "calle", "at": Vector3(-1.5, 0, 4.8), "voice": 1.05,
		"first": ["¡Ay, por fin alguien joven! Ven, acércate, que no muerdo.", "Soy Rosa. Llevo aquí más años que ese puente."],
		"again": ["¿Ya comiste? Tienes cara de no haber comido."],
		"topics": [
			{"ask": "La fogata", "say": ["Frota el pedernal rápido, de un lado a otro. Si paras, se enfría.", "Y saca la comida cuando esté doradita. Ni antes ni después, que después es carbón."]},
			{"ask": "La aldea", "say": ["Antes esto era pura calma. Un día aparecieron esos portales y ahora entra y sale cada bicho...", "Pero las casas siguen abiertas. Pasa sin tocar, aquí todos somos familia."]},
			{"ask": "Tus recuerdos", "say": ["De niña vi un caballero cruzar la plaza. Brillaba como si fuera de otro tiempo.", "Nadie me creyó. Tú sí me crees, ¿verdad?"]},
		],
	},
	"tito": {
		"name": "Tito", "town": "aldea", "place": "calle", "at": Vector3(1.5, 0, 3.5), "voice": 1.6,
		"first": ["¡Hala! ¿Ese guante es de verdad? ¿Puedo probarlo? ¿Porfa?", "Yo soy Tito. De grande voy a ser héroe. O panadero."],
		"again": ["¡Volviste! ¿Rompiste algo hoy?"],
		"topics": [
			{"ask": "El guante", "say": ["Un día vi una cajita hacerse ENORME. ¡Pum! Se rompió todo alrededor.", "Mi mamá dice que no lo hagas cerca de las ventanas. Yo digo que sí."]},
			{"ask": "Los monstruos", "say": ["A los morados les gusta saltar. Si les cae una caja gigante encima, ya no saltan.", "Yo no les tengo miedo. Bueno, solo de noche."]},
			{"ask": "Un secreto", "say": ["Si haces el puente de hielo, ¡te deslizas!", "No le digas a la abuela Rosa que yo te conté."]},
		],
	},
	"marta": {
		"name": "Marta", "town": "aldea", "place": "taberna", "light": 0.4, "at": Vector3(-3.55, 0.42, -1.6), "voice": 1.15,
		"first": ["¡Pasa, pasa a la Taberna del Arroyo! Aquí nadie se va con sed.", "Soy Marta. Yo sirvo, tú descansas. Ese es el trato."],
		"again": ["¿Lo de siempre? Siéntate, que hoy está tranquilo."],
		"topics": [
			{"ask": "Qué hay de beber", "say": ["Jugo de manzana en la barra y chocolate en la mesa. Cada trago te devuelve fuerzas.", "Si vacías la taza, dame un minuto y te la relleno."]},
			{"ask": "La chimenea", "say": ["Está apagada, sí. El pedernal lo tienes tú, ¿no?", "Enciéndela, que así los clientes se quedan más rato."]},
			{"ask": "Rumores", "say": ["Dicen que en el lago hay sombras doradas. Peces que cambian con la época de la caña.", "También dicen que mi chocolate es el mejor. Eso sí es verdad."]},
		],
	},
	"beto": {
		"name": "Don Beto", "town": "lago", "place": "calle", "at": Vector3(-2.0, 0, 2.2), "voice": 0.72,
		"first": ["Shhh... que se asustan.", "Beto, pescador. El lago y yo nos entendemos desde hace cuarenta años."],
		"again": ["Hoy el agua está buena. Llevas {peces} de {total} clases de pez, según mis cuentas."],
		"topics": [
			{"ask": "Cómo pescar", "say": ["Lanza cerca de la sombra, nunca encima. Y espera a que el corcho se hunda de golpe.", "Cuando tire fuerte, suelta. Cuando descanse, jala. Así también se arreglan los matrimonios."]},
			{"ask": "El bote", "say": ["Es de madera, por eso flota. Un gracioso me lo volvió de piedra una vez...", "Todavía lo oigo hacer glu, glu, glu."]},
			{"ask": "Tu cabaña", "say": ["Entra cuando quieras. En la mesa está mi diario, ahí lo anoté todo.", "Y hay té de menta. No te lo acabes. Bueno, sí, acábatelo."]},
		],
	},
	"lia": {
		"name": "Lía", "town": "cerezo", "place": "biblioteca", "at": Vector3(1.9, 0, -0.6), "voice": 1.3,
		"first": ["¡Oh! Alguien que lee. Digo... una visita. Perdón, casi nunca entra nadie.", "Soy Lía. Cuido los libros, y ellos me cuidan a mí."],
		"again": ["Puedes hablar bajito, los libros duermen."],
		"topics": [
			{"ask": "Las épocas", "say": ["Cada reliquia recuerda varias vidas. Una rama fue espada una vez, y en otro tiempo será luz.", "El Ojo te deja verlas. Mira bien antes de elegir."]},
			{"ask": "La abstracción", "say": ["Es simple y es enorme: una cosa es lo que es, más sus propiedades.", "Cambia una sola, el material o el tamaño, y el mundo tiene que arreglárselas."]},
			{"ask": "Un libro", "say": ["Mi favorito trata de un pueblo que se quemó y volvió a florecer.", "Le falta la última página. Quizá la escribas tú."]},
		],
	},
	"noa": {
		"name": "Noa", "town": "nevado", "place": "calle", "at": Vector3(-5.0, 0, 2.0), "voice": 1.22,
		"first": ["¡B-buenas! No es que tenga frío. Es que v-vibro.", "Me llamo Noa. Vigilo la nieve. No se ha movido en todo el día."],
		"again": ["¡Sigues de una pieza! Aquí eso es buena noticia."],
		"topics": [
			{"ask": "El frío", "say": ["Hay una fogata aquí cerca. Si la enciendes te debo la vida, y un dedo del pie.", "Y en la posada hay chimenea. Ese lugar es el cielo."]},
			{"ask": "El hielo", "say": ["El agua congelada se cruza caminando, pero ojo: resbala.", "Si la vuelves líquida contigo encima... bueno, yo ya aprendí."]},
			{"ask": "Los golems", "say": ["Lanzan carámbanos de tres en tres. Cúbrete o muévete, pero no te quedes mirando.", "Yo me quedé mirando."]},
		],
	},
	"amir": {
		"name": "Amir", "town": "desierto", "place": "calle", "at": Vector3(1.5, 0, -2.0), "voice": 0.86,
		"first": ["¡Ey, tú! ¡Tengo lo que buscas! ... Mentira, hoy no tengo nada. Se lo llevó el viento.", "Amir, comerciante. Algún día volverá mi camello."],
		"again": ["¿Has visto un camello? Responde al nombre de Ernesto."],
		"topics": [
			{"ask": "El oro", "say": ["Convertir cosas en oro no te hace rico. Pesa, no flota y nadie te da cambio.", "Eso sí, un barril de oro no lo rompe ni un caballero."]},
			{"ask": "El imán", "say": ["Lo de hierro responde al imán: cajas, puertas, puentes enteros.", "Si algo no se mueve, te mueves tú. ¡Negocio redondo!"]},
			{"ask": "Los escorpiones", "say": ["Se meten bajo la arena y salen justo donde estás. Muy maleducados.", "Mira el bulto en el suelo y apártate."]},
		],
	},
	"bruna": {
		"name": "Bruna", "town": "fragua", "place": "taller", "at": Vector3(-0.9, 0, -0.3), "voice": 0.95,
		"first": ["Cuidado con el yunque, que está caliente. Y conmigo también.", "Bruna. Si es de metal, lo arreglo. Si no, lo hago de metal."],
		"again": ["Habla rápido, que el hierro no espera."],
		"topics": [
			{"ask": "Romper cosas", "say": ["La madera cae con tres golpes y el hielo con uno. Piedra, hierro y oro, olvídalo.", "Y no le pegues a algo duro con una rama. Pierde la rama."]},
			{"ask": "El fuego", "say": ["Sin fuego no hay herrería. Enciende la chimenea y verás cómo cambia esto.", "Con esa luz también puedes cargar energía en la mano. Impresiona bastante."]},
			{"ask": "Los caballeros", "say": ["Llevan el escudo imantado. De frente, ni lo intentes.", "Rodéalos, o usa el imán. Todo metal tiene su punto débil."]},
		],
	},
	"eco": {
		"name": "Eco", "town": "ruinas", "place": "calle", "at": Vector3(0.6, 0, -2.0), "voice": 1.0,
		"first": ["...¿Hola? ¿Hay alguien? Ah. Eres real.", "Me dicen Eco. Fui el último en salir y el primero en volver."],
		"again": ["Volviste. Casi nadie vuelve."],
		"topics": [
			{"ask": "Qué pasó aquí", "say": ["Algo pequeño se hizo grande demasiado rápido. Una noche, nada más.", "Desde entonces mido bien lo que toco. Tú deberías también."]},
			{"ask": "Por qué te quedas", "say": ["Alguien tiene que recordar dónde estaba cada puerta.", "Allí, la panadería. Allá, la escuela. Aquí, yo."]},
			{"ask": "La última casa", "say": ["Una sola quedó en pie. Dentro todavía arde un fuego.", "Entra a calentarte. A las casas les gusta que las visiten."]},
		],
	},
	"mama": {
		"name": "Mamá", "town": "valle", "place": "familia", "at": Vector3(-0.7, 0, -1.9), "voice": 1.18,
		"first": ["¿Ya te aburriste? Hay cuadernos por toda la casa. Alguno hasta tiene letra bonita."],
		"again": ["No te alejes mucho, peque. Y no dejes la puerta abierta."],
		"topics": [
			{"ask": "La abuela", "say": ["Escribía todo. Lo que veía, lo que soñaba y lo que se le quemaba en la cocina.", "Su cuaderno sigue encima del baúl. Nunca dejó que lo moviéramos."]},
			{"ask": "El guante", "say": ["Mi madre lo usó una sola vez delante de mí. Volvió agua un jarrón.", "Lloró toda la tarde. Desde entonces vivió en el baúl."]},
			{"ask": "Qué hay afuera", "say": ["Tu papá está con las ovejas. Don Olmo tiene la casa de los libros abierta hasta tarde.", "Y Vera siempre está en el granero, peleando con algún clavo."]},
		],
	},
	"papa": {
		"name": "Papá", "town": "valle", "place": "calle", "at": Vector3(-5.6, 0, 1.9), "voice": 0.78,
		"first": ["Mira esas ovejas. Comen, duermen y nadie les pregunta para qué existen.", "A veces las envidio."],
		"again": ["Acaríciales el lomo, no la nariz. La nariz es de ellas."],
		"topics": [
			{"ask": "Los animales", "say": ["La vaca da leche, la gallina da huevos y el cerdo... el cerdo da compañía.", "No todo tiene que servir para algo, peque."]},
			{"ask": "El guante", "say": ["Por ahora lo cuida esta casa. Un día será de tu hermano, y otro día quizá tuyo.", "Por eso me enojo. No por el lago: por lo que cuesta."]},
			{"ask": "Los otros dones", "say": ["Eran cuatro, dicen. Yo solo he visto uno.", "Pregúntale a Don Olmo. Él lee lo que los demás olvidamos."]},
		],
	},
	"hermano": {
		"name": "Tu hermano", "town": "valle", "place": "familia", "at": Vector3(-2.3, 0, -0.95), "voice": 0.88,
		"first": ["Estoy castigado hasta que se me sequen las botas. O sea, hasta el invierno.", "Ni se te ocurra leer mi cuaderno."],
		"again": ["¿Qué? Estoy pensando. Con las botas mojadas se piensa mejor."],
		"topics": [
			{"ask": "Me lo encontré", "say": ["Bueno, sí. Estaba en el baúl. Pero encontrarlo, lo encontré.", "Tuve que mover dos mantas."]},
			{"ask": "Tu cuaderno", "say": ["Es privado. Está en el escritorio, abajo de la ventana.", "...No te dije eso."]},
			{"ask": "La manzana", "say": ["Sigo pensando en ella. Era una buena manzana."]},
		],
	},
	"olmo": {
		"name": "Don Olmo", "town": "valle", "place": "biblioteca", "at": Vector3(1.9, 0, -0.6), "voice": 0.7,
		"first": ["Pasa, pasa. Los libros no muerden. Los que mordían ya los vendí.", "Tú eres de la casa del guante, ¿verdad? Tienes los ojos de tu abuela."],
		"again": ["¿Buscas algo, o dejas que algo te busque a ti?"],
		"topics": [
			{"ask": "El libro abierto", "say": ["Ese habla del Ojo. El que veía lo que las cosas fueron y lo que serán.", "Llevo treinta años leyéndolo y todavía me mira él a mí."]},
			{"ask": "Los cuatro dones", "say": ["El guante cambia. El ojo recuerda. Las piedras llaman. El destello alumbra.", "Uno está en tu casa. De los otros tres solo queda lo que hay escrito."]},
			{"ask": "Dónde están", "say": ["Perdidos. Que no es lo mismo que rotos.", "Lo que se rompe ya terminó. Lo que se pierde sigue en algún lado."]},
		],
	},
	"vera": {
		"name": "Vera", "town": "valle", "place": "taller", "at": Vector3(0.5, 0, -1.1), "voice": 1.0,
		"first": ["¡Cuidado con los clavos! Se me caen siempre para el mismo lado.", "Soy Vera. Arreglo lo que se rompe y rompo lo que no quiere arreglarse."],
		"again": ["¿Me pasas ese clavo? No, ese no. El que está huyendo."],
		"topics": [
			{"ask": "Los clavos", "say": ["De noche apuntan todos al este. Los enderezo y en la mañana, otra vez.", "Mi abuelo decía que las piedras los llaman."]},
			{"ask": "Las piedras", "say": ["Una roja y una azul. Está todo en ese libro, en la mesa de atrás.", "Quien las tenía levantaba puentes sin sudar. Yo sudo hasta con una silla."]},
			{"ask": "El molino", "say": ["Gira aunque no haya viento. Le puse aceite y ahora gira más.", "No pregunto. Muele, y con eso me basta."]},
		],
	},
	"nico": {
		"name": "Nico", "town": "valle", "place": "calle", "at": Vector3(18.6, 0, 0.0), "voice": 1.65,
		"first": ["¡Shh! Estoy vigilando la colina. ¡Una vez brilló!", "Bueno, brilló antes de que yo naciera. Pero puede volver a pasar."],
		"again": ["Nada todavía. ¿Quieres vigilar conmigo?"],
		"topics": [
			{"ask": "La colina", "say": ["Allá arriba hay un libro. Lo dejaron ahí por si la luz vuelve.", "Yo sé leer casi todo. Menos las palabras largas."]},
			{"ask": "Las gallinas", "say": ["Corren si te acercas corriendo. Si vas despacio, te miran feo y ya."]},
			{"ask": "Tu hermano", "say": ["¡Ayer convirtió mi pelota en una piedra! ¡Y no pudo volverla pelota!", "Ahora es una piedra muy redonda."]},
		],
	},
	"flora": {
		"name": "Flora", "town": "valle", "place": "calle", "at": Vector3(8.4, 0, 2.2), "voice": 1.25,
		"first": ["¡Hola, corazón! No me pises las zanahorias, que están creciendo.", "Soy Flora. Aquí todo es verde porque yo se lo pido por favor."],
		"again": ["¿Ves esas hojitas? Ayer no estaban. ¡Eso sí que es un don!"],
		"topics": [
			{"ask": "El huerto", "say": ["Zanahorias, repollos y paciencia. Lo último es lo que más tarda en crecer."]},
			{"ask": "El valle", "say": ["Por aquí no pasa nadie, y por eso está todo tan verde.", "Los caminos importantes van por otro lado. Mejor."]},
			{"ask": "Los dones", "say": ["Mi tía decía que las cuatro familias se sentaban a la misma mesa.", "Luego cada una guardó lo suyo, y dejaron de invitarse. Así se pierden las cosas."]},
		],
	},
}
