extends Node

@warning_ignore_start("unused_signal")

signal reload_dict
signal reload_settings
signal reload_nicknames
signal reload_image_inversion
signal reload_library
signal reload_localization
signal post_load
signal reload_dict_support
signal connected_user_change
signal notification_status_changed

@warning_ignore_restore("unused_signal")

func _ready():
	reload_dict.connect(_check_m0_ui_to_reload_localization)
	reload_dict_support.connect(_check_m0_ui_to_reload_localization)

func _check_m0_ui_to_reload_localization() -> void:
	if SettingsHandler.use_m0_ui:
		reload_localization.emit()
