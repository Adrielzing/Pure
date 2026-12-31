class_name HatSway
## How a hat moves on the head: the air tips it back, it swings when stopping, and it hops with every step.

const GRAVITY := 250.0
## In drawing pixels: the hop a step gives, and the highest it can rise.
const HOP := 19.0
const HIGHEST := 3.5
const STIFF := 95.0
const CALM := 6.5
const WIND := 0.05
const MOST := 0.32

var lean := 0.0
var turn := 0.0
var tip := 0.0
var tip_speed := 0.0
var lift := 0.0
var rise := 0.0
var head := INF
var swung := false


func move(cloth: PlayerCloth, delta: float) -> void:
	var id: String = cloth.wears("head")
	if id == "":
		return
	var about: Dictionary = Garments.ALL[id]
	var loose: float = about.loose
	var player := cloth.player
	var speed: float = (player.global_basis.inverse() * player.velocity).x
	if player.swinging and not swung:
		turn += (1.0 if cloth.body.flip_h else -1.0) * 3.0
	swung = player.swinging
	turn += ((-speed * WIND * loose - lean) * STIFF - turn * CALM) * delta
	lean = clampf(lean + turn * delta, -MOST * loose, MOST * loose)
	var wanted: float = (-speed * 1.1 + sin(cloth.time * 2.1) * 0.7) * about.bend
	tip_speed += ((wanted - tip) * 60.0 - tip_speed * 4.0) * delta
	tip = clampf(tip + tip_speed * delta, -7.0, 7.0)
	bounce(cloth, delta, loose)


## The hat falls on its own and the head stops it, so it stays in the air for a moment when the head drops.
func bounce(cloth: PlayerCloth, delta: float, loose: float) -> void:
	var now: float = cloth.body.global_position.y / PlayerCloth.PIXEL + cloth.head_bob()
	if absf(now - head) > 12.0:
		head = now
		lift = 0.0
		rise = 0.0
	var climbed := now - head
	head = now
	rise -= GRAVITY * delta
	lift += rise * delta - climbed
	if lift <= 0.0:
		lift = 0.0
		rise = maxf(minf(climbed / delta, HOP * loose), -rise * 0.35 if rise < -20.0 else 0.0)
	lift = minf(lift, HIGHEST * loose)
