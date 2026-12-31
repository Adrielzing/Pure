class_name Bed
extends CloseUp
## A bed to sleep in until the hour one chooses. The window and the clock show the time going by.

const ZOOM := 0.3
const PITCH := 44.0
const AIM := Vector3(0, 0.45, -0.25)
const CHOICES := [["Hasta el día", 7.0], ["Hasta la tarde", 14.0], ["Hasta la noche", 21.0], ["Hasta la madrugada", 4.0], ["Mejor no", -1.0]]
const SLEEP := 4.2
## Rows of the drawing that come out of the blanket: the head and a bit of the shoulders.
const SHOWN := 21
const PILLOW := Vector3(0, 0.86, -0.56)

var talk_box: TalkBox
var choice := 0
var sleeper := Node3D.new()
var clock := 0.0

@onready var blanket: MeshInstance3D = get_parent().get_node("Blanket")


static func furnish_room(room: Node3D) -> void:
	for frame: Node3D in room.find_children("Bed*", "Node3D", true, false):
		if frame.has_node("Blanket"):
			var bed := Bed.new()
			bed.name = "Sleep"
			frame.add_child(bed)


func _ready() -> void:
	add_marks(0.0, 1.15)
	near_light = 0.12
	add_child(sleeper)
	sleeper.visible = false


func caption() -> String:
	return "Dormir"


func _process(delta: float) -> void:
	clock += delta
	blanket.scale.y = 1.12 + sin(clock * 1.7) * 0.12 if sleeper.visible else 1.0


func begin() -> void:
	choice = 0
	lie_down()
	await come(ZOOM, PITCH, AIM)
	show_clock()
	talk_box = TalkBox.new()
	interface().add_child(talk_box)
	talk_box.show_name("Cama")
	talk_box.write("¿Hasta cuándo dormimos?")
	talk_box.reveal(-1)
	offer()
	hint_keys([["^ v", "Elegir"], [Controls.key("touch"), "Dormir"], [Controls.key("cancel"), "Levantarse"]])
	busy = false


## The clock is part of this, unlike the rest of the interface.
func show_clock() -> void:
	create_tween().tween_property(interface().get_node("Clock"), "modulate:a", 1.0, 0.3)


func offer() -> void:
	talk_box.offer(CHOICES.map(func(one: Array) -> String: return one[0]), choice, {})


func use() -> void:
	var turn := int(Input.is_action_just_pressed("move_down")) - int(Input.is_action_just_pressed("move_up"))
	if turn != 0:
		choice = wrapi(choice + turn, 0, CHOICES.size())
		Sfx.ui("ui_move")
		offer()
	elif Input.is_action_just_pressed("cancel"):
		get_up()
	elif Input.is_action_just_pressed("touch"):
		Sfx.ui("ui_accept")
		if CHOICES[choice][1] < 0.0:
			get_up()
		else:
			sleep(CHOICES[choice][1])


func close_box() -> void:
	busy = true
	clear_hint()
	talk_box.queue_free()
	talk_box = null


func sleep(until: float) -> void:
	close_box()
	player.asleep = true
	await draw_head()
	var tween := Daytime.hurry_to(until, SLEEP, self)
	for i in 5:
		breathe_out(0.3 + i * 0.75)
	await tween.finished
	if not player.small:
		var combat := player.get_node("Combat")
		combat.heal(combat.TOTAL)
	player.asleep = false
	await draw_head()
	await get_tree().create_timer(0.5).timeout
	await rise()
	Saves.save()


func get_up() -> void:
	close_box()
	await rise()


func rise() -> void:
	get_tree().create_timer(COME * 0.35).timeout.connect(sleeper.hide)
	player.turn(Vector2.DOWN)
	await leave()


## Seen lying as soon as the camera has passed over who was standing.
func lie_down() -> void:
	await get_tree().create_timer(COME * 0.5).timeout
	player.turn(Vector2.DOWN)
	await draw_head()
	sleeper.visible = true


## The very drawing of the player, with what is worn, from the shoulders up.
func draw_head() -> void:
	for i in 4:
		await get_tree().physics_frame
	var cloth: PlayerCloth = player.sprite.get_node("Cloth")
	var whole := cloth.canvas
	var top := whole.get_used_rect().position.y
	var head := whole.get_region(Rect2i(0, top, whole.get_width(), SHOWN))
	var old := sleeper.get_node_or_null("Head")
	if old:
		old.free()
	var sprite := Sprite3D.new()
	sprite.name = "Head"
	sprite.texture = ImageTexture.create_from_image(head)
	sprite.pixel_size = PlayerCloth.PIXEL
	var look := ShaderMaterial.new()
	look.shader = preload("res://shaders/player.gdshader")
	look.set_shader_parameter("albedo_texture", sprite.texture)
	sprite.material_override = look
	sprite.rotation_degrees.x = -55.0
	sprite.position = PILLOW
	sleeper.add_child(sprite)


func breathe_out(after: float) -> void:
	await get_tree().create_timer(after).timeout
	var label := Label3D.new()
	label.text = "z"
	label.font = FONT
	label.font_size = 64
	label.outline_size = 18
	label.pixel_size = 0.0032
	label.modulate = UiKit.PAPER
	label.outline_modulate = UiKit.INK
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.alpha_cut = Label3D.ALPHA_CUT_OPAQUE_PREPASS
	label.position = PILLOW + Vector3(0.32, 0.3, 0)
	sleeper.add_child(label)
	var tween := label.create_tween().set_parallel()
	tween.tween_property(label, "position", label.position + Vector3(0.3, 0.55, 0), 1.5)
	tween.tween_property(label, "scale", Vector3.ONE * 1.9, 1.5)
	tween.tween_property(label, "modulate:a", 0.0, 0.4).set_delay(1.1)
	tween.tween_property(label, "outline_modulate:a", 0.0, 0.4).set_delay(1.1)
	tween.chain().tween_callback(label.queue_free)
