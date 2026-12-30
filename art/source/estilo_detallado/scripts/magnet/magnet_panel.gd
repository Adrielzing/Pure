extends PanelContainer

var picture: TextureRect
var words: Label
var style: StyleBoxFlat
var magnet: Magnet


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	style = StyleBoxFlat.new()
	style.bg_color = Color("1c1430", 0.88)
	style.set_border_width_all(3)
	style.set_content_margin_all(10)
	style.anti_aliasing = false
	add_theme_stylebox_override("panel", style)
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 12)
	add_child(line)
	picture = TextureRect.new()
	picture.custom_minimum_size = Vector2(64, 64)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	line.add_child(picture)
	words = Label.new()
	words.add_theme_font_size_override("font_size", 17)
	words.add_theme_color_override("font_color", Color("f3e3c0"))
	line.add_child(words)
	visible = false
	magnet = get_tree().get_first_node_in_group("player").get_node("Magnet")
	magnet.changed.connect(refresh)
	get_tree().get_first_node_in_group("controls").changed.connect(refresh)


func refresh() -> void:
	visible = magnet.owned and magnet.equipped
	picture.texture = magnet.icon()
	style.border_color = Magnet.COLORS[magnet.pole]
	words.text = "%s  Imán: %s\n%s  Cambiar polo\n%s  %s" % [
		Controls.key("magnet"), "atrae" if magnet.pole == Magnet.ATTRACT else "repele",
		Controls.key("pole"), Controls.key("ride"), "Bajar de la patineta" if magnet.player.riding else "Patineta (con tabla)"]
	reset_size()
