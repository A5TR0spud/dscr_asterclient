@icon("uid://c48pvpwc14vy")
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
		_refresh()
## This is width divided by height
@export var aspect_ratio: float = 1.0:
	set(value):
		aspect_ratio = maxf(value, 1e-19)
		_refresh()

func _refresh() -> void:
	update_minimum_size()
	update_maximum_size()
	if get_child_count() > 0:
		var r: Rect2 = get_rect()
		r.position = Vector2.ZERO
		if mode == FitMode.HEIGHT_CONTROLS_WIDTH:
			r.size.x = aspect_ratio * r.size.y
		elif mode == FitMode.WIDTH_CONTROLS_HEIGHT:
			r.size.y = r.size.x / aspect_ratio
		fit_child_in_rect(get_child(0), r)

func _notification(what):
	if (
		what == NOTIFICATION_RESIZED or
		what == NOTIFICATION_SORT_CHILDREN or
		what == NOTIFICATION_PARENTED or
		what == NOTIFICATION_ENTER_TREE
	):
		_refresh()
	if what == NOTIFICATION_CHILD_ORDER_CHANGED:
		update_configuration_warnings()

func _get_configuration_warnings() -> PackedStringArray:
	if get_child_count() != 1:
		return ["Should only have 1 child"]
	return []

func _get_minimum_size() -> Vector2:
	var space: Vector2 = size
	var o: Vector2 = Vector2.ZERO
	if mode == FitMode.HEIGHT_CONTROLS_WIDTH:
		o.x = aspect_ratio * space.y
	elif mode == FitMode.WIDTH_CONTROLS_HEIGHT:
		o.y = space.x / aspect_ratio
	return o

func _get_maximum_size() -> Vector2:
	var space: Vector2 = size
	var o: Vector2 = Vector2(-1, -1)
	if mode == FitMode.HEIGHT_CONTROLS_WIDTH:
		o.x = aspect_ratio * space.y
	elif mode == FitMode.WIDTH_CONTROLS_HEIGHT:
		o.y = space.x / aspect_ratio
	return o
