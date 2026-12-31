class_name HomecomingLines
## Supper with the four of them, and what is thought after each book.

const HIM := StoryScene.HIM
const YOU := StoryScene.YOU
const MOTHER := StoryScene.MOTHER
const FATHER := StoryScene.FATHER

const SUPPER := [[MOTHER, "¿Por qué tienen el pelo mojado?"], [HIM, "Llovió."], [FATHER, "No llovió."], [HIM, "...Llovió poquito."], [FATHER, "¿Y ese guante?"], [HIM, "Me lo encontré."], [MOTHER, "En el baúl de tu abuela, te lo encontraste."],
	[FATHER, "Ese guante pasó de mano en mano hasta llegar a esta casa. No es un juguete."]]
const LEARNED := {"id": "cena", "who": MOTHER, "text": "¿Y tú, peque? ¿Qué aprendiste hoy?", "options": [
	["Que todo tiene piezas", [[MOTHER, "..."], [MOTHER, "Eso decía tu abuela. Con esas mismas palabras."]]],
	["Que el agua está fría", [[MOTHER, "¡Lo sabía! ¡Otra vez en el lago!"], [HIM, "Gracias, peque. Muchas gracias."]]],
	["Que las manzanas se escurren", [[FATHER, "¿Se escurren?"], [HIM, "Es una forma de hablar, papá."]]],
]}
const AFTER := [[FATHER, "Bueno. Voy a ver a las ovejas antes de que baje el sol."], [HIM, "Y yo a secar las botas."], [MOTHER, "Tú puedes salir un rato, peque. Y si te aburres, aquí hay cuadernos de sobra."]]

const THOUGHTS := {
	"abuela": [[YOU, "Cuatro dones. Y el guante es uno."], [YOU, "¿Dónde estarán los otros tres?"]],
	"hermano": [[YOU, "..."], [YOU, "Yo no leí nada."]],
	"ojo": [[YOU, "Un ojo que ve lo que las cosas fueron. Y lo que serán."], [YOU, "Se perdió. Y su familia también."]],
	"iman": [[YOU, "Una piedra que llama y otra que aleja."], [YOU, "Si los clavos apuntan al este, quizá siguen por ahí."]],
	"destello": [[YOU, "Una luz que cabe en la mano."], [YOU, "Aquí arriba fue la última vez que alguien la vio."]],
}
const ALL_READ := [[YOU, "Uno en mi casa y tres perdidos."], [YOU, "Tengo que contárselo a mi hermano."]]

const TOLD := [[YOU, "Los leí todos."], [HIM, "¿El mío también?"], [YOU, "...Casi todos."], [YOU, "Eran cuatro dones. Tres se perdieron."],
	[FATHER, "Las cosas se pierden cuando nadie recuerda para qué eran."], [MOTHER, "Por ahora, el guante lo cuidamos nosotros. Es lo que nos tocó."]]
const LOOKING := {"id": "dones", "text": "¿Y si alguien los buscara?", "options": [
	["Yo los busco", [[HIM, "¿Tú? Si no llegas ni a la repisa."], [HIM, "...Pero si vas, yo voy contigo."]]],
	["Mejor que sigan perdidos", [[FATHER, "Eso pensó más de uno. Y mira, seguimos hablando de ellos."]]],
	["¿Y si ellos nos buscan?", [[HIM, "..."], [MOTHER, "A dormir. Los dos."]]],
]}
