extends Control
class_name LibraryBrowser

@onready var trx_catalog: Container = $ScrollContainer/Catalogue/Transmissions
@onready var folder_catalog: Container = $ScrollContainer/Catalogue/Folders
@onready var search: LineEdit = $SearchBar
@onready var path_label: Label = $PathRow/AutoScrollContainer/MarginContainer/Path
@onready var path_back_button: Button = $PathRow/BackButton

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
	Main.instance.reload_dict.connect(_reload)
	Main.instance.reload_library.connect(_reload)
	Main.instance.localization_reload.connect(_set_path_label)
	_reload()
	_set_path_label()

func _set_path_label():
	var o: String = ""
	for f: String in _path:
		o = Localizer.translate("LIBRARY_FOLDER_SEP", [o, f])
	path_label.text = o
	path_back_button.visible = not _path.is_empty()

func _reload(reload_search: bool = true):
	for c in folder_catalog.get_children():
		c.queue_free()
	for s: String in LibraryHandler.get_all_folders(_path):
		var c: LibraryEntry = lib_entry.instantiate()
		c.set_t_name(s)
		c.set_is_folder(true)
		c.pressed.connect(_on_entry_clicked)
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
			trx_catalog.add_child(c)
	if search.text.is_empty():
		_do_sort()
	if reload_search: queue_search()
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

func _do_sort(order: Array = []):
	if order.is_empty():
		var to_sort: Array = LibraryHandler.get_all_transmissions(_path).duplicate()
		to_sort.sort()
		order = to_sort
	
	for i: int in range(order.size()):
		var s: String = order[i]
		for j: int in range(i, trx_catalog.get_child_count()):
			var c: LibraryEntry = trx_catalog.get_child(j)
			if c.get_t_name() == s:
				trx_catalog.move_child(c, i)
				c.show()
				break
			else:
				c.hide()

func _do_search(new_text: String):
	if not _search_is_queued:
		return
	_search_is_queued = false
	if new_text.is_empty():
		for c in trx_catalog.get_children():
			c.show()
		_do_sort()
		return
	var best_candidates: Array[String] = AutocompleteManager.get_dl_candidates(
		new_text, trx_catalog.get_children().map(func (a: LibraryEntry): return a.get_t_name()), 10
	)
	_do_sort(best_candidates)

func _on_search_bar_text_changed(new_text: String):
	queue_search(new_text)

func _on_back_button_pressed():
	if not _path.is_empty():
		_path.remove_at(_path.size() - 1)
		_reload()
