extends PanelContainer
class_name LocaleMenu

static var instance: LocaleMenu
static var _valid_languages: PackedStringArray = []
@onready var m0: Button = $CenterContainer/VBoxContainer/PanelContainer/VBoxContainer/m0
@onready var language_list: Control = $CenterContainer/VBoxContainer/PanelContainer/VBoxContainer/Langs

func _enter_tree():
	instance = self

static func is_lang_valid(key: String) -> bool:
	if key.is_empty():
		return false
	return key in _valid_languages

func _ready():
	for b: Button in language_list.get_children():
		_valid_languages.append(b.name)
		b.pressed.connect(_select.bind(b.name))
	Main.instance.reload_settings.connect(refresh)

func refresh():
	m0.button_pressed = SettingsHandler.use_m0_ui

static func open():
	instance.show()

func _select(code: String):
	SettingsHandler.validate_and_set_language(code)

func _on_close_pressed():
	instance.hide()

func _on_m_0_toggled(toggled_on: bool):
	SettingsHandler.use_m0_ui = toggled_on
	SettingsHandler.save()
	Main.on_localization_reload()
