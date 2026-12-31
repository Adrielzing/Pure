class_name Chest
extends CloseUp
## A chest with something to wear. The camera comes down, the lid opens and what is inside floats up.

const ZOOM := 0.17
const PITCH := 24.0
const AIM := Vector3(0, 0.42, 0)
const WOOD := Color("8a4f2c")
const WOOD_DARK := Color("5e3424")
const GOLD := Color("f2b83c")
const OPEN_ANGLE := -1.9

var id := ""
var opened := false
var lid := Node3D.new()
var prize := Sprite3D.new()
var talk_box: TalkBox
var clock := 0.0


static func furnish(area: Node3D, town: String, place: String) -> void:
	for garment: String in Garments.ALL:
		var about: Dictionary = Garments.ALL[garment]
		if about.get("town", "") != town or about.place != place:
			continue
		var chest := Chest.new()
		chest.id = garment
		chest.name = "Chest" + garment.to_pascal_case()
		chest.position = about.get("at", Garments.ROOMS.get(place, Vector3.ZERO))
		area.add_child(chest)


func _ready() -> void:
	Wardrobe.prepare()
	opened = Wardrobe.found.has(id)
	box(self, Vector3(0.66, 0.3, 0.42), Vector3(0, 0.17, 0), WOOD)
	box(self, Vector3(0.58, 0.02, 0.34), Vector3(0, 0.325, 0), Color("1c1224"))
	box(self, Vector3(0.7, 0.05, 0.46), Vector3(0, 0.03, 0), WOOD_DARK)
	add_child(lid)
	lid.position = Vector3(0, 0.33, -0.21)
	box(lid, Vector3(0.68, 0.12, 0.44), Vector3(0, 0.06, 0.22), WOOD)
	box(lid, Vector3(0.58, 0.07, 0.34), Vector3(0, 0.15, 0.22), WOOD.lightened(0.1))
	for side: float in [-1.0, 1.0]:
		box(self, Vector3(0.07, 0.32, 0.45), Vector3(side * 0.25, 0.17, 0), GOLD)
		box(lid, Vector3(0.07, 0.14, 0.47), Vector3(side * 0.25, 0.065, 0.22), GOLD)
	box(lid, Vector3(0.54, 0.02, 0.34), Vector3(0, -0.005, 0.22), Color("3a2030"))
	box(lid, Vector3(0.12, 0.13, 0.04), Vector3(0, 0.0, 0.45), GOLD.lightened(0.25))
	box(lid, Vector3(0.035, 0.05, 0.02), Vector3(0, -0.01, 0.475), Color("2a1a24"))
	add_child(prize)
	prize.texture = Garments.icon(id)
	prize.pixel_size = 0.018
	prize.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	prize.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	prize.visible = false
	solid()
	near_light = 0.5
	add_marks(0.0, 0.85)
	if opened:
		lid.rotation.x = OPEN_ANGLE
		spark.visible = false


func solid() -> void:
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var form := BoxShape3D.new()
	form.size = Vector3(0.7, 0.8, 0.46)
	shape.shape = form
	shape.position.y = 0.4
	body.add_child(shape)
	add_child(body)


func caption() -> String:
	return "" if opened else "Abrir: Cofre"


func _process(delta: float) -> void:
	clock += delta
	if prize.visible:
		prize.rotation.y = sin(clock * 1.8) * 0.35


func begin() -> void:
	opened = true
	await come(ZOOM, PITCH, AIM)
	Sfx.at("book_open", global_position)
	Controls.rumble(0.3, 0.3, 0.2)
	var lift := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	lift.tween_property(lid, "rotation:x", OPEN_ANGLE, 0.55)
	await get_tree().create_timer(0.3, false).timeout
	Effects.flash(Levels.room(), global_position, GOLD, 2.0)
	Effects.burst(Levels.room(), global_position + Vector3(0, 0.4, 0), Color("ffe28a"), 22, 2.2, -2.0)
	Sfx.at("catch", global_position)
	prize.visible = true
	prize.position = Vector3(0, 0.3, 0.02)
	prize.scale = Vector3.ONE * 0.3
	var rise := create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	rise.tween_property(prize, "position:y", 0.68, 0.6)
	rise.tween_property(prize, "scale", Vector3.ONE, 0.6)
	await rise.finished
	Wardrobe.find(id)
	var about: Dictionary = Garments.ALL[id]
	talk_box = TalkBox.new()
	interface().add_child(talk_box)
	talk_box.show_name(about.name)
	talk_box.write(about.about)
	talk_box.reveal(-1)
	hint_keys([[Controls.key("touch"), "Ponérmelo"], [Controls.key("cancel"), "Guardarlo"]] as Array[Array])
	busy = false


func use() -> void:
	if Input.is_action_just_pressed("touch"):
		Wardrobe.wear(id)
		Sfx.ui("ui_accept")
		finish()
	elif Input.is_action_just_pressed("cancel"):
		finish()


func finish() -> void:
	busy = true
	talk_box.queue_free()
	talk_box = null
	prize.visible = false
	await leave()
	spark.visible = false
