extends Control
class_name Library

@onready var name_edit: LineEdit = $Body/HBoxContainer/Editor/Header/TransNameEdit
@onready var words_edit: TransmissionEdit = $Body/HBoxContainer/Editor/VSplitContainer/BottomHalf/TransmissionEdit
@onready var delete_button: ConfirmationButton = $Body/HBoxContainer/Editor/Buttons/Delete
@onready var t_preview: TransEntry = $Body/HBoxContainer/Editor/VSplitContainer/TransHolder/TransmissionEntry
@onready var debounce: Timer = $RefreshDebounce

@onready var catalog: Container = $Body/Sidebar/ScrollContainer/Catalogue
@onready var search: LineEdit = $Body/Sidebar/SearchBar
@onready var sidebar: Container = $Body/Sidebar

@onready var submit_lang: LocaleNode = $Body/HBoxContainer/Editor/Buttons/Submit/LocaleNode
@onready var rename_button: Button = $Body/HBoxContainer/Editor/Header/RenameButton

@onready var split: VSplitContainer = $Body/HBoxContainer/Editor/VSplitContainer
@onready var bottom_half: Control = $Body/HBoxContainer/Editor/VSplitContainer/BottomHalf

var lib_entry = preload("res://Scenes/LibraryMenu/library_entry.tscn")

var pre_name: String = ""
var current_input: String = ""
var current_transmission: PackedInt64Array = []
var unsaved_changes: bool = false

static var instance: Library

signal force_select

func _enter_tree():
	instance = self

static func make_transmission(title: String, message: Array):
	instance.pre_name = title
	instance.name_edit.text = title
	instance.current_transmission = message
	instance._reload()
	instance.current_input = instance.words_edit.text
	instance.force_select.emit()
	instance.name_edit.grab_focus()
	instance.name_edit.select_all()

static func open_transmission(trx: String):
	instance.pre_name = trx
	instance.name_edit.text = trx
	instance.current_transmission = LibraryHandler.get_transmission(trx)
	instance._reload(false)
	instance.current_input = instance.words_edit.text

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
	Main.instance.localization_reload.connect(_refresh_rename_button)
	Main.instance.localization_reload.connect(_set_sig_text)

func _refresh_preview():
	t_preview.refresh()
	t_preview.sender = Main.instance.previously_accepted_callsign
	t_preview.refresh_callsign()
	_set_sig_text()

func _reload(reload_search: bool = true):
	_set_sig_text()
	delete_button.set_confirm_state(false)
	words_edit.text = DictionaryHandler.signals_to_words(current_transmission, true)
	_refresh_preview()
	var known: Array[String] = []
	for idx in range(catalog.get_child_count()):
		var c = catalog.get_child(idx)
		if c is not LibraryEntry:
			continue
		c = c as LibraryEntry
		if c.get_t_name() not in LibraryHandler.get_all_transmissions():
			c.queue_free()
		else:
			known.append(c.get_t_name())
	for s in LibraryHandler.get_all_transmissions():
		if s not in known:
			var c: LibraryEntry = lib_entry.instantiate()
			c.set_t_name(s)
			catalog.add_child(c)
	if search.text.is_empty():
		_do_sort()
	if reload_search: queue_search()
	instance.refresh_submit_text()

func _get_name() -> String:
	var o: String = name_edit.text
	if o.is_empty():
		o = "untitled"
	return o

func save():
	_evaluate_transmission()
	LibraryHandler.set_transmission(_get_name(), current_transmission)
	_reload()
	unsaved_changes = false
	instance.pre_name = _get_name()
	_refresh_rename_button()

func _on_submit_pressed():
	save()

func _on_cancel_pressed():
	name_edit.text = pre_name
	current_transmission = LibraryHandler.get_transmission(pre_name)
	_reload()
	unsaved_changes = false

func _on_delete_confirmed():
	LibraryHandler.forget_transmission(_get_name())
	name_edit.text = ""
	words_edit.text = ""
	current_transmission = []
	unsaved_changes = false
	_reload()

func _on_copy_signals_pressed():
	_evaluate_transmission()
	t_preview.copy_as_signals()

func _on_copy_words_pressed():
	DisplayServer.clipboard_set(DictionaryHandler.signals_to_words(current_transmission, true))

var _search_is_queued: bool = false
func queue_search(new_text: String = search.text):
	_search_is_queued = true
	_do_search.call_deferred(new_text)

func _do_sort(order: Array = []):
	if order.is_empty():
		var to_sort: Array = LibraryHandler.get_all_transmissions().duplicate()
		to_sort.sort()
		order = to_sort
	
	for i: int in range(order.size()):
		var s: String = order[i]
		for j: int in range(i, catalog.get_child_count()):
			var c: LibraryEntry = catalog.get_child(j)
			if c.get_t_name() == s:
				catalog.move_child(c, i)
				c.show()
				break
			else:
				c.hide()

func _do_search(new_text: String):
	if not _search_is_queued:
		return
	_search_is_queued = false
	if new_text.is_empty():
		for c in catalog.get_children():
			c.show()
		_do_sort()
		return
	var best_candidates: Array[String] = AutocompleteManager.get_dl_candidates(
		new_text, catalog.get_children().map(func (a: LibraryEntry): return a.get_t_name()), 10
	)
	_do_sort(best_candidates)

func _on_search_bar_text_changed(new_text: String):
	queue_search(new_text)

func _on_collapse_sidebar_toggled(toggled_on: bool):
	sidebar.visible = toggled_on

func _on_trans_name_edit_text_changed(new_text: String):
	refresh_submit_text(new_text)

func refresh_submit_text(t: String = name_edit.text):
	if t in LibraryHandler.get_all_transmissions():
		submit_lang.translations.text = "LIBRARY_REPLACE"
	else:
		submit_lang.translations.text = "LIBRARY_NEW"
	submit_lang.refresh()
	_refresh_rename_button()

func _on_rename_button_pressed():
	LibraryHandler.forget_transmission(pre_name, false)
	save()

func _refresh_rename_button():
	rename_button.text = Localizer.translate("LIBRARY_RENAME", pre_name)
	rename_button.visible = pre_name in LibraryHandler.get_all_transmissions() and _get_name() not in LibraryHandler.get_all_transmissions()

func _on_v_split_container_item_rect_changed():
	if not is_node_ready():
		return
	@warning_ignore("narrowing_conversion")
	var old: int = bottom_half.custom_maximum_size.y
	@warning_ignore("narrowing_conversion")
	var new: int = split.size.y / 2
	if old != new:
		bottom_half.custom_maximum_size.y = new
