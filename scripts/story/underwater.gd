class_name Underwater
extends SubViewportContainer
## The water seen from inside, drawn in big pixels: a carp minds its own business until a hook comes down.

const SHRINK := 4


static func open(parent: Node) -> Pond:
	var window := Underwater.new()
	window.name = "Underwater"
	window.stretch = true
	window.stretch_shrink = SHRINK
	window.mouse_filter = Control.MOUSE_FILTER_IGNORE
	window.set_anchors_preset(Control.PRESET_FULL_RECT)
	window.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var view := SubViewport.new()
	view.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	view.snap_2d_transforms_to_pixel = true
	window.add_child(view)
	var pond := Pond.new()
	pond.window = window
	view.add_child(pond)
	parent.add_child(window)
	parent.move_child(window, 0)
	return pond
