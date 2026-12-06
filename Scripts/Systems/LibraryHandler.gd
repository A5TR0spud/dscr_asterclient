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
	var had: bool = get_or_add_dir(path).get_or_add(TRANSMISSION, {}).has(trx_name)
	var cur: Dictionary = get_or_add_dir(path).get_or_add(TRANSMISSION, {})
	cur.set(trx_name, msg)
	if not had:
		cur.sort()
	Main.on_library_reload()
	SaveSystem.save_library()

static func get_transmission(path: PackedStringArray, trx_name: String) -> PackedInt64Array:
	var cur: Dictionary = get_or_add_dir(path).get_or_add(TRANSMISSION)
	return PackedInt64Array(cur.get(trx_name, []))

static func forget_transmission(path: PackedStringArray, trx_name: String, reload: bool = true):
	var cur: Dictionary = get_or_add_dir(path).get_or_add(TRANSMISSION)
	cur.erase(trx_name)
	if reload:
		Main.on_library_reload()
		SaveSystem.save_library()

static func forget_folder(path: PackedStringArray, fld_name: String, reload: bool = true):
	var cur: Dictionary = get_or_add_folder(path)
	cur.erase(fld_name)
	if reload:
		Main.on_library_reload()
		SaveSystem.save_library()
		
static func move_folder(path_from: PackedStringArray, path_to: PackedStringArray, fld_name: String):
	var fold_from: Dictionary = get_or_add_folder(path_from)
	var fold_to: Dictionary = get_or_add_folder(path_to)
	if fold_to.has(fld_name):
		return
	fold_to.set(fld_name, fold_from.get(fld_name))
	fold_from.erase(fld_name)
	Main.on_library_reload()
	SaveSystem.save_library()

static func remove_subfolder_from_folder(path: PackedStringArray, fld_name: String):
	var parent_path = path.duplicate()
	parent_path.remove_at(parent_path.size() - 1)
	move_folder(path, parent_path, fld_name)

static func move_transmission(path_from: PackedStringArray, path_to: PackedStringArray, trx_name: String):
	var trans_from: Dictionary = get_or_add_dir(path_from).get(TRANSMISSION, {})
	var trans_to: Dictionary = get_or_add_dir(path_to).get(TRANSMISSION, {})
	if trans_to.has(trx_name):
		return
	trans_to.set(trx_name, trans_from.get(trx_name))
	trans_from.erase(trx_name)
	Main.on_library_reload()
	SaveSystem.save_library()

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
		
	var folds: Dictionary = get_or_add_folder(full_path)
	var parent_folds: Dictionary = get_or_add_folder(path)
	keys = folds.keys().duplicate()
	for key in keys:
		if parent_folds.has(key):
			continue
		parent_folds.set(key, folds.get(key))
		folds.erase(key)
	Main.on_library_reload()
	SaveSystem.save_library()

## Deletes a folder and all its contents
static func remove_folder(path: PackedStringArray):
	if path.is_empty():
		return
	var last: String = path.get(path.size() - 1)
	path.remove_at(path.size() - 1)
	get_or_add_folder(path).erase(last)
	Main.on_library_reload()
	SaveSystem.save_library()

static func get_or_add_folder(path: PackedStringArray) -> Dictionary:
	return get_or_add_dir(path).get_or_add(FOLDER, {})

static func get_or_add_dir(path: PackedStringArray) -> Dictionary:
	var cur: Dictionary = SaveSystem.library.get_or_add(ROOT, {})
	for f: String in path:
		cur = cur.get_or_add(FOLDER, {})
		cur = cur.get_or_add(f, {})
	return cur

static func get_all_folders(path: PackedStringArray) -> Array[String]:
	var o: Array[String] = []
	o.assign(get_or_add_folder(path).keys() )
	return o

static func get_all_transmissions(path: PackedStringArray) -> Array[String]:
	var o: Array[String] = []
	o.assign(get_or_add_dir(path).get_or_add(TRANSMISSION, {}).keys())
	return o

static func import():
	var loaded_version: int = SaveSystem.library.get(VERSION, 0)
	if loaded_version == 0:
		_upgrade_0_to_1()

static func _upgrade_0_to_1():
	var new: Dictionary = {}
	new.set(VERSION, 1)
	new.set(ROOT, {TRANSMISSION: SaveSystem.library.duplicate_deep()})
	SaveSystem.library = new
	SaveSystem.save_library()

##TODO
#static func _downgrade_1_to_0():
#	var new: Dictionary = {}
	

static func export():
	if not SaveSystem.library.has(VERSION):
		SaveSystem.library.set(VERSION, 1)
