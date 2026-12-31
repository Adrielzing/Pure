class_name UiKit
extends RefCounted

const INK := Color("1c1430")
const PAPER := Color("f3e3c0")
const CYAN := Color("6ff5e8")
const GOLD := Color("ffd35a")
const PANEL := preload("res://art/ui/panel.png")
const SLOT := preload("res://art/ui/slot.png")
const SLOT_ACTIVE := preload("res://art/ui/slot_active.png")
const KEY := preload("res://art/ui/key.png")
const KEY_FONT := preload("res://art/fonts/Silkscreen.ttf")


static func patch(texture: Texture2D, edge: int, margin: int, tint := Color.WHITE) -> StyleBoxTexture:
	var style := StyleBoxTexture.new()
	style.texture = texture
	style.set_texture_margin_all(edge)
	style.set_content_margin_all(margin)
	style.modulate_color = tint
	return style


static func panel(margin: int) -> StyleBoxTexture:
	return patch(PANEL, 24, margin)


static func slot(active: bool, tint: Color, margin: int) -> StyleBoxTexture:
	return patch(SLOT_ACTIVE, 15, margin, tint) if active else patch(SLOT, 12, margin)


static func box(style: StyleBox) -> PanelContainer:
	var container := PanelContainer.new()
	container.add_theme_stylebox_override("panel", style)
	container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return container


static func row(gap: int) -> HBoxContainer:
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", gap)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return line


static func column(gap: int) -> VBoxContainer:
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", gap)
	stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return stack


static func text(content: String, size_px: int, color: Color) -> Label:
	var label := Label.new()
	label.text = content
	label.add_theme_font_size_override("font_size", size_px)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_shadow_color", Color("0e081c"))
	label.add_theme_constant_override("shadow_offset_x", 0)
	label.add_theme_constant_override("shadow_offset_y", 2)
	return label


static func outlined(content: String, size_px: int, color: Color) -> Label:
	var label := text(content, size_px, color)
	label.remove_theme_color_override("font_shadow_color")
	label.add_theme_color_override("font_outline_color", INK)
	label.add_theme_constant_override("outline_size", 8)
	return label


static func space(width: float) -> Control:
	var gap := Control.new()
	gap.custom_minimum_size.x = width
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return gap


static func band(side: int, margin: int) -> StyleBoxTexture:
	var fade := Gradient.new()
	fade.offsets = [0.0, 0.25, 0.75, 1.0]
	fade.colors = [Color(INK, 0.0), Color(INK, 0.88), Color(INK, 0.88), Color(INK, 0.0)]
	var ramp := GradientTexture2D.new()
	ramp.gradient = fade
	var style := StyleBoxTexture.new()
	style.texture = ramp
	style.set_content_margin_all(margin)
	style.content_margin_left = side
	style.content_margin_right = side
	return style


static func picture(size_px: Vector2, texture: Texture2D = null) -> TextureRect:
	var rect := TextureRect.new()
	rect.texture = texture
	rect.custom_minimum_size = size_px
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rect.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rect


static func key(caption: String) -> PanelContainer:
	var style := patch(KEY, 6, 8)
	style.content_margin_top = 0
	style.content_margin_bottom = 3
	var cap := box(style)
	cap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	cap.custom_minimum_size.x = 30
	var label := text(caption, 18, INK)
	label.add_theme_font_override("font", KEY_FONT)
	label.remove_theme_color_override("font_shadow_color")
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cap.add_child(label)
	return cap


## A row at the bottom of the screen with pairs of key and what it does.
static func keys(pairs: Array) -> HBoxContainer:
	var line := row(12)
	line.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	line.grow_horizontal = Control.GROW_DIRECTION_BOTH
	line.offset_top = -74
	for pair: Array in pairs:
		line.add_child(key(pair[0]))
		line.add_child(outlined(pair[1], 28, PAPER))
		line.add_child(space(10))
	return line


static func rule(color: Color) -> ColorRect:
	var line := ColorRect.new()
	line.color = color
	line.custom_minimum_size.y = 3
	line.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return line


static func clear(parent: Node) -> void:
	for child in parent.get_children():
		parent.remove_child(child)
		child.queue_free()
