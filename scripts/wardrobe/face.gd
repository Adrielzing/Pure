class_name Face
## Small changes over the drawn face: pain after a blow, anger while fighting and tears when things go badly.

enum Mood { CALM, PAIN, ANGER, TEARS, SLEEP }

const SKIN := Color("f8c799")
const LINE := Color("2a1534")
const BROW := Color("4a2030")
const MOUTH := Color("823c57")
const BLUSH := Color("ea8a72")
const TEAR := Color("8fe4ff")
const TEAR_LIGHT := Color("e8fbff")
## Seconds that the frown lasts after a fight, how near an enemy has to be, and the health that brings tears.
const GRUDGE := 1.6
const NEAR := 3.2
const LOW := 0.3
## Pixels of every mood, in the drawing of someone standing still: seen from the front and from the side.
const DRAWN := {
	Mood.PAIN: {
		"down": [[SKIN, [12, 11, 18, 11, 13, 10, 13, 12, 17, 10, 17, 12, 11, 11, 19, 11]], [LINE, [11, 10, 12, 10, 13, 11, 12, 12, 11, 12, 19, 10, 18, 10, 17, 11, 18, 12, 19, 12]],
			[BLUSH, [12, 13, 17, 13]], [MOUTH, [14, 14, 15, 14, 16, 14, 15, 13]]],
		"side": [[SKIN, [20, 10, 18, 11, 19, 11, 20, 12]], [LINE, [18, 10, 19, 10, 20, 11, 19, 12, 18, 12]], [BLUSH, [18, 13]], [MOUTH, [20, 13, 21, 13, 20, 14]]]},
	Mood.ANGER: {
		"down": [[BROW, [11, 8, 12, 9, 13, 10, 19, 8, 18, 9, 17, 10]], [MOUTH, [14, 14, 15, 14, 16, 14]]],
		"side": [[BROW, [18, 8, 19, 9, 20, 9, 21, 10]], [MOUTH, [19, 13, 20, 13, 21, 13]]]},
	Mood.SLEEP: {
		"down": [[SKIN, [12, 10, 13, 10, 12, 11, 13, 11, 17, 10, 18, 10, 17, 11, 18, 11]], [LINE, [12, 12, 13, 12, 17, 12, 18, 12]]],
		"side": [[SKIN, [19, 10, 20, 10, 19, 11, 20, 11]], [LINE, [19, 12, 20, 12]]]},
	Mood.TEARS: {
		"down": [[SKIN, [12, 10, 18, 10]], [BROW, [11, 9, 12, 9, 13, 8, 19, 9, 18, 9, 17, 8]], [TEAR_LIGHT, [13, 12, 17, 12]], [MOUTH, [14, 14, 15, 13, 16, 14]]],
		"side": [[SKIN, [20, 10]], [BROW, [18, 9, 19, 9, 20, 8]], [TEAR_LIGHT, [19, 12]], [MOUTH, [20, 13, 19, 14]]]},
}
const CHEEKS := {"down": [12, 18], "side": [19]}

var mood := Mood.CALM
var grudge := 0.0
var clock := 0.0


func feel(player: Player, delta: float) -> void:
	clock += delta
	var combat: Node = player.get_node("Combat")
	grudge = GRUDGE if player.swinging or player.guarding else maxf(grudge - delta, 0.0)
	if player.asleep:
		mood = Mood.SLEEP
	elif combat.ache > 0.0:
		mood = Mood.PAIN
	elif not player.reading and (grudge > 0.0 or is_threatened(player)):
		mood = Mood.ANGER
	elif combat.sorrow > 0.0 or combat.health <= combat.TOTAL * LOW:
		mood = Mood.TEARS
	else:
		mood = Mood.CALM


func is_threatened(player: Player) -> bool:
	return player.get_tree().get_nodes_in_group("enemies").any(func(enemy: Node3D) -> bool:
		return enemy is Enemy and enemy.alive and enemy.global_position.distance_to(player.global_position) < NEAR)


func paint(cloth: PlayerCloth) -> void:
	if mood == Mood.CALM:
		return
	var facing: String = cloth.player.facing
	for part: Array in DRAWN[mood][facing]:
		var spots: Array = part[1]
		for i in range(0, spots.size(), 2):
			mark(cloth, spots[i], spots[i + 1], part[0])
	if mood == Mood.TEARS:
		var cheeks: Array = CHEEKS[facing]
		for i in cheeks.size():
			var fall := fmod(clock * 1.1 + i * 0.45, 1.0) * 4.0
			if fall < 3.0:
				mark(cloth, cheeks[i], 13 + int(fall), TEAR)
				if fall >= 1.0:
					mark(cloth, cheeks[i], 12 + int(fall), TEAR_LIGHT)


func mark(cloth: PlayerCloth, x: int, y: int, color: Color) -> void:
	var at := PlayerCloth.ORIGIN + cloth.head_shift() + Vector2i(PlayerCloth.FRAME.x - 1 - x if cloth.body.flip_h else x, y)
	cloth.dot(at.x, at.y, color)
