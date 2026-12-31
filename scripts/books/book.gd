class_name Book
extends CloseUp
## A book lying on a table. Reading it brings the camera down to it, opens the cover and turns the pages.

signal read

const PAGE := Vector2(0.52, 0.72)
const THICK := 0.1
const BOARD := 0.018
const PAPER := Color("f3e3c0")
const INK := Color("3a2430")
const PITCH := 68.0
const ZOOM := 0.112
const TURN := 0.42

@export var id := "pescador"

var about: Dictionary
var spread := 0
var tome := Node3D.new()
var cover := Node3D.new()
var leaf := Node3D.new()
var left_stack: MeshInstance3D
var right_stack: MeshInstance3D
var left_board: MeshInstance3D
var left_face: Node3D
var right_face: Node3D
var leaf_front: Node3D
var leaf_back: Node3D


func _ready() -> void:
	about = Library.BOOKS[id]
	add_child(tome)
	box(tome, Vector3(PAGE.x + 0.03, BOARD, PAGE.y + 0.04), Vector3(PAGE.x * 0.5, BOARD * 0.5, 0), about.cover)
	right_stack = box(tome, Vector3(PAGE.x, 1, PAGE.y), Vector3.ZERO, PAPER.darkened(0.06))
	left_stack = box(tome, Vector3(PAGE.x, 1, PAGE.y), Vector3.ZERO, PAPER.darkened(0.06))
	right_face = face(tome)
	left_face = face(tome)
	tome.add_child(cover)
	box(cover, Vector3(PAGE.x + 0.03, BOARD, PAGE.y + 0.04), Vector3(PAGE.x * 0.5, 0, 0), about.cover)
	box(cover, Vector3(PAGE.x - 0.06, 0.004, 0.012), Vector3(PAGE.x * 0.5, BOARD * 0.5, -0.3), UiKit.GOLD)
	box(cover, Vector3(PAGE.x - 0.06, 0.004, 0.012), Vector3(PAGE.x * 0.5, BOARD * 0.5, 0.3), UiKit.GOLD)
	flat_text(cover, about.title, Vector3(PAGE.x * 0.5, BOARD * 0.5 + 0.004, -0.17), 80, UiKit.GOLD)
	picture(cover, about.icon, Vector3(PAGE.x * 0.5, BOARD * 0.5 + 0.004, 0.1), 0.34)
	tome.add_child(leaf)
	box(leaf, Vector3(PAGE.x, 0.003, PAGE.y), Vector3(PAGE.x * 0.5, 0, 0), PAPER)
	leaf_front = face(leaf)
	leaf_front.position = Vector3(PAGE.x * 0.5, 0.004, 0)
	leaf_back = face(leaf)
	leaf_back.position = Vector3(PAGE.x * 0.5, -0.004, 0)
	leaf_back.rotation.z = PI
	leaf.visible = false
	add_marks(0.35, 0.55)
	lay(0.0)


func flat_text(parent: Node3D, words: String, at: Vector3, size: int, color: Color) -> Label3D:
	var label := Label3D.new()
	label.text = words
	label.font = FONT
	label.font_size = size
	label.outline_size = 0
	label.pixel_size = 0.0009
	label.modulate = color
	label.width = (PAGE.x - 0.08) / label.pixel_size
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.double_sided = false
	label.rotation.x = -PI * 0.5
	label.position = at
	parent.add_child(label)
	return label


func picture(parent: Node3D, fish: String, at: Vector3, wide: float) -> Sprite3D:
	var sprite := Sprite3D.new()
	sprite.texture = Fish.icon(fish) if Fish.SPECIES.has(fish) else Gifts.icon(fish)
	sprite.pixel_size = wide / 32.0
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sprite.double_sided = false
	sprite.rotation.x = -PI * 0.5
	sprite.position = at
	parent.add_child(sprite)
	return sprite


func face(parent: Node3D) -> Node3D:
	var node := Node3D.new()
	parent.add_child(node)
	return node


## Writes a page; an index out of the book leaves it blank.
func write(page: Node3D, index: int) -> void:
	for old in page.get_children():
		old.free()
	if index < 0 or index >= about.pages.size():
		return
	var data: Dictionary = about.pages[index]
	flat_text(page, data.title, Vector3(0, 0, -0.295), 50, Color("a83a44"))
	crease(page, 1.0 if index % 2 == 0 else -1.0)
	# Text aligned to the left starts at its own position, not around it.
	var body := flat_text(page, data.text, Vector3(-PAGE.x * 0.5 + 0.045, 0, -0.245), 46, INK)
	body.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	picture(page, data.fish, Vector3(0, 0, 0.21), 0.24)
	flat_text(page, str(index + 1), Vector3(0, 0, 0.33), 32, INK.lightened(0.25))


## The shade where the page sinks into the spine; left pages have it on their right.
func crease(page: Node3D, side: float) -> void:
	var shade := Gradient.new()
	shade.set_color(0, Color(INK, 0.0))
	shade.set_color(1, Color(INK, 0.45))
	var texture := GradientTexture2D.new()
	texture.gradient = shade
	texture.width = 8
	texture.height = 1
	var sprite := Sprite3D.new()
	sprite.texture = texture
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	sprite.pixel_size = 0.01
	sprite.scale.y = PAGE.y / 0.01
	sprite.flip_h = side < 0.0
	sprite.double_sided = false
	sprite.rotation.x = -PI * 0.5
	sprite.position = Vector3(side * (PAGE.x * 0.5 - 0.04), 0.001, 0)
	page.add_child(sprite)


func spreads() -> int:
	return ceili(about.pages.size() / 2.0)


## Heights of both piles of pages. From 0, closed, to 1, wide open on the first pages.
func lay(amount: float) -> void:
	tome.position.x = lerpf(-PAGE.x * 0.5, 0.0, amount)
	cover.rotation.z = PI * amount
	cover.position.y = lerpf(THICK + BOARD * 1.5, BOARD * 0.5, amount)
	var read := (spread + 0.6) / (spreads() + 0.2) * amount
	pile(right_stack, right_face, 1.0, THICK * (1.0 - read))
	pile(left_stack, left_face, -1.0, THICK * read)
	left_stack.visible = amount > 0.98
	left_face.visible = left_stack.visible


func pile(stack: MeshInstance3D, page: Node3D, side: float, high: float) -> void:
	stack.scale.y = maxf(high, 0.004)
	stack.position = Vector3(side * PAGE.x * 0.5, BOARD + high * 0.5, 0)
	page.position = Vector3(side * PAGE.x * 0.5, BOARD + high + 0.003, 0)


func caption() -> String:
	return "Leer: " + about.title


func use() -> void:
	if Input.is_action_just_pressed("move_right"):
		turn_page(1)
	elif Input.is_action_just_pressed("move_left"):
		turn_page(-1)
	elif Input.is_action_just_pressed("touch") or Input.is_action_just_pressed("cancel"):
		close_book()


func begin() -> void:
	open_book()


func open_book() -> void:
	spread = 0
	write(left_face, 0)
	write(right_face, 1)
	await come(ZOOM, PITCH, Vector3(0, 0.05, 0))
	Sfx.at("book_open", global_position)
	Controls.rumble(0.2, 0.3, 0.15)
	var lift := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	lift.tween_method(lay, 0.0, 1.0, 0.75)
	await lift.finished
	# A few loose pages run past before it settles on the first ones.
	for i in 3:
		write(leaf_front, -1)
		write(leaf_back, -1)
		await swing(0.0, PI, 0.13)
	show_hint()
	busy = false


func turn_page(way: int) -> void:
	var next := spread + way
	if next < 0 or next >= spreads():
		return
	busy = true
	if way > 0:
		write(leaf_front, spread * 2 + 1)
		write(leaf_back, next * 2)
		write(right_face, next * 2 + 1)
		await swing(0.0, PI, TURN)
		write(left_face, next * 2)
	else:
		write(leaf_front, next * 2 + 1)
		write(leaf_back, spread * 2)
		write(left_face, next * 2)
		await swing(PI, 0.0, TURN)
		write(right_face, next * 2 + 1)
	spread = next
	lay(1.0)
	show_hint()
	busy = false


func swing(from: float, to: float, seconds: float) -> void:
	Sfx.at("page", global_position)
	leaf.position.y = BOARD + THICK + 0.006
	leaf.rotation.z = from
	leaf.visible = true
	var tween := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(leaf, "rotation:z", to, seconds)
	await tween.finished
	leaf.visible = false


func close_book() -> void:
	busy = true
	clear_hint()
	Sfx.at("book_close", global_position)
	var shut := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	shut.tween_method(lay, 1.0, 0.0, 0.45)
	await shut.finished
	await leave()
	read.emit()


func show_hint() -> void:
	var keys: Array[Array] = []
	if spread > 0:
		keys.append(["<", "Anterior"])
	if spread < spreads() - 1:
		keys.append([">", "Siguiente"])
	keys.append([Controls.key("touch"), "Cerrar"])
	hint_keys(keys)
