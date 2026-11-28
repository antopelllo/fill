class_name TouchScrollContainer
extends ScrollContainer

## Macht ScrollContainer auf Touch-Geräten von überall bedienbar.
##
## Godot kann per Touch nur dann scrollen, wenn der Finger auf einem Control
## mit MOUSE_FILTER_PASS beginnt. Standardmäßig stehen Buttons/Panels auf STOP,
## dadurch musste man im Elternbereich eine freie Fläche treffen.
##
## Dieses Skript setzt alle nicht-interaktiven Kinder rekursiv auf PASS und
## lässt echte Drag-Controls (Slider, Textfelder, verschachtelte Scroller) in
## Ruhe. Die Deadzone verhindert, dass ein kurzer Tipp als Scrollen gilt.

@export var deadzone := 12

const KEEP_STOP := [
	"HSlider", "VSlider", "Range", "LineEdit", "TextEdit",
	"SpinBox", "ScrollContainer", "GraphEdit"
]


func _ready() -> void:
	scroll_deadzone = maxi(deadzone, 0)
	_apply_mouse_filter(self)


func _apply_mouse_filter(node: Node) -> void:
	for child in node.get_children():
		if child is Control:
			var control := child as Control
			var keep := false
			for type_name in KEEP_STOP:
				if control.is_class(type_name):
					keep = true
					break
			if not keep and control.mouse_filter != Control.MOUSE_FILTER_IGNORE:
				control.mouse_filter = Control.MOUSE_FILTER_PASS
		_apply_mouse_filter(child)
