extends Control
class_name Library

@onready var name_edit: LineEdit = $Body/HBoxContainer/Editor/Header/TransNameEdit
@onready var words_edit: TransmissionEdit = $Body/HBoxContainer/Editor/VSplitContainer/BottomHalf/TransmissionEdit
@onready var delete_button: ConfirmationButton = $Body/HBoxContainer/Editor/Buttons/Delete
@onready var t_preview: TransEntry = $Body/HBoxContainer/Editor/VSplitContainer/TransHolder/TransmissionEntry
@onready var debounce: Timer = $RefreshDebounce

@onready var path_label: Label = $Body/HBoxContainer/Editor/PathLabel
@onready var browser: LibraryBrowser = $Body/LibraryBrowser

@onready var submit_lang: LocaleNode = $Body/HBoxContainer/Editor/Buttons/Submit/LocaleNode
@onready var rename_button: Button = $Body/HBoxContainer/Editor/Header/RenameButton

@onready var split: VSplitContainer = $Body/HBoxContainer/Editor/VSplitContainer
@onready var bottom_half: Control = $Body/HBoxContainer/Editor/VSplitContainer/BottomHalf

var lib_entry = preload("res://Scenes/LibraryMenu/library_entry.tscn")

var pre_name: String = ""
var current_input: String = ""
var current_transmission: PackedInt64Array = []
var unsaved_changes: bool = false
var pre_path: PackedStringArray = []

static var instance: Library

signal force_select

func _enter_tree():
	instance = self

static func make_transmission(title: String, message: Array):
	instance.pre_name = title
	instance.name_edit.text = title
	instance.current_transmission = message
	instance.pre_path = instance.browser.get_browsed_directory()
	instance.path_label.text = LibraryBrowser.path_to_string(instance.pre_path)
	instance._reload()
	instance.current_input = instance.words_edit.text
	instance.force_select.emit()
	instance.name_edit.grab_focus()
	instance.name_edit.select_all()

func _on_library_browser_directory_forced(path_array):
	pre_path = path_array
	instance.path_label.text = LibraryBrowser.path_to_string(instance.pre_path)

func _on_library_browser_transmission_opened(path_array, tr_name):
	pre_name = tr_name
	name_edit.text = tr_name
	current_transmission = LibraryHandler.get_transmission(path_array, tr_name)
	pre_path = path_array
	instance.path_label.text = LibraryBrowser.path_to_string(instance.pre_path)
	_reload()
	current_input = instance.words_edit.text

func _on_transmission_edit_text_changed():
	debounce.stop()
	debounce.start()

func _on_refresh_debounce_timeout():
	_evaluate_transmission()

func _evaluate_transmission():
	if current_input == words_edit.text: return
	if !debounce.is_stopped(): debounce.stop()

	var parsed: PackedInt64Array = DictionaryHandler.parse_text_to_signals(words_edit.text, false, true)
	if current_transmission != parsed:
		current_input = words_edit.text
		current_transmission = parsed
		_set_sig_text()
	unsaved_changes = true

func _set_sig_text():
	t_preview.message = current_transmission
	t_preview.request_rewrite(false)
	t_preview.try_parses()
	t_preview.override_transmission_label(Localizer.translate("LIBRARY_SIGNAL_COUNT", current_transmission.size()))

func _ready():
	Main.instance.reload_dict.connect(_reload)
	Main.instance.reload_library.connect(_reload)
	Main.instance.reload_nicknames.connect(_refresh_preview)
	Main.instance.on_callsign_changed.connect(func (_a): _refresh_preview())
	Main.instance.localization_reload.connect(_on_locale_reload)

func _on_locale_reload():
	_refresh_rename_button()
	_set_sig_text()
	path_label.text = LibraryBrowser.path_to_string(pre_path)

func _refresh_preview():
	t_preview.refresh()
	t_preview.sender = Main.instance.previously_accepted_callsign
	t_preview.refresh_callsign()
	_set_sig_text()

func _reload():
	_set_sig_text()
	delete_button.set_confirm_state(false)
	words_edit.text = DictionaryHandler.signals_to_words(current_transmission, true)
	_refresh_preview()
	instance.refresh_submit_text()

func _get_name() -> String:
	var o: String = name_edit.text
	if o.is_empty():
		o = "untitled"
	return o

func save():
	_evaluate_transmission()
	LibraryHandler.set_transmission(pre_path, _get_name(), current_transmission)
	_reload()
	unsaved_changes = false
	instance.pre_name = _get_name()
	_refresh_rename_button()

func _on_submit_pressed():
	save()

func _on_cancel_pressed():
	name_edit.text = pre_name
	current_transmission = LibraryHandler.get_transmission(pre_path, pre_name)
	_reload()
	unsaved_changes = false

func _on_delete_confirmed():
	if _get_name() not in LibraryHandler.get_all_transmissions(pre_path):
		return
	LibraryHandler.forget_transmission(pre_path, _get_name())
	name_edit.text = ""
	words_edit.text = ""
	pre_path.clear()
	instance.path_label.text = LibraryBrowser.path_to_string(pre_path)
	current_transmission = []
	unsaved_changes = false
	_reload()

func _on_copy_signals_pressed():
	_evaluate_transmission()
	t_preview.copy_as_signals()

func _on_copy_words_pressed():
	DisplayServer.clipboard_set(DictionaryHandler.signals_to_words(current_transmission, true))

func _on_collapse_sidebar_toggled(toggled_on: bool):
	browser.visible = toggled_on

func _on_trans_name_edit_text_changed(new_text: String):
	refresh_submit_text(new_text)

func refresh_submit_text(t: String = name_edit.text):
	var already_exists: bool = t in LibraryHandler.get_all_transmissions(pre_path)
	if already_exists:
		submit_lang.translations.text = "LIBRARY_REPLACE"
	else:
		submit_lang.translations.text = "LIBRARY_NEW"
	submit_lang.refresh()
	delete_button.disabled = not already_exists
	_refresh_rename_button()

func _on_rename_button_pressed():
	LibraryHandler.forget_transmission(pre_path, pre_name, false)
	save()

func _refresh_rename_button():
	rename_button.text = Localizer.translate("LIBRARY_RENAME", pre_name)
	rename_button.visible = pre_name in LibraryHandler.get_all_transmissions(pre_path) and _get_name() not in LibraryHandler.get_all_transmissions(pre_path)

func _on_v_split_container_item_rect_changed():
	if not is_node_ready():
		return
	@warning_ignore("narrowing_conversion")
	var old: int = bottom_half.custom_maximum_size.y
	@warning_ignore("narrowing_conversion")
	var new: int = split.size.y / 2
	if old != new:
		bottom_half.custom_maximum_size.y = new
