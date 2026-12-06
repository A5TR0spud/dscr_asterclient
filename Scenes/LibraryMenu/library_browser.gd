extends Control
class_name LibraryBrowser

@onready var trx_catalog: Container = $MarginContainer/ScrollContainer/Catalogue/Transmissions
@onready var folder_catalog: Container = $MarginContainer/ScrollContainer/Catalogue/Folders
@onready var search: LineEdit = $SearchRow/SearchBar
@onready var path_label: Label = $PathRow/AutoScrollContainer/MarginContainer/Path
@onready var path_back_button: Button = $PathRow/BackButton
@onready var make_folder_button: Control = $SearchRow/FolderGoOrMakeButton
@onready var rmb_menu: PanelContainer = $MarginContainer/PanelContainer
@onready var popup_empty_folder: Control = $MarginContainer/PanelContainer/VBoxContainer/EmptyButton
@onready var popup_delete: Control = $MarginContainer/PanelContainer/VBoxContainer/DeleteButton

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
	return _path

func open_folder(folder_name: String):
	_path.append(folder_name)
	_reload()

func close_folder():
	if not _path.is_empty():
		_path.remove_at(_path.size() - 1)
	_reload()

signal transmission_opened(path_array: PackedStringArray, tr_name: String)

func _ready():
	make_folder_button.visible = not read_only
	hide_popup_options()
	Main.instance.reload_dict.connect(_reload)
	Main.instance.reload_library.connect(_reload)
	Main.instance.localization_reload.connect(_set_path_label)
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
	
	var known: Array[String] = []
	for idx in range(trx_catalog.get_child_count()):
		var c = trx_catalog.get_child(idx)
		if c is not LibraryEntry:
			continue
		c = c as LibraryEntry
		if c.get_t_name() not in LibraryHandler.get_all_transmissions(_path):
			c.queue_free()
		else:
			known.append(c.get_t_name())
	for s in LibraryHandler.get_all_transmissions(_path):
		if s not in known:
			var c: LibraryEntry = lib_entry.instantiate()
			c.set_t_name(s)
			c.pressed.connect(_on_entry_clicked)
			c.right_clicked.connect(_on_entry_right_clicked)
			trx_catalog.add_child(c)
	queue_search(search.text)
	_set_path_label()

func _on_entry_clicked(f_name: String, is_folder: bool):
	if not is_folder:
		transmission_opened.emit(_path, f_name)
	else:
		_path.append(f_name)
		_reload()

var _search_is_queued: bool = false
func queue_search(new_text: String = search.text):
	_search_is_queued = true
	_do_search.call_deferred(new_text)

#func _do_sort(order: Array = []):
	#var re_ordered_children: Array[LibraryEntry] = []
	#re_ordered_children.resize(order.size())
	#
	#for cidx: int in range(trx_catalog.get_child_count()):
		#var c: LibraryEntry = trx_catalog.get_child(cidx)
		#var target_position: int = order.find(c.get_t_name())
		#if target_position < 0:
			#c.hide()
			#continue
		#re_ordered_children[target_position] = c
		#c.show()
	#
	#for cdx: int in range(re_ordered_children.size()):
		#if is_instance_valid(re_ordered_children[cdx]):
			#trx_catalog.move_child(re_ordered_children[cdx], cdx)
	#
	#for i: int in range(order.size()):
		#var s: String = order[i]
		#for j: int in range(i, trx_catalog.get_child_count()):
			#var c: LibraryEntry = trx_catalog.get_child(j)
			#if c.get_t_name() == s:
				#trx_catalog.move_child(c, i)
				#c.show()
				#break
			#else:
				#c.hide()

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
	if not _path.is_empty():
		_path.remove_at(_path.size() - 1)
		_reload()

func _on_folder_go_or_make_button_pressed():
	if search.text.is_empty() or read_only:
		return
	_path.append(search.text)
	search.clear()
	_reload()

func show_popup_options(obj: LibraryEntry):
	if read_only:
		return
	_popup_selected = obj
	rmb_menu.custom_maximum_size.x = trx_catalog.size.x
	popup_empty_folder.visible = obj._is_folder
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

var _popup_locked_visible: bool = false
var _popup_selected: LibraryEntry = null

func _on_entry_right_clicked(obj: LibraryEntry):
	if read_only: return
	_popup_locked_visible = true
	(func(): _popup_locked_visible = false).call_deferred()
	show_popup_options(obj)

func _input(event):
	if not rmb_menu.visible:
		return
	if event.is_action_pressed("ui_close_dialog"):
		hide_popup_options()
		accept_event()
	if event is InputEventMouseButton and event.pressed:
		if not Rect2(Vector2.ZERO, rmb_menu.size).has_point(rmb_menu.get_local_mouse_position()):
			hide_popup_options()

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
