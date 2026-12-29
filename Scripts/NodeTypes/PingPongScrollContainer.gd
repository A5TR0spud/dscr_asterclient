@icon("uid://1yw2qrc8vwk8")
@tool
extends ScrollContainer
class_name PingPongScrollContainer

@export_custom(PROPERTY_HINT_NONE, "suffix:s") var wait_time: float = 2 * Main.HE6_HALF_LIFE
@export_custom(PROPERTY_HINT_NONE, "suffix:px/s") var speed: float = 6.0


func _ready():
	horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll_horizontal_by_default = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	self.set_process(true)

var _going_right: bool = true
func _process(delta):
	if not _going_right:
		delta *= -1
	var _h_scroll: HScrollBar = get_h_scroll_bar()
	_h_scroll.value += delta * speed
	if _h_scroll.value >= _h_scroll.max_value - _h_scroll.page or _h_scroll.value <= 0:
		_going_right = not _going_right
		get_tree().create_timer(wait_time).timeout.connect(self.set_process.bind(true))
		self.set_process(false)
