extends Node
class_name LibraryHandler

#{
	#"root": {
		#"folders": {
			#"Images": {
				#"folders": {
#
				#},
				#"trx": {
					#"tomato": [
						#-53, -14, -52, -25, -15
					#]
				#}
			#}
		#},
		#"trx": {
			#"teto": [
				#-221, -179, -193
			#]
		#}
	#},
	#"version": 1
#}

const ROOT: String = "root"
const VERSION: String = "version"
const FOLDER: String = "folder"
const TRANSMISSION: String = "trx"

static func set_transmission(path: PackedStringArray, trx_name: String, msg: PackedInt64Array):
	var had: bool = get_or_add_transmissions(path).has(trx_name)
	var cur: Dictionary = get_or_add_transmissions(path)
	cur.set(trx_name, msg)
	if not had:
		cur.sort()
	Radio.reload_library.emit()
	SaveSystem.save_library()

static func get_transmission(path: PackedStringArray, trx_name: String) -> PackedInt64Array:
	var cur: Dictionary = get_or_add_transmissions(path)
	return PackedInt64Array(cur.get(trx_name, []) as Array)

static func forget_transmission(path: PackedStringArray, trx_name: String, reload: bool = true):
	var cur: Dictionary = get_or_add_transmissions(path)
	cur.erase(trx_name)
	if reload:
		Radio.reload_library.emit()
		SaveSystem.save_library()

static func forget_folder(path: PackedStringArray, fld_name: String, reload: bool = true):
	var cur: Dictionary = get_or_add_folders(path)
	cur.erase(fld_name)
	if reload:
		Radio.reload_library.emit()
		SaveSystem.save_library()

static func move_folder(path_from: PackedStringArray, path_to: PackedStringArray, fld_name: String):
	var fold_from: Dictionary = get_or_add_folders(path_from)
	var fold_to: Dictionary = get_or_add_folders(path_to)
	if fold_to.has(fld_name):
		return
	fold_to.set(fld_name, fold_from.get(fld_name))
	fold_from.erase(fld_name)
	fold_to.sort()
	Radio.reload_library.emit()
	SaveSystem.save_library()

static func has_anything() -> bool:
	return get_or_add_folders([]).size() > 0 or get_or_add_transmissions([]).size() > 0

static func rename_transmission(path: PackedStringArray, name_from: String, name_to: String, reload: bool = true) -> bool:
	var trans: Dictionary = get_or_add_transmissions(path)
	if trans.has(name_to):
		return false
	trans.set(name_to, trans.get(name_from))
	trans.erase(name_from)
	if reload:
		Radio.reload_library.emit()
	SaveSystem.save_library()
	return true
	
static func rename_folder(path: PackedStringArray, name_from: String, name_to: String, reload: bool = true) -> bool:
	var folds: Dictionary = get_or_add_folders(path)
	if folds.has(name_to):
		return false
	folds.set(name_to, folds.get(name_from))
	folds.erase(name_from)
	if reload:
		Radio.reload_library.emit()
	SaveSystem.save_library()
	return true

static func move_transmission(path_from: PackedStringArray, path_to: PackedStringArray, trx_name: String):
	var trans_from: Dictionary = get_or_add_transmissions(path_from)
	var trans_to: Dictionary = get_or_add_transmissions(path_to)
	if trans_to.has(trx_name):
		return
	trans_to.set(trx_name, trans_from.get(trx_name))
	trans_from.erase(trx_name)
	trans_to.sort()
	Radio.reload_library.emit()
	SaveSystem.save_library()

static func remove_subfolder_from_folder(path: PackedStringArray, fld_name: String):
	var parent_path = path.duplicate()
	parent_path.remove_at(parent_path.size() - 1)
	move_folder(path, parent_path, fld_name)

static func remove_transmission_from_folder(path: PackedStringArray, trx_name: String):
	var parent_path = path.duplicate()
	parent_path.remove_at(parent_path.size() - 1)
	move_transmission(path, parent_path, trx_name)

## Empties a folder into its parent. Duplicate names will be ignored.
static func empty_folder(path: PackedStringArray, fld_name: String):
	var full_path: PackedStringArray = path.duplicate()
	full_path.append(fld_name)
	var trans: Dictionary = get_or_add_dir(full_path).get(TRANSMISSION, {})
	var parent_trans: Dictionary = get_or_add_dir(path).get(TRANSMISSION, {})
	var keys: Array = trans.keys().duplicate()
	for key in keys:
		if parent_trans.has(key):
			continue
		parent_trans.set(key, trans.get(key))
		trans.erase(key)
		
	var folds: Dictionary = get_or_add_folders(full_path)
	var parent_folds: Dictionary = get_or_add_folders(path)
	keys = folds.keys().duplicate()
	for key in keys:
		if parent_folds.has(key):
			continue
		parent_folds.set(key, folds.get(key))
		folds.erase(key)
	parent_folds.sort()
	parent_trans.sort()
	Radio.reload_library.emit()
	SaveSystem.save_library()

## Deletes a folder and all its contents
static func remove_folder(path: PackedStringArray):
	if path.is_empty():
		return
	var last: String = path.get(path.size() - 1)
	path.remove_at(path.size() - 1)
	get_or_add_folders(path).erase(last)
	Radio.reload_library.emit()
	SaveSystem.save_library()

static func get_or_add_folders(path: PackedStringArray) -> Dictionary:
	return get_or_add_dir(path).get_or_add(FOLDER, {})

static func get_or_add_transmissions(path: PackedStringArray) -> Dictionary:
	return get_or_add_dir(path).get_or_add(TRANSMISSION, {})

static func get_or_add_dir(path: PackedStringArray) -> Dictionary:
	var cur: Dictionary = SaveSystem.library.get_or_add(ROOT, {})
	for f: String in path:
		cur = cur.get_or_add(FOLDER, {})
		cur = cur.get_or_add(f, {})
	return cur

static func get_all_folders(path: PackedStringArray) -> Array[String]:
	var o: Array[String] = []
	o.assign(get_or_add_folders(path).keys())
	if !path.is_empty():
		o.append("..")
		o.append("/")
	return o

static func get_all_transmissions(path: PackedStringArray) -> Array[String]:
	var o: Array[String] = []
	o.assign(get_or_add_transmissions(path).keys())
	return o

static func import():
	var loaded_version: int = SaveSystem.library.get(VERSION, 0)
	if loaded_version == 0:
		_upgrade_v0_to_v1()
	if loaded_version == 1:
		_validate_v1()

static func _upgrade_v0_to_v1():
	var json_string := JSON.stringify(SaveSystem.library, "\t")
	var file_access := FileAccess.open(SaveSystem.opened_save_folder.path_join(SaveSystem._OLD_LIBRARY), FileAccess.WRITE)
	if not file_access:
		print("An error happened while saving data: ", FileAccess.get_open_error())
		return
	file_access.store_string(json_string)
	file_access.close()
	
	var new: Dictionary = {}
	new.set(VERSION, 1)
	new.set(ROOT, {TRANSMISSION: SaveSystem.library.duplicate_deep()})
	SaveSystem.library = new
	SaveSystem.save_library()

static func _validate_v1():
	var old: Dictionary = SaveSystem.library.duplicate(true)
	var new: Dictionary = {}
	new.set(VERSION, 1)
	new.set(ROOT, old.get(ROOT, {}))
	for k: String in old.keys():
		if k == VERSION:
			continue
		if k == ROOT:
			continue
		((new.get_or_add(ROOT, {}) as Dictionary
		).get_or_add(TRANSMISSION, {}) as Dictionary
		).set(k, old.get(k))
	SaveSystem.library = new
	SaveSystem.save_library()

##TODO
#static func _downgrade_1_to_0():
#	var new: Dictionary = {}
	

static func export():
	if not SaveSystem.library.has(VERSION):
		SaveSystem.library.set(VERSION, 1)
