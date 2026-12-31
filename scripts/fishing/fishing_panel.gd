extends Control
## "Fish here" in front of the water, and the tension of the line during the fight.

const BAR := Vector2(460, 26)
const SAFE := Color("6fe07a")
const WARM := Color("ffd35a")
const DANGER := Color("ff5a4d")

var fishing: Fishing
var hint: PanelContainer
var hint_line: HBoxContainer
var advice: Label
var shown := ""


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	fishing = get_tree().get_first_node_in_group("player").get_node("Fishing")
	hint = UiKit.box(UiKit.band(60, 10))
	hint.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	hint.grow_horizontal = Control.GROW_DIRECTION_BOTH
	hint.grow_vertical = Control.GROW_DIRECTION_BEGIN
	hint.offset_top = -170
	hint.offset_bottom = -170
	hint_line = UiKit.row(12)
	hint.add_child(hint_line)
	add_child(hint)
	advice = UiKit.outlined("", 34, UiKit.PAPER)
	advice.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	advice.grow_horizontal = Control.GROW_DIRECTION_BOTH
	advice.offset_top = -274
	advice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(advice)
	get_tree().get_first_node_in_group("controls").changed.connect(func() -> void: shown = "")


func _physics_process(_delta: float) -> void:
	say(words())
	var fight := fishing.step == Fishing.Step.FIGHT
	# During the fight the bar takes the place of the hint.
	hint.offset_bottom = -104.0 if fight else -170.0
	hint.offset_top = hint.offset_bottom - hint.size.y
	advice.visible = fight
	if fight:
		advice.text = "¡Suelta!" if fishing.burst else "¡Jala!"
		advice.add_theme_color_override("font_color", DANGER if fishing.burst else SAFE)
	queue_redraw()


func words() -> String:
	match fishing.step:
		Fishing.Step.IDLE:
			return "Pescar: " + Fishing.TOOLS[fishing.time_eye.prepared].name if fishing.can_fish() else ""
		Fishing.Step.AIM:
			return "Suelta para lanzar"
		Fishing.Step.WAIT:
			return "Espera a que pique"
		Fishing.Step.BITE:
			return "¡Ahora!"
		Fishing.Step.FIGHT:
			return "Mantén para jalar"
	return ""


func say(text: String) -> void:
	hint.visible = text != ""
	if text == "" or text == shown:
		return
	shown = text
	UiKit.clear(hint_line)
	if fishing.step != Fishing.Step.WAIT:
		hint_line.add_child(UiKit.key(Controls.key("fish")))
	hint_line.add_child(UiKit.outlined(text, 28, UiKit.PAPER))
	hint.reset_size()


func _draw() -> void:
	if fishing.step != Fishing.Step.FIGHT:
		return
	var at := Vector2((size.x - BAR.x) * 0.5, size.y - 226.0)
	if fishing.tension > 0.75:
		at.x += sin(Time.get_ticks_msec() * 0.06) * 4.0
	draw_rect(Rect2(at - Vector2.ONE * 6.0, BAR + Vector2.ONE * 12.0), UiKit.INK)
	draw_rect(Rect2(at - Vector2.ONE * 3.0, BAR + Vector2.ONE * 6.0), UiKit.PAPER)
	draw_rect(Rect2(at, BAR), Color("2c2348"))
	var tone := SAFE.lerp(WARM, clampf(fishing.tension / 0.55, 0.0, 1.0)) if fishing.tension < 0.55 else WARM.lerp(DANGER, (fishing.tension - 0.55) / 0.3)
	draw_rect(Rect2(at, Vector2(snappedf(BAR.x * fishing.tension, 4.0), BAR.y)), tone)
	var rest := Rect2(at + Vector2(0, BAR.y + 12.0), Vector2(BAR.x, 8))
	draw_rect(rest.grow(3.0), UiKit.INK)
	draw_rect(Rect2(rest.position, Vector2(snappedf(BAR.x * fishing.stamina / fishing.full_stamina, 4.0), rest.size.y)), UiKit.CYAN)
	draw_rect(Rect2(at + Vector2(BAR.x * 0.8, 0), Vector2(4, BAR.y)), DANGER)
