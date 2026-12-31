class_name Person
extends CloseUp
## A neighbour to chat with. The camera comes close as with a book; first a greeting, then whatever is asked.

enum Talk { SAYING, CHOOSING }

const SHEET := preload("res://art/people/people.png")
const LOOK := preload("res://shaders/pixel_sprite.gdshader")
const FRAME := Vector2i(32, 46)
const FRAMES := 4
const PIXEL := 1.0 / 24.0
const ZOOM := 0.27
const PITCH := 12.0
const AIM := Vector3(0, 0.72, 0)
## Letters per second, and how many go by between two syllables.
const PACE := 42.0
const SYLLABLE := 3
## Out of sight, for whoever comes or goes.
const FAR_OFF := 9.0
const BYE := "Adiós"
const ASK := "¿De qué quieres hablar?"

var id := ""
var about := {}
var sprite := Sprite3D.new()
var voice := AudioStreamPlayer.new()
var state := Talk.SAYING
var lines: Array = []
var line := 0
var shown := 0.0
var choice := 0
var asked := {}
var clock := 0.0
var blink := 2.0
var talk_box: TalkBox
## Part of a scene: nobody can come and chat, but the mouth moves when the scene says so.
var quiet := false
var speaking := false
## Lives outside by day, and goes home at night while nobody is looking.
var street := false
var gone := false
var settled := false
var body := StaticBody3D.new()

## Who the player has already met; it lasts as long as the game does.
static var met := {}


static func furnish(area: Node3D, town: String, place: String) -> void:
	for who: String in People.ALL:
		var one: Dictionary = People.ALL[who]
		if one.town != town or one.place != place:
			continue
		var person := Person.new()
		person.id = who
		person.name = "Person" + who.capitalize()
		person.position = one.at
		person.street = place == "calle"
		area.add_child(person)


func _ready() -> void:
	about = People.ALL[id]
	var material := ShaderMaterial.new()
	material.shader = LOOK
	material.set_shader_parameter("albedo_texture", SHEET)
	sprite.texture = SHEET
	sprite.hframes = FRAMES
	sprite.vframes = People.ROWS.size()
	sprite.pixel_size = PIXEL
	sprite.offset = Vector2(0, FRAME.y * 0.5 - 1.5)
	sprite.material_override = material
	sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	add_child(sprite)
	voice.stream = Sfx.stream("voice")
	voice.volume_db = -17.0
	add_child(voice)
	clock = randf() * 3.0
	solid()
	near_light = about.get("light", 0.0)
	add_marks(0.0, 1.55 if id == "tito" else 1.95)
	pose(0)


func solid() -> void:
	var shape := CollisionShape3D.new()
	var form := CapsuleShape3D.new()
	form.radius = 0.28
	form.height = 1.5
	shape.shape = form
	shape.position.y = 0.75
	body.add_child(shape)
	add_child(body)


func caption() -> String:
	return "" if quiet or gone else "Hablar: " + about.name


func _process(delta: float) -> void:
	if street:
		go_home()
	spark.visible = spark.visible and not quiet
	clock += delta
	blink -= delta
	if blink < -0.12:
		blink = randf_range(1.8, 4.5)
	var talking: bool = speaking or talk_box != null and state == Talk.SAYING and shown < lines[line].length()
	if blink < 0.0:
		pose(2)
	elif talking and int(clock * 9.0) % 2:
		pose(3)
	else:
		pose(int(clock * 1.6) % 2)
	if not open and away() < 5.0 and absf(player.global_position.x - global_position.x) > 0.2:
		sprite.flip_h = player.global_position.x < global_position.x


## The first look, on entering the town, does not wait for the player to be away.
func go_home() -> void:
	var wanted := Daytime.runs() and Daytime.is_night()
	if gone == wanted or open or (settled and away() < FAR_OFF and Levels.main.curtain.color.a < 0.9):
		settled = true
		return
	settled = true
	gone = wanted
	visible = not gone
	body.collision_layer = 0 if gone else 1


func pose(column: int) -> void:
	sprite.frame = People.ROWS.find(id) * FRAMES + column


func begin() -> void:
	await come(ZOOM, PITCH, AIM)
	talk_box = TalkBox.new()
	interface().add_child(talk_box)
	talk_box.show_name(about.name)
	say(about.again if met.has(id) else about.first)
	met[id] = true
	busy = false


func say(words: Array) -> void:
	state = Talk.SAYING
	lines = words.map(fill_in)
	line = 0
	start_line()


func fill_in(words: String) -> String:
	var fishing: Fishing = player.get_node("Fishing")
	return words.format({"peces": fishing.caught.size(), "total": Fish.SPECIES.size()})


func start_line() -> void:
	shown = 0.0
	talk_box.write(lines[line])
	hint_keys([[Controls.key("touch"), "Seguir"], [Controls.key("cancel"), "Irse"]] as Array[Array])


func use() -> void:
	if Input.is_action_just_pressed("cancel"):
		goodbye()
	elif state == Talk.SAYING:
		speak(get_physics_process_delta_time())
	else:
		choose()


func speak(delta: float) -> void:
	var whole: int = lines[line].length()
	if shown < whole:
		var before := int(shown)
		shown = minf(shown + PACE * delta, whole)
		if Input.is_action_just_pressed("touch"):
			shown = whole
		elif int(shown) / SYLLABLE != before / SYLLABLE and lines[line][before] != " ":
			voice.pitch_scale = about.voice * randf_range(0.92, 1.1)
			voice.play()
		talk_box.reveal(int(shown))
	elif Input.is_action_just_pressed("touch"):
		Sfx.ui("ui_move")
		line += 1
		if line < lines.size():
			start_line()
		else:
			line = 0
			offer()


func offer() -> void:
	state = Talk.CHOOSING
	talk_box.write(ASK)
	talk_box.reveal(-1)
	show_choices()
	hint_keys([["^ v", "Elegir"], [Controls.key("touch"), "Preguntar"], [Controls.key("cancel"), "Irse"]] as Array[Array])


func show_choices() -> void:
	var names: Array = about.topics.map(func(topic: Dictionary) -> String: return topic.ask)
	talk_box.offer(names + [BYE], choice, asked)


func choose() -> void:
	var count: int = about.topics.size() + 1
	var turn := int(Input.is_action_just_pressed("move_down")) - int(Input.is_action_just_pressed("move_up"))
	if turn != 0:
		choice = wrapi(choice + turn, 0, count)
		Sfx.ui("ui_move")
		show_choices()
	elif Input.is_action_just_pressed("touch"):
		if choice == count - 1:
			goodbye()
			return
		Sfx.ui("ui_accept")
		asked[choice] = true
		talk_box.offer([], 0, {})
		say(about.topics[choice].say)


func goodbye() -> void:
	talk_box.queue_free()
	talk_box = null
	choice = 0
	spark.visible = false
	await leave()
	spark.visible = true
