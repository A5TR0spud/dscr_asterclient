extends Control
class_name LibraryEntry

@export var folder_icon: Texture2D
@export var transmission_icon: Texture2D

@onready var name_label: Label = $StackBox/ScrollContainer/Label
@onready var button: Button = $MarginContainer/Button
@onready var tex: TextureRect = $StackBox/MarginContainer/TextureRect

var _trans_name: String = ""
var _is_folder: bool = false

signal pressed(trans_name: String, is_folder: bool)
signal right_clicked(obj: LibraryEntry)

func set_disabled(disabled: bool):
	button.disabled = disabled
	button.mouse_default_cursor_shape = Control.CURSOR_ARROW if disabled else Control.CURSOR_POINTING_HAND
	get_viewport().update_mouse_cursor_state.call_deferred()

func set_is_folder(is_folder: bool = _is_folder):
	_is_folder = is_folder
	if is_node_ready():
		tex.texture = folder_icon if is_folder else transmission_icon

func set_t_name(new_name: String = _trans_name):
	_trans_name = new_name
	if is_node_ready():
		name_label.text = new_name
		button.tooltip_text = new_name

func get_t_name() -> String:
	return _trans_name

func _ready():
	set_t_name()
	set_is_folder()

func _on_button_pressed():
	pressed.emit(_trans_name, _is_folder)

func _gui_input(event: InputEvent):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			right_clicked.emit(self)
