class_name Overlay
extends Control

const LEFT := 130.0
const VIEW := Vector3(-2.0, 0.1, 0.0)
const CLOSE := 0.62
const WORLD := ["TimeVision", "Vignette", "Underwater", "Mind"]
## What the camera looks at while nothing asks for a closer look: the whole body.
const CHEST := 1.1
const GLIDE := 6.0

var clock := 0.0
var blend := 0.0
var staged := false
var closing := false
var saved_shift := Vector3.ZERO
var saved_zoom := 1.0
var living: Dictionary = {}
var hint: HBoxContainer
var motion: Tween
var height := CHEST
var near := CLOSE
## Over 1 the traveler goes further to the right, away from the text.
var aside := 1.0

@onready var player: Player = get_tree().get_first_node_in_group("player")
@onready var camera: Camera3D = get_tree().get_first_node_in_group("game_camera")


func dress() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	var shade := TextureRect.new()
	var fade := Gradient.new()
	fade.offsets = [0.0, 0.34, 0.66]
	fade.colors = [Color(UiKit.INK, 0.95), Color(UiKit.INK, 0.78), Color(UiKit.INK, 0.0)]
	var ramp := GradientTexture2D.new()
	ramp.gradient = fade
	shade.texture = ramp
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	hint = UiKit.row(10)
	hint.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	hint.offset_left = LEFT
	hint.offset_top = -74
	add_child(hint)


func place(control: Control, at: Vector2) -> void:
	add_child(control)
	control.position = at


func add_hint(caption: String, what: String) -> void:
	hint.add_child(UiKit.key(caption))
	var label := UiKit.text(what, 26, Color(UiKit.PAPER, 0.8))
	hint.add_child(label)
	var gap := Control.new()
	gap.custom_minimum_size.x = 14
	hint.add_child(gap)


func enter(seconds: float) -> void:
	Sfx.ui("ui_open")
	get_tree().paused = true
	Controls.stop_rumble()
	visible = true
	Levels.main.sign_label.visible = false
	modulate.a = 0.0
	if not player.seeing and not player.touching:
		stage()
	animate(1.0, seconds)


func leave(seconds: float) -> void:
	Sfx.ui("ui_close")
	animate(0.0, seconds)
	await motion.finished
	unstage()
	Levels.main.sign_label.visible = true
	visible = false


func animate(target: float, seconds: float) -> void:
	if motion:
		motion.kill()
	motion = create_tween().set_parallel()
	motion.tween_property(self, "modulate:a", target, seconds * (1.0 if target > 0.0 else 0.6))
	if staged:
		motion.tween_property(self, "blend", target, seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	for item: CanvasItem in get_parent().get_children():
		if not item is Overlay and not WORLD.has(String(item.name)):
			motion.tween_property(item, "modulate:a", 1.0 - target, seconds)


func stage() -> void:
	staged = true
	saved_shift = camera.shift
	saved_zoom = camera.zoom
	player.velocity = Vector3(0, player.velocity.y, 0)
	var alive: Array[Node] = [camera, player.sprite.get_node("Cloth"), get_node("../../Fireflies")]
	alive.append_array(get_tree().get_nodes_in_group("streams"))
	for node in alive:
		living[node] = node.process_mode
		node.process_mode = Node.PROCESS_MODE_ALWAYS


func unstage() -> void:
	if not staged:
		return
	staged = false
	camera.shift = saved_shift
	camera.zoom = saved_zoom
	for node: Node in living:
		if is_instance_valid(node):
			node.process_mode = living[node]
	living.clear()


## Height over the ground and zoom that the camera goes to.
func gaze() -> Vector2:
	return Vector2(CHEST, CLOSE)


func _process(delta: float) -> void:
	clock += delta
	if staged:
		var wanted := gaze()
		var amount := 1.0 - exp(-GLIDE * delta)
		height = lerpf(height, wanted.x, amount)
		near = lerpf(near, wanted.y, amount)
		aside = lerpf(aside, 1.3 if wanted.y < CLOSE else 1.0, amount)
		var side := near / CLOSE * aside
		var middle: Vector3 = camera.wanted_focus() - camera.shift
		var goal := player.global_position + Vector3.UP * height + VIEW * side + Vector3(sin(clock * 0.22) * 0.25 * side, 0, 0) - middle
		camera.shift = saved_shift.lerp(goal, blend)
		camera.zoom = lerpf(saved_zoom, near, blend)
