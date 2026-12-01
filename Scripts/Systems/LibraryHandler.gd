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
	var cur: Dictionary = get_or_add_dir(path).get_or_add(TRANSMISSION)
	cur.set(trx_name, msg)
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

## Deletes a folder and moves its contents into the parent folder. Duplicate names will be deleted completely instead
static func dissolve_folder(path: PackedStringArray):
	if path.is_empty():
		return
	var trans: Dictionary = get_or_add_dir(path).get(TRANSMISSION, {})
	var last: String = path.get(path.size() - 1)
	path.remove_at(path.size() - 1)
	var parent_trans: Dictionary = get_or_add_dir(path).get(TRANSMISSION, {})
	for key in trans.keys():
		if parent_trans.has(key):
			continue
		parent_trans.set(key, trans.get(key))
	get_or_add_folder(path).erase(last)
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
	return get_or_add_folder(path).keys() as Array[String]

static func get_all_transmissions(path: PackedStringArray) -> Array[String]:
	return get_or_add_dir(path).get_or_add(TRANSMISSION, {}).keys() as Array[String]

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

static func export():
	if not SaveSystem.library.has(VERSION):
		SaveSystem.library.set(VERSION, 1)
