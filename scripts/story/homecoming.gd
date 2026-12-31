class_name Homecoming
extends StoryScene
## Fifth scene: supper at home, and then the valley is free to walk. Four books tell of the four gifts; with all of
## them read, the family hears about it at the table, and from then on the days go by and the valley is there to explore.

enum Part { SUPPER, FREE, TOLD, EXPLORE }

## Hour at which they sit down to eat, with some light left for going out.
const SUPPER_AT := 17.0 * 60.0
## Where the father is when it is too late for the sheep.
const AT_NIGHT := Vector3(2.1, 0, -1.55)

const OVERLOOK := Vector3(23.4, 0, -2.4)
const SEAT := Vector3(2.75, 0.05, -0.2)
## At the far side of the table, which hides their legs.
const SEATS := {"papa": Vector3(-0.35, -0.12, -1.1), "mama": Vector3(0.65, -0.12, -1.12), "hermano": Vector3(1.6, -0.12, -1.08)}
const NAMES := {"mama": MOTHER, "papa": FATHER, "hermano": HIM}
const TABLE := Vector3(0.6, 0.78, -0.35)
const ZOOM := 0.82
const FIELDS := [["sheep", Rect2(-7.6, 3.9, 6.4, 2.6), 5], ["cow", Rect2(17.6, 3.2, 7.4, 3.0), 3], ["hen", Rect2(8.6, -2.8, 2.4, 2.2), 4], ["pig", Rect2(14.4, 1.9, 2.4, 1.6), 1]]
## Books that are not in the rooms from the start: by the place of their house, and out in the open.
const BOOKS := {"ojo": ["biblioteca", Vector3(-0.42, 0.77, -0.15)], "iman": ["taller", Vector3(1.75, 0.77, -2.05)]}

var home: HouseDoor
var family := {}
var supper := Node3D.new()
var gifts := Gifts.new()
var sails: Node3D
## Nothing of the free walk works while the story talks.
var busy := true
## What was read when the scene is opened without a game to save.
var read_here: Array = []

@onready var prompt: Control = get_tree().get_first_node_in_group("abstraction_panel")


static func furnish(level: Level, town: String) -> void:
	if town == "valle":
		level.add_child(Homecoming.new())


func _ready() -> void:
	begin(Part.size())
	brother.visible = false
	brother.process_mode = Node.PROCESS_MODE_DISABLED
	sails = get_parent().get_node("Windmill/Sails")
	for entry: Array in FIELDS:
		Animal.put(self, entry[0], entry[1], entry[2])
	add_book("destello", self, OVERLOOK + Vector3(0, 0.53, 0))
	play.call_deferred()


## The rooms are made at once, so that their books are there before anybody goes in.
func open_houses() -> void:
	for door: HouseDoor in get_parent().find_children("HouseDoor", "HouseDoor", true, false):
		door.build_room()
		for heart: Node in door.room.find_children("*", "HeartPickup", true, false):
			heart.queue_free()
		if door.kind == "familia":
			home = door
		for id: String in BOOKS:
			if BOOKS[id][0] == door.kind:
				add_book(id, door.room, BOOKS[id][1])
		if door.kind == "biblioteca":
			for page: Node3D in door.room.find_children("Page*", "MeshInstance3D", true, false):
				page.visible = false
	for book: Book in home.room.find_children("Book*", "Book", true, false):
		book.read.connect(on_read.bind(book.id))
	var hearth: Campfire = home.room.find_children("HearthFire", "Campfire", true, false)[0]
	hearth.ignite()
	hearth.remove_from_group("close_ups")
	hearth.set_physics_process(false)
	hearth.spark.visible = false


func add_book(id: String, parent: Node3D, at: Vector3) -> void:
	var book := Book.new()
	book.id = id
	book.position = at
	parent.add_child(book)
	book.read.connect(on_read.bind(id))


func _physics_process(delta: float) -> void:
	sails.rotation.z -= delta * 0.5
	# The glove, asleep in the story, is who usually clears it.
	if busy or player.reading or not CloseUp.at_hand(get_tree()):
		prompt.show_prompt("")
	bring_father()
	tick.emit()


## He comes home at night, while nobody is looking.
func bring_father() -> void:
	if busy or Levels.main.travelling or Levels.main.inside == home or Daytime.is_night() == family.has("papa"):
		return
	if family.has("papa"):
		family.papa.queue_free()
		family.erase("papa")
	else:
		add_father(AT_NIGHT)


func add_father(at: Vector3) -> void:
	var father := Person.new()
	father.id = "papa"
	father.position = at
	home.room.add_child(father)
	family.papa = father


func play() -> void:
	open_houses()
	be_home()
	interface().add_child(gifts)
	interface().move_child(gifts, 0)
	gifts.visible = part != Part.SUPPER
	for id: String in seen():
		if gifts.slots.has(id):
			gifts.reveal(id, true)
	if part == Part.SUPPER:
		Daytime.minutes = SUPPER_AT
		await have_supper()
		part = Part.FREE
		keep()
	else:
		sit_down([])
	if part != Part.EXPLORE:
		await walk_freely()
		await tell_them()
		part = Part.EXPLORE
		keep()
	explore()


func seen() -> Array:
	return Saves.data.get_or_add("read", []) if Saves.is_story() else read_here


## Everybody starts indoors, without having come in through the door.
func be_home() -> void:
	become_small(home.room.global_position + SEAT)
	Levels.main.inside = home
	camera.minimum = Vector2(home.room.global_position.x, 0.2)
	camera.maximum = camera.minimum
	home.dress(HouseDoor.LIGHT)
	for one: Person in home.room.find_children("*", "Person", true, false):
		family[one.id] = one
	take_control(true)
	player.turn(Vector2.LEFT)


func take_control(on: bool) -> void:
	busy = on
	rooted = on
	player.still = on
	Daytime.held = on
	player.clock = 0.0
	for book: Book in get_tree().root.find_children("*", "Book", true, false):
		book.spark.visible = not on


func settle_on(at: Vector3, zoom: float, down: float) -> void:
	middle.global_position = home.room.global_position + at
	camera.target = middle
	camera.zoom = zoom
	camera.shift = Vector3(at.x, -down, at.z - 0.2)
	settle()


# Supper


## Puts the wanted ones at the table and sends the others to what they do.
func sit_down(who: Array) -> void:
	if who.has("papa") and not family.has("papa"):
		add_father(SEATS.papa)
	for id: String in family.keys():
		var one: Person = family[id]
		one.quiet = who.has(id)
		one.spark.visible = not one.quiet
		if who.has(id):
			one.position = SEATS[id]
		elif id == "papa" and Daytime.is_night():
			one.position = AT_NIGHT
		elif id == "papa":
			family.erase(id)
			one.queue_free()
		else:
			one.position = People.ALL[id].at
	if Daytime.is_night() and not family.has("papa"):
		add_father(AT_NIGHT)


func have_supper() -> void:
	sit_down(SEATS.keys())
	set_table()
	settle_on(Vector3(1.1, 0, -0.5), 0.5, 0.62)
	await pause_for(1.1)
	await say(HomecomingLines.SUPPER)
	await ask(HomecomingLines.LEARNED)
	await say(HomecomingLines.AFTER)
	hush()
	await Levels.main.fade(1.0)
	supper.queue_free()
	sit_down([])
	await pause_for(0.5)


func set_table() -> void:
	home.room.add_child(supper)
	supper.position = TABLE
	var clay := Color("e8d2ac")
	for x: float in [-0.95, 0.05, 1.0]:
		dish(Vector3(x, 0, -0.2), clay)
	dish(Vector3(1.3, 0, 0.2), clay)
	block(Vector3(0.44, 0.3, 0.44), Vector3(-0.2, 0.15, 0.12), Color("4a4254"))
	block(Vector3(0.36, 0.02, 0.36), Vector3(-0.2, 0.31, 0.12), Color("e8a040"))
	block(Vector3(0.5, 0.16, 0.24), Vector3(0.6, 0.08, 0.16), Color("c88440"))
	block(Vector3(0.4, 0.05, 0.16), Vector3(0.6, 0.18, 0.16), Color("e8b068"))
	var light := OmniLight3D.new()
	light.light_color = Color("ffc880")
	light.light_energy = 1.1
	light.omni_range = 3.4
	light.position = Vector3(0.2, 1.2, 0.9)
	supper.add_child(light)


func dish(at: Vector3, color: Color) -> void:
	block(Vector3(0.34, 0.03, 0.3), at + Vector3(0, 0.015, 0), color)
	block(Vector3(0.22, 0.08, 0.2), at + Vector3(0, 0.05, 0), Color("a85c58"))
	block(Vector3(0.17, 0.02, 0.15), at + Vector3(0, 0.09, 0), Color("e8a040"))


func block(size: Vector3, at: Vector3, color: Color) -> void:
	var mesh := MeshInstance3D.new()
	mesh.mesh = BoxMesh.new()
	mesh.mesh.size = size
	var paint := StandardMaterial3D.new()
	paint.albedo_color = color
	paint.roughness = 1.0
	mesh.material_override = paint
	mesh.position = at
	supper.add_child(mesh)


func spell(who: String, words: String) -> void:
	var one: Variant = NAMES.find_key(who)
	var speaker: Person = family.get(one) if one else null
	if speaker:
		speaker.speaking = true
	await super(who, words)
	if is_instance_valid(speaker):
		speaker.speaking = false


## Here nobody turns to look at the brother: the family is all around.
func face_him() -> void:
	pass


# The valley


func step_out(keys: Array) -> void:
	player.global_position = home.room.global_position + Vector3(2.4, 0.05, 1.2)
	player.turn(Vector2.DOWN)
	camera.target = player
	camera.shift = Vector3.ZERO
	camera.zoom = ZOOM
	settle()
	gifts.visible = true
	await Levels.main.fade(0.0)
	take_control(false)
	show_keys(keys)
	var shown := hint
	await get_tree().create_timer(8.0).timeout
	if is_instance_valid(shown) and hint == shown:
		show_keys([])


func walk_freely() -> void:
	step_out([[Controls.key("touch"), "Revisar y hablar"], [Controls.key("run"), "Correr"]])
	while part == Part.FREE or busy:
		await tick
	while Levels.main.inside != home or Levels.main.travelling or player.reading or busy:
		await tick


func on_read(id: String) -> void:
	var is_new := not seen().has(id)
	if is_new:
		seen().append(id)
		keep()
	if not is_new or not HomecomingLines.THOUGHTS.has(id):
		return
	take_control(true)
	if gifts.slots.has(id):
		gifts.reveal(id)
	await say(HomecomingLines.THOUGHTS[id])
	if part == Part.FREE and Gifts.ALL.keys().all(func(book: String) -> bool: return seen().has(book)):
		await say(HomecomingLines.ALL_READ)
		part = Part.TOLD
		keep()
	hush()
	# The key that closed the last words must not open the book again.
	await pause_for(0.15)
	take_control(false)


func tell_them() -> void:
	take_control(true)
	show_keys([])
	await Levels.main.fade(1.0)
	sit_down(SEATS.keys())
	player.global_position = home.room.global_position + SEAT
	player.turn(Vector2.LEFT)
	settle_on(Vector3(1.1, 0, -0.5), 0.5, 0.62)
	await pause_for(0.4)
	await Levels.main.fade(0.0)
	await say(HomecomingLines.TOLD)
	await ask(HomecomingLines.LOOKING)
	hush()
	await Levels.main.fade(1.0)
	sit_down([])


## The story lets go: from here on there are only the valley, its hours and whoever lives in it.
func explore() -> void:
	step_out([[Controls.key("touch"), "Revisar, hablar, dormir"], [Controls.key("run"), "Correr"]])
