class_name TrespassLines
## A pond that is not theirs and a glove that he cannot quite handle.

const HIM := StoryScene.HIM
const YOU := StoryScene.YOU
const WARDEN := StoryScene.WARDEN

const POND := [[YOU, "Oye... el cartel dice que aquí no se puede pescar."], [HIM, "Los carteles son para los que saben leer. Los peces no saben."], [YOU, "¿Y ese guante?"], [HIM, "Me lo encontré. Toca una cosa y la cambia: la madera en piedra, el agua en hielo..."]]
const GLOVE := {"id": "guante", "text": "Con esto nada tiene que ser lo que es. ¿Tú qué cambiarías?", "options": [
	["El cartel", [[HIM, "¡Ja! Ese es mi peque."]]],
	["Nada", [[HIM, "Qué desperdicio. Todo puede servir para algo mejor."]]],
	["A ti", [[HIM, "¿A mí? Yo ya salí perfecto."]]],
]}
const DOUBT := [[YOU, "¿Y lo sabes usar?"], [HIM, "Claro que sí. Casi siempre."]]
const FOUND := [[WARDEN, "¡EH! ¡USTEDES DOS! ¡Ese estanque es privado!"], [HIM, "..."], [HIM, "¡Corre, peque!"]]
const ICE := [[HIM, "¡Jajaja! ¿Viste la cara que puso?"], [YOU, "¡Jajaja! ¡Solo se congela donde pisamos!"], [HIM, "¡Es que solo me sale un pedazo! ¡Pero alcanza para correr!"]]
const CRACK := [[YOU, "Oye... ¿el guante tiene que parpadear así?"], [HIM, "Sí, sí. Es normal."], [HIM, "...Creo."]]

const CHASING := ["¡Alto ahí!", "¡Vuelvan aquí!", "¡Mis truchas!", "¡Los estoy viendo!"]
const HURRYING := ["¡Vamos, peque!", "¡Que nos agarra!", "¡Más rápido!", "¡Por aquí!"]
