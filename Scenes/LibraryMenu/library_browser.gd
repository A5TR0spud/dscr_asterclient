extends Control
class_name LibraryBrowser

@onready var trx_catalog: Container = $MarginContainer/ScrollContainer/Catalogue/Transmissions
@onready var folder_catalog: Container = $MarginContainer/ScrollContainer/Catalogue/Folders
@onready var search: LineEdit = $SearchRow/SearchBar
@onready var path_label: Label = $PathRow/AutoScrollContainer/MarginContainer/Path
@onready var path_back_button: Button = $PathRow/BackButton
@onready var make_folder_button: Control = $SearchRow/FolderGoOrMakeButton
@onready var make_transmission_button: Control = $SearchRow/TransmissionMakeButton
@onready var rmb_menu: PanelContainer = $MarginContainer/PanelContainer
@onready var scroll: ScrollContainer = $MarginContainer/ScrollContainer

@onready var popup_empty_folder: Control = $MarginContainer/PanelContainer/VBoxContainer/EmptyButton
@onready var popup_delete: Control = $MarginContainer/PanelContainer/VBoxContainer/DeleteButton
@onready var popup_extract: Control = $MarginContainer/PanelContainer/VBoxContainer/ExtractButton
@onready var popup_rename: LineEdit = $MarginContainer/PanelContainer/VBoxContainer/RenameLineEdit

@export var read_only: bool = false

var lib_entry = preload("res://Scenes/LibraryMenu/library_entry.tscn")

var _path: PackedStringArray = []

func clear_search():
	search.clear()
	_path.clear()
	_reload()

func select_search_bar():
	search.grab_focus()

func get_browsed_directory() -> PackedStringArray:
	return _path.duplicate()

func open_folder(folder_name: String):
	_path.append(folder_name)
	_reload()

func close_folder():
	if not _path.is_empty():
		_path.remove_at(_path.size() - 1)
	_reload()

signal transmission_opened(path_array: PackedStringArray, tr_name: String)
signal directory_forced(path_array: PackedStringArray)

func _ready():
	make_folder_button.visible = not read_only
	make_transmission_button.visible = not read_only
	hide_popup_options()
	Radio.reload_dict.connect(_reload)
	Radio.reload_library.connect(_reload)
	Radio.reload_localization.connect(_set_path_label)
	_reload()
	_set_path_label()

static func path_to_string(path: PackedStringArray) -> String:
	var o: String = ""
	for f: String in path:
		o = Localizer.translate("LIBRARY_FOLDER_SEP", [o, f])
	return o

func _set_path_label():
	path_label.text = path_to_string(_path)
	path_back_button.visible = not _path.is_empty()

func _reload():
	hide_popup_options()
	for c in folder_catalog.get_children():
		c.queue_free()
	for s: String in LibraryHandler.get_all_folders(_path):
		var c: LibraryEntry = lib_entry.instantiate()
		c.set_t_name(s)
		c.set_is_folder(true)
		c.pressed.connect(_on_entry_clicked)
		c.right_clicked.connect(_on_entry_right_clicked)
		folder_catalog.add_child(c)
	
	var known_trx: Array[String] = []
	for idx in range(trx_catalog.get_child_count()):
		var c = trx_catalog.get_child(idx)
		if c is not LibraryEntry:
			continue
		c = c as LibraryEntry
		if c.get_t_name() not in LibraryHandler.get_all_transmissions(_path):
			c.queue_free()
		else:
			known_trx.append(c.get_t_name())
	for s in LibraryHandler.get_all_transmissions(_path):
		if s not in known_trx:
			var c: LibraryEntry = lib_entry.instantiate()
			c.set_t_name(s)
			c.pressed.connect(_on_entry_clicked)
			c.right_clicked.connect(_on_entry_right_clicked)
			trx_catalog.add_child(c)
	queue_search(search.text)
	_set_path_label()

func resolvePath(path: PackedStringArray):
	var split = Array()
	for element in path:
		split.append_array(element.split("/"))
	var result = PackedStringArray()
	for element in split:
		if element == ".." && !result.is_empty():
			result.remove_at(result.size()-1)
		elif element == "":
			result.clear()
		else:
			result.append(element)
	return result
	
func _on_entry_clicked(f_name: String, is_folder: bool):
	if _item_is_selected_for_movement:
		var path_to: PackedStringArray = get_browsed_directory()
		path_to.append(f_name)
		path_to = resolvePath(path_to)
		_start_movement(false)
		if _popup_selected._is_folder:
			LibraryHandler.move_folder(_path, path_to, _popup_selected.get_t_name())
		else:
			LibraryHandler.move_transmission(_path, path_to, _popup_selected.get_t_name())
		return
	if not is_folder:
		transmission_opened.emit(get_browsed_directory(), f_name)
	else:
		_path.append(f_name)
		_path = resolvePath(_path)
		_reload()

var _search_is_queued: bool = false
func queue_search(new_text: String = search.text):
	_search_is_queued = true
	_do_search.call_deferred(new_text)

func _do_search(new_text: String):
	if not _search_is_queued:
		return
	_search_is_queued = false
	
	var trx_order: Array[String]
	var fld_order: Array[String]
	if new_text.is_empty():
		trx_order = LibraryHandler.get_all_transmissions(_path).duplicate()
		fld_order = LibraryHandler.get_all_folders(_path).duplicate()
	else:
		trx_order = AutocompleteManager.get_dl_candidates(
			new_text, trx_catalog.get_children().map(func (a: LibraryEntry): return a.get_t_name()), 10
		)
		fld_order = AutocompleteManager.get_dl_candidates(
			new_text, folder_catalog.get_children().map(func (a: LibraryEntry): return a.get_t_name()), 10
		)
	if trx_order.is_empty():
		var to_sort: Array = LibraryHandler.get_all_transmissions(_path).duplicate()
		to_sort.sort()
		trx_order = to_sort
	if fld_order.is_empty():
		var to_sort: Array = LibraryHandler.get_all_folders(_path).duplicate()
		to_sort.sort()
		fld_order = to_sort
	Utils.sort_children(trx_catalog, trx_order,
		func(a: LibraryEntry, o: Array): return o.find(a.get_t_name())
	)
	Utils.sort_children(folder_catalog, fld_order,
		func(a: LibraryEntry, o: Array): return o.find(a.get_t_name())
	)

func _on_search_bar_text_changed(new_text: String):
	queue_search(new_text)

func _on_back_button_pressed():
	if _path.is_empty():
		return
	if _item_is_selected_for_movement:
		var path_to: PackedStringArray = get_browsed_directory()
		path_to.remove_at(path_to.size() - 1)
		_start_movement(false)
		if _popup_selected._is_folder:
			LibraryHandler.move_folder(_path, path_to, _popup_selected.get_t_name())
		else:
			LibraryHandler.move_transmission(_path, path_to, _popup_selected.get_t_name())
		return
	_path.remove_at(_path.size() - 1)
	_reload()

func _on_folder_go_or_make_button_pressed():
	if read_only:
		return
	if search.text.is_empty():
		directory_forced.emit(get_browsed_directory())
		return
	_path.append(search.text)
	_path = resolvePath(_path)
	search.clear()
	_reload()

func _on_transmission_make_button_pressed():
	if read_only:
		return
	if search.text.is_empty():
		directory_forced.emit(get_browsed_directory())
		return
	_path.append(search.text)
	_path = resolvePath(_path)
	var transName = _path.get(_path.size()-1)
	_path.remove_at(_path.size()-1)
	LibraryHandler.set_transmission(_path, transName, [])
	transmission_opened.emit(get_browsed_directory(), transName)
	search.clear()
	_reload()

func show_popup_options(obj: LibraryEntry):
	if read_only or _item_is_selected_for_movement:
		return
	_popup_selected = obj
	rmb_menu.custom_maximum_size.x = trx_catalog.size.x
	popup_empty_folder.visible = obj._is_folder
	popup_extract.visible = not _path.is_empty()
	popup_rename.text = obj.get_t_name()
	rmb_menu.show()
	rmb_menu.offset_transform_position.y = obj.global_position.y - rmb_menu.get_parent().global_position.y + obj.size.y
	for c: LibraryEntry in trx_catalog.get_children():
		if c.get_t_name() == obj.get_t_name() and c._is_folder == obj._is_folder:
			c.modulate.a = 1
			continue
		c.modulate.a = 0.5
	for c: LibraryEntry in folder_catalog.get_children():
		if c.get_t_name() == obj.get_t_name() and c._is_folder == obj._is_folder:
			c.modulate.a = 1
			continue
		c.modulate.a = 0.5

func hide_popup_options():
	if _popup_locked_visible:
		return
	for c: LibraryEntry in trx_catalog.get_children():
		c.modulate.a = 1
	for c: LibraryEntry in folder_catalog.get_children():
		c.modulate.a = 1
	rmb_menu.hide()
	if _queue_hide_popup_reload:
		_queue_hide_popup_reload = false
		_reload()

var _popup_locked_visible: bool = false
var _popup_selected: LibraryEntry = null
var _item_is_selected_for_movement: bool = false

func _on_entry_right_clicked(obj: LibraryEntry):
	if read_only: return
	_popup_locked_visible = true
	(func(): _popup_locked_visible = false).call_deferred()
	show_popup_options(obj)

func _input(event):
	if (
		(rmb_menu.visible or _item_is_selected_for_movement) and
		(event.is_action_pressed("ui_close_dialog") or event.is_action_pressed("ui_cancel"))
	):
		_start_movement(false)
		hide_popup_options()
		accept_event()
		return
	if event is InputEventMouseButton and event.pressed:
		if _item_is_selected_for_movement and (event as InputEventMouseButton).button_index == MouseButton.MOUSE_BUTTON_RIGHT:
			_start_movement(false)
			accept_event()
		if not Rect2(Vector2.ZERO, rmb_menu.size).has_point(rmb_menu.get_local_mouse_position()):
			hide_popup_options()
		if not Rect2(Vector2.ZERO, self.size).has_point(get_local_mouse_position()):
			_start_movement(false)
		return

func _start_movement(starting: bool):
	if not is_instance_valid(_popup_selected):
		starting = false
	if starting:
		scroll.scroll_vertical = 0
	_item_is_selected_for_movement = starting
	trx_catalog.modulate.a = 0.5 if starting else 1.0
	for c: LibraryEntry in trx_catalog.get_children():
		c.set_disabled(starting)
	if is_instance_valid(_popup_selected):
		_popup_selected.set_disabled(starting)

func _on_empty_button_confirmed():
	if read_only:
		return
	if is_instance_valid(_popup_selected):
		LibraryHandler.empty_folder(_path, _popup_selected.get_t_name())

func _on_extract_button_confirmed():
	if read_only:
		return
	hide_popup_options()
	if is_instance_valid(_popup_selected):
		if not _popup_selected._is_folder:
			LibraryHandler.remove_transmission_from_folder(_path, _popup_selected.get_t_name())
		else:
			LibraryHandler.remove_subfolder_from_folder(_path, _popup_selected.get_t_name())

func _on_delete_button_confirmed():
	if read_only:
		return
	hide_popup_options()
	if is_instance_valid(_popup_selected):
		if _popup_selected._is_folder:
			LibraryHandler.forget_folder(_path, _popup_selected.get_t_name())
		else:
			LibraryHandler.forget_transmission(_path, _popup_selected.get_t_name())

func _on_move_into_button_pressed():
	if read_only:
		return
	hide_popup_options()
	if is_instance_valid(_popup_selected):
		_start_movement(true)

var _queue_hide_popup_reload: bool = false

func _rename_selected_to(new_name: String):
	if read_only or new_name.is_empty() or not is_instance_valid(_popup_selected):
		return
	var changed: bool = false
	if _popup_selected._is_folder:
		if LibraryHandler.rename_folder(_path, _popup_selected.get_t_name(), new_name, false):
			changed = true
	else:
		if LibraryHandler.rename_transmission(_path, _popup_selected.get_t_name(), new_name, false):
			changed = true
	if changed:
		_queue_hide_popup_reload = true
		popup_rename.release_focus()
		_popup_selected.set_t_name(new_name)
	else:
		popup_rename.text = _popup_selected.get_t_name()

func _on_rename_line_edit_text_submitted(new_text: String):
	_rename_selected_to(new_text)

func _on_rename_button_pressed():
	_rename_selected_to(popup_rename.text)
