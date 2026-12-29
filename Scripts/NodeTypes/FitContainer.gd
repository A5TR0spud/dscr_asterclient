@icon("FitContainer.svg")
@tool
extends Container
## Custom implementation of [AspectRatioContainer] that scales alongside its children rather than independently.
class_name FitContainer

enum FitMode {
	## The width of the parent controls the height of the child.
	WIDTH_CONTROLS_HEIGHT,
	## The height of the parent controls the width of the child.
	HEIGHT_CONTROLS_WIDTH
}

@export var mode: FitMode = FitMode.WIDTH_CONTROLS_HEIGHT:
	set(value):
		mode = value
		_queue_refresh()
## This is width divided by height
@export var ratio: float = 1.0:
	set(value):
		ratio = maxf(value, 1e-19)
		_queue_refresh()

var _refresh_is_queued: bool = false

func _queue_refresh():
	_refresh_is_queued = true
	_refresh.call_deferred()

func _refresh() -> void:
	if not _refresh_is_queued:
		return
	_refresh_is_queued = false
	update_minimum_size()
	update_maximum_size()
	var r: Rect2 = get_rect()
	r.position = Vector2.ZERO
	if mode == FitMode.HEIGHT_CONTROLS_WIDTH:
		r.size.x = ratio * r.size.y
	elif mode == FitMode.WIDTH_CONTROLS_HEIGHT:
		r.size.y = r.size.x / ratio
	for c: Node in get_children(true):
		if c is Control:
			fit_child_in_rect(c, r)

func _notification(what):
	if (
		what == NOTIFICATION_RESIZED or
		what == NOTIFICATION_READY or
		what == NOTIFICATION_SORT_CHILDREN or
		what == NOTIFICATION_PARENTED or
		what == NOTIFICATION_ENTER_TREE
	):
		_queue_refresh()

func _get_minimum_size() -> Vector2:
	var space: Vector2 = size
	var o: Vector2 = Vector2.ZERO
	if mode == FitMode.HEIGHT_CONTROLS_WIDTH:
		o.x = ratio * space.y
	elif mode == FitMode.WIDTH_CONTROLS_HEIGHT:
		o.y = space.x / ratio
	return o

func _get_maximum_size() -> Vector2:
	var space: Vector2 = size
	var o: Vector2 = Vector2(-1, -1)
	if mode == FitMode.HEIGHT_CONTROLS_WIDTH:
		o.x = ratio * space.y
	elif mode == FitMode.WIDTH_CONTROLS_HEIGHT:
		o.y = space.x / ratio
	return o
