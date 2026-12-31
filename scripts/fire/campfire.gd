class_name Campfire
extends CloseUp
## Logs in a ring of stones. The camera comes down as with a book: rubbing the steel on the flint, left and right, lights the fire, and then
## fish from the basket, or a corn cob, can be roasted on it. Taken off at the right moment it gives the most life.

enum Step { OUT, LIT, ROAST }

const SPOTS := {"aldea": Vector3(0.2, 0, 5.0), "lago": Vector3(0.5, 0, 5.2), "nevado": Vector3(-8.2, 0, 3.9), "ruinas": Vector3(3.0, 0, 1.0)}
const ZOOM := 0.125
const PITCH := 22.0
const AIM := Vector3(0, 0.4, 0)
## Quick strokes of the steel, left and right, that light the fire; it cools down if they stop.
const STROKES := 9
const PATIENCE := 0.4
const COOLING := 0.45
const STICK := 0.55
const STRIKE_AT := Vector3(0, 0.4, 0.32)
const BAR := Vector2(280, 14)
const CORN := "choclo"
const ROAST_TIME := 7.0
## Share of the roasting at which it is done, and at which it burns.
const DONE := 0.45
const BURNT := 0.74
const EXTRA := 3
const BITES := 3
## How loud the fire is up close: company, not noise.
const WARMTH := 0.1
const SPIT := 0.56
const STONE := Color("8a8390")
const BARK := Color("6b4128")
const RAW := Color("ffe3dc")
const GOLDEN := Color("e8a458")
const COAL := Color("3a2c2c")

## What burns: a campfire outside, or the logs of a fireplace, which already has its stones.
var called := "Fogata"
var indoors := false
var step := Step.OUT
var heat := 0.0
var side := 0
var waited := 0.0
var on_pad := false
var bar: Panel
var bar_fill: ColorRect
var choice := 0
var roast := 0.0
var ready_shown := false
var food := ""
var picture: Image
var meal := Sprite3D.new()
var flint := Node3D.new()
var steel := Node3D.new()
var coals: Array[StandardMaterial3D] = []
var flames: CPUParticles3D
var smoke: CPUParticles3D
var glow: FlickerLight
var crackle: AudioStreamPlayer

@onready var fishing: Fishing = player.get_node("Fishing")


static func furnish(level: Level, town: String) -> void:
	if not SPOTS.has(town):
		return
	var fire := Campfire.new()
	fire.name = "Campfire"
	fire.position = SPOTS[town]
	level.add_child(fire)
	clear_grass(level, fire.global_position, 0.85)


static func clear_grass(level: Level, at: Vector3, reach: float) -> void:
	for field: MultiMeshInstance3D in level.find_children("*", "MultiMeshInstance3D", true, false):
		for i in field.multimesh.instance_count:
			if (field.global_transform * field.multimesh.get_instance_transform(i).origin).distance_to(at) < reach:
				field.multimesh.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.001), Vector3(0, -50, 0)))


## The fireplaces of a house are cold until someone lights them.
static func furnish_room(room: Node3D) -> void:
	for hearth: Node3D in room.find_children("Fireplace*", "Node3D", true, false):
		for old in hearth.get_children():
			if ["Log", "Coals", "Flames", "Glow"].any(func(start: String) -> bool: return String(old.name).begins_with(start)):
				old.free()
		var fire := Campfire.new()
		fire.name = "HearthFire"
		fire.called = "Chimenea"
		fire.indoors = true
		fire.position = Vector3(0, 0.12, 0.04)
		hearth.add_child(fire)
		# A post of the wall shows through the back, now that the camera gets this close.
		fire.box(fire, Vector3(1.16, 1.16, 0.04), Vector3(0, 0.54, -0.2), Color("2a1d1e"))


func _ready() -> void:
	if not indoors:
		lay_stones()
	for i in 4:
		var wood := box(self, Vector3(0.52, 0.08, 0.08), Vector3(0, 0.07 + 0.045 * i, 0), BARK.darkened(0.1 * (i % 2)))
		wood.rotation = Vector3(0, i * 0.85 + 0.3, 0.12 * (1 if i % 2 else -1))
		var ember := box(self, Vector3(0.2, 0.05, 0.06), Vector3(0, 0.055 + 0.035 * i, 0), Color("231a1c"))
		ember.rotation.y = i * 0.85 + 0.7
		var coal: StandardMaterial3D = ember.mesh.material
		coal.emission_enabled = true
		coal.emission = Color("ff6a24")
		coal.emission_energy_multiplier = 0.0
		coals.append(coal)
	for side: float in [-1.0, 1.0]:
		box(self, Vector3(0.04, SPIT + 0.06, 0.04), Vector3(side * 0.46, (SPIT + 0.06) * 0.5, 0), BARK)
	box(self, Vector3(1.06, 0.025, 0.025), Vector3(0, SPIT, 0), BARK.lightened(0.15))
	build_tools()
	add_child(meal)
	meal.pixel_size = 0.0118
	meal.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	meal.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	meal.visible = false
	flames = puffs(Color("ffd35a"), 60, 0.6, 0.085, Vector3(0.17, 0.02, 0.11), 0.85)
	flames.color_ramp = ramp([Color("ffc21a"), Color("ff8a10"), Color("f04a10"), Color("b81f10"), Color(0.45, 0.06, 0.05, 0.0)])
	var thin := Curve.new()
	thin.add_point(Vector2(0, 1))
	thin.add_point(Vector2(1, 0.35))
	flames.scale_amount_curve = thin
	flames.position.y = 0.14
	smoke = puffs(Color(0.8, 0.78, 0.82, 0.35), 8, 1.8, 0.07, Vector3(0.08, 0.02, 0.06), 0.35)
	smoke.color_ramp = ramp([Color(1, 1, 1, 0.0), Color.WHITE, Color(1, 1, 1, 0.0)])
	smoke.position.y = 0.25
	crackle = Sfx.hum("fire_loop")
	add_child(crackle)
	add_marks(0.0, 0.95)
	if indoors:
		# Out from under the mantel, where it would not be seen.
		spark.position.z = 0.75


func lay_stones() -> void:
	for i in 9:
		var way := Vector3.RIGHT.rotated(Vector3.UP, i * TAU / 9.0)
		var stone := box(self, Vector3(0.17, 0.13 + 0.04 * (i % 3), 0.15), way * 0.4 + Vector3(0, 0.06, 0), STONE.darkened(0.12 * (i % 3)))
		stone.rotation.y = i * 1.3
	box(self, Vector3(0.62, 0.02, 0.62), Vector3(0, 0.012, 0), Color("2c2426"))
	solid()


func build_tools() -> void:
	for tool: Node3D in [flint, steel]:
		add_child(tool)
		tool.visible = false
	box(flint, Vector3(0.09, 0.06, 0.05), Vector3.ZERO, Color("4b5265"))
	box(flint, Vector3(0.05, 0.03, 0.055), Vector3(-0.03, 0.02, 0), Color("a3afc2"))
	box(steel, Vector3(0.03, 0.13, 0.03), Vector3.ZERO, Color("b9c3d4"))
	box(steel, Vector3(0.04, 0.05, 0.04), Vector3(0, 0.08, 0), Color("a8651f"))


func solid() -> void:
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var form := BoxShape3D.new()
	form.size = Vector3(0.95, 1.0, 0.7)
	shape.shape = form
	shape.position.y = 0.5
	body.add_child(shape)
	add_child(body)


func ramp(colors: Array) -> Gradient:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array(range(colors.size()).map(func(i: int) -> float: return float(i) / (colors.size() - 1)))
	gradient.colors = PackedColorArray(colors)
	return gradient


func puffs(color: Color, amount: int, life: float, size: float, area: Vector3, speed: float) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * size
	var look := StandardMaterial3D.new()
	look.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	look.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	look.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	look.vertex_color_use_as_albedo = true
	quad.material = look
	p.mesh = quad
	p.color = color if color.a < 1.0 else Color.WHITE
	p.amount = amount
	p.lifetime = life
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = area
	p.direction = Vector3.UP
	p.spread = 9.0
	p.gravity = Vector3.ZERO
	p.initial_velocity_min = speed * 0.5
	p.initial_velocity_max = speed
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.emitting = false
	add_child(p)
	return p


func sparks(at: Vector3, amount: int) -> void:
	var p := puffs(Color("ffd35a"), amount, 0.45, 0.014, Vector3.ONE * 0.01, 1.3)
	p.color = Color("ffe28a")
	p.position = at
	p.spread = 70.0
	p.gravity = Vector3(0, -4.0, 0)
	p.one_shot = true
	p.explosiveness = 1.0
	p.finished.connect(p.queue_free)
	p.restart()


func caption() -> String:
	return ("Encender: " if step == Step.OUT else "Cocinar: ") + called


## The life circle stays in sight, to see it fill.
func stays(item: Node) -> bool:
	return super(item) or item.is_in_group("life_circle")


func _process(delta: float) -> void:
	Sfx.sustain(crackle, step != Step.OUT and away() < 7.0, WARMTH if open else WARMTH * clampf(1.0 - away() / 7.0, 0.0, 1.0), 1.0)
	if step == Step.ROAST and not busy:
		cook(delta)


func begin() -> void:
	await come(ZOOM, PITCH, AIM)
	show_keys()
	busy = false


func use() -> void:
	if step == Step.OUT:
		rub(get_physics_process_delta_time())
	if Input.is_action_just_pressed("touch"):
		match step:
			Step.LIT: hang()
			Step.ROAST: take_off()
	elif step == Step.ROAST:
		return
	elif Input.is_action_just_pressed("cancel"):
		spark.visible = false
		stop_rubbing()
		await leave()
		spark.visible = step == Step.OUT
	elif step == Step.LIT and foods().size() > 1:
		var turn := int(Input.is_action_just_pressed("move_right")) - int(Input.is_action_just_pressed("move_left"))
		if turn != 0:
			choice = wrapi(choice + turn, 0, foods().size())
			Sfx.ui("ui_move")
			show_keys()


## What can be roasted now: the fish in the basket, and always a corn cob.
func foods() -> Array:
	return fishing.basket.keys() + [CORN]


func name_of(id: String) -> String:
	return "Choclo" if id == CORN else Fish.SPECIES[id].name


func show_keys() -> void:
	var touch := Controls.key("touch")
	var exit := [Controls.key("cancel"), "Dejar"]
	match step:
		Step.OUT:
			on_pad = Controls.on_pad()
			hint_keys([["Stick der. < >" if on_pad else "< >", "¡Izquierda y derecha, rápido!"], exit] as Array[Array])
		Step.LIT:
			choice = mini(choice, foods().size() - 1)
			var id: String = foods()[choice]
			var keys: Array[Array] = [[touch, "Asar: %s%s" % [name_of(id), " x%d" % fishing.basket[id] if fishing.basket.has(id) else ""]]]
			if foods().size() > 1:
				keys.append(["< >", "Cambiar"])
			keys.append(exit)
			hint_keys(keys)
		Step.ROAST:
			hint_keys([[touch, "¡Sácalo ya!" if ready_shown else "Sacar"]] as Array[Array])


## The right stick on a pad; the left and right keys on a keyboard.
func pushed() -> int:
	if Controls.on_pad():
		var tilt := Input.get_joy_axis(maxi(Controls.device, 0), JOY_AXIS_RIGHT_X)
		return int(signf(tilt)) if absf(tilt) > STICK else 0
	for way: Array in [["move_left", -1], ["move_right", 1]]:
		if Input.is_action_just_pressed(way[0]):
			return way[1]
	return 0


func rub(delta: float) -> void:
	if on_pad != Controls.on_pad():
		show_keys()
	if bar == null:
		show_bar()
	flint.visible = true
	steel.visible = true
	flint.position = STRIKE_AT + Vector3(0, -0.03, 0)
	waited += delta
	var now := pushed()
	if now != 0 and now != side:
		side = now
		waited = 0.0
		stroke()
	elif waited > PATIENCE:
		heat = maxf(heat - COOLING * delta, 0.0)
	steel.position = steel.position.lerp(STRIKE_AT + Vector3(0.13 * side, 0.06, 0.03), 1.0 - exp(-32.0 * delta))
	steel.rotation.z = lerpf(steel.rotation.z, -0.75 * side, 1.0 - exp(-32.0 * delta))
	smoke.emitting = heat > 0.35
	bar_fill.size.x = (BAR.x - 6.0) * heat
	for coal in coals:
		coal.emission_energy_multiplier = heat * 0.9
	if heat >= 1.0:
		light_up()


func stroke() -> void:
	heat = minf(heat + 1.0 / STROKES, 1.0)
	Sfx.at("flint", global_position)
	Controls.rumble(0.25 + heat * 0.4, heat * 0.4, 0.08)
	sparks(STRIKE_AT, 6 + int(heat * 20.0))


func light_up() -> void:
	busy = true
	clear_hint()
	stop_rubbing()
	await ignite()
	show_keys()
	busy = false


func stop_rubbing() -> void:
	heat = 0.0
	side = 0
	flint.visible = false
	steel.visible = false
	if step == Step.OUT:
		smoke.emitting = false
	if bar:
		bar.queue_free()
		bar = null


## How close it is to catching fire.
func show_bar() -> void:
	bar = Panel.new()
	var frame := StyleBoxFlat.new()
	frame.bg_color = UiKit.INK
	frame.border_color = UiKit.PAPER
	frame.set_border_width_all(2)
	bar.add_theme_stylebox_override("panel", frame)
	bar.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	bar.offset_left = -BAR.x * 0.5
	bar.offset_right = BAR.x * 0.5
	bar.offset_top = -100.0
	bar.offset_bottom = -100.0 + BAR.y
	bar_fill = ColorRect.new()
	bar_fill.color = Color("ff9a3c")
	bar_fill.position = Vector2(3, 3)
	bar_fill.size = Vector2(0, BAR.y - 6.0)
	bar.add_child(bar_fill)
	interface().add_child(bar)


func ignite() -> void:
	Sfx.at("ignite", global_position)
	Controls.rumble(0.3, 0.5, 0.35)
	step = Step.LIT
	flames.emitting = true
	smoke.emitting = true
	glow = FlickerLight.new()
	glow.amount = 0.2
	glow.light_color = Color("ff9a48")
	glow.light_energy = 2.4
	glow.omni_range = 6.0
	glow.position = Vector3(0, 0.6, 0.7) if indoors else Vector3(0, 0.75, 0.3)
	add_child(glow)
	glow.base_energy = 0.0
	var warm := create_tween().set_parallel()
	warm.tween_property(glow, "base_energy", 2.4, 0.7)
	for coal in coals:
		warm.tween_property(coal, "emission_energy_multiplier", 2.2, 0.9)
	await warm.finished


func hang() -> void:
	busy = true
	clear_hint()
	food = foods()[choice]
	if food != CORN:
		fishing.basket[food] -= 1
		if fishing.basket[food] == 0:
			fishing.basket.erase(food)
	picture = cob() if food == CORN else Fish.SHEET.get_image().get_region(Rect2i(Fish.icon(food).region))
	picture.convert(Image.FORMAT_RGBA8)
	meal.texture = ImageTexture.create_from_image(picture)
	meal.modulate = RAW
	meal.scale = Vector3.ONE
	meal.visible = true
	meal.position = Vector3(0, SPIT + 0.5, 0.25)
	roast = 0.0
	ready_shown = false
	var drop := create_tween().set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	drop.tween_property(meal, "position", Vector3(0, SPIT, 0.03), 0.45)
	await drop.finished
	Sfx.at("sizzle", global_position)
	step = Step.ROAST
	show_keys()
	busy = false


func cook(delta: float) -> void:
	var before := roast
	roast = minf(roast + delta / ROAST_TIME, 1.0)
	meal.rotation.z = sin(Time.get_ticks_msec() * 0.003) * 0.05
	meal.modulate = RAW.lerp(GOLDEN, minf(roast / DONE, 1.0)) if roast < BURNT else GOLDEN.lerp(COAL, minf((roast - BURNT) / 0.14, 1.0))
	if before < DONE and roast >= DONE:
		ready_shown = true
		show_keys()
		Sfx.at("bite", global_position)
		sparks(meal.position, 16)
	elif before < BURNT and roast >= BURNT:
		ready_shown = false
		show_keys()
		Sfx.at("sizzle", global_position)


func take_off() -> void:
	busy = true
	clear_hint()
	step = Step.LIT
	meal.rotation.z = 0.0
	var good := roast >= DONE and roast < BURNT
	Levels.main.announce("¡En su punto!" if good else ("Quemado" if roast >= BURNT else "Le faltaba"))
	var up := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	up.tween_method(bring, 0.0, 1.0, 0.7)
	await up.finished
	for i in BITES:
		bite(i + 1)
		Sfx.at("crunch", global_position)
		Controls.rumble(0.25, 0.1, 0.1)
		sparks(meal.position + Vector3(0.1, 0, 0), 5)
		await get_tree().create_timer(0.42, false).timeout
	meal.visible = false
	var heal: int = EXTRA + (0 if food == CORN else int(Fish.SPECIES[food].heal)) if good else (0 if roast >= BURNT else 1)
	if heal > 0:
		player.get_node("Combat").heal(heal)
	show_keys()
	busy = false


## From the spit to just in front of the camera.
func bring(amount: float) -> void:
	var view := camera.global_basis
	var mouth := to_local(camera.global_position - view.z * 0.75 - view.y * 0.06)
	meal.position = Vector3(0, SPIT, 0.03).lerp(mouth, amount)


## Every bite takes a third of what is drawn, with a ragged edge.
func bite(count: int) -> void:
	var used := picture.get_used_rect()
	var edge := used.position.x + int(used.size.x * (1.0 - float(count) / BITES))
	var rest := picture.duplicate() as Image
	for y in rest.get_height():
		for x in range(maxi(edge + [0, 1, 2, 1][(y / 2) % 4], 0), rest.get_width()):
			rest.set_pixel(x, y, Color.TRANSPARENT)
	meal.texture = ImageTexture.create_from_image(rest)


func cob() -> Image:
	var image := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	for y in range(11, 21):
		for x in range(6, 30):
			var from := Vector2((x - 17.5) / 12.5, (y - 15.5) / 5.0)
			if from.length() > 1.0:
				continue
			var color := Color("ffd84a") if (x / 2 + y / 2) % 2 else Color("f2b632")
			if from.length() > 0.84:
				color = Color("8a5320")
			elif y > 17:
				color = color.darkened(0.15)
			image.set_pixel(x, y, color)
	for i in 9:
		for thick in 2:
			image.set_pixel(3 + i, 12 + i / 3 + thick, Color("6fae3e"))
			image.set_pixel(3 + i, 19 - i / 3 - thick, Color("4b8230"))
	return image
