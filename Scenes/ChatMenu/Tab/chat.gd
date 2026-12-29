extends VBoxContainer
class_name Chat

static var history: History = null

static var instance: Chat
static var transmission_entry_scene = preload("uid://d4neakrhevfia")
static var status_log_entry_scene = preload("uid://bfuqifdrv6kq3")
static var chat_channel_scene = preload("uid://c7bn3w1ijabx4")
@onready var channel_container: TabContainer = $TabContainer
@onready var main_channel: ChatChannel = $TabContainer/Main
@onready var tabbar: TabBar = channel_container.get_tab_bar()
@onready var trans_edit: TransmissionEdit = $BottomBar/MessageEdit
@onready var edit_side_options: Control = $BottomBar/SideOptionsWrapper/SideOptions
@onready var quick_transmission_button: IconButton = $BottomBar/SideOptionsWrapper/SideOptions/QuickTransmission
@onready var quick_transmission_panel: PanelContainer = $BottomBar/SideOptionsWrapper/SideOptions/QuickTransmission/Control/PanelContainer
@onready var quick_transmission_browser: LibraryBrowser = $BottomBar/SideOptionsWrapper/SideOptions/QuickTransmission/Control/PanelContainer/LibraryBrowser
@onready var parse_bar_word: RichTextLabel = $ParseBarBox/ParseBarScroller/HBoxContainer/PWordLabel
#TODO: look into ways to remove this that still clip the parse bar's text instead of letting it run wild in width
@onready var parse_bar_scroll: ScrollContainer = $ParseBarBox/ParseBarScroller
@onready var parse_bar_left_spacer: Control = $ParseBarBox/ParseBarScroller/HBoxContainer/LSpacer
@onready var parse_bar_right_spacer: Control = $ParseBarBox/ParseBarScroller/HBoxContainer/RSpacer
@onready var parse_bar_panel: PanelContainer = $ParseBarBox

func _enter_tree():
	instance = self

func _ready():
	hide_qt_panel()
	Radio.reload_settings.connect(open_loaded_channels)
	open_loaded_channels()
	main_channel.try_show_history()
	#refresh_can_close()
	refresh_little_menu()
	tabbar.tab_close_pressed.connect(close_tab_from_button)
	Radio.reload_library.connect(refresh_little_menu)
	Radio.reload_settings.connect(reload_parse_par)
	_refresh_parse_bar()
	tabbar.draw.connect(_draw_notifs)

func has_unread() -> bool:
	for t: int in range(channel_container.get_child_count()):
		if channel_container.is_tab_hidden(t):
			continue
		var _channel: ChatChannel = channel_container.get_child(t)
		if _channel._unread_notification:
			return true
	return false

func has_ping() -> bool:
	for t: int in range(channel_container.get_child_count()):
		if channel_container.is_tab_hidden(t):
			continue
		var _channel: ChatChannel = channel_container.get_child(t)
		if _channel._unread_ping:
			return true
	return false

func _draw_notifs():
	for t: int in range(channel_container.get_child_count()):
		if channel_container.is_tab_hidden(t):
			continue
		var rect: Rect2 = tabbar.get_tab_rect(t)
		var _channel: ChatChannel = channel_container.get_child(t)
		var from: Vector2 = Vector2(rect.position.x, rect.position.y + rect.size.y + 1)
		var to: Vector2 = Vector2(rect.position.x + rect.size.x, rect.position.y + rect.size.y + 1)
		if _channel._unread_ping:
			tabbar.draw_line(from, to, Color.html("ff6679"), 2)
		elif _channel._unread_notification:
			tabbar.draw_line(from, to, Color.html("66a1ff"), 2)

func refresh_little_menu() -> void:
	quick_transmission_button.visible = LibraryHandler.has_anything()
	edit_side_options.visible = quick_transmission_button.visible

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
			if Rect2(Vector2.ZERO, quick_transmission_panel.size).has_point(quick_transmission_panel.get_local_mouse_position()):
				return
			if Rect2(Vector2.ZERO, quick_transmission_button.size).has_point(quick_transmission_button.get_local_mouse_position()):
				return
			hide_qt_panel()
	if is_visible_in_tree() and event.is_action_pressed("quick_transmission_menu"):
		_on_quick_transmission_pressed()
		accept_event()
		return

#region Chat
signal ready_for_history

static var ten_most_recent_transmissions: Array[int] = [] as Array[int]

static func load_history() -> void:
	history = History.new()
	if ResourceLoader.exists(SaveSystem._history_path()):
		var tmp = ResourceLoader.load(SaveSystem._history_path())
		if tmp and tmp is History and is_instance_valid(tmp):
			history = tmp
	instance.ready_for_history.emit()
	#var _c: ChatEntryNode = history.all_channel_head
	#while _c:
	#	print(_c.trx)
	#	_c = _c.earlier_in_all

static func save_history() -> void:
	ResourceSaver.save(history, SaveSystem._history_path())
	#var _c: ChatEntryNode = history.all_channel_head
	#while _c:
	#	print(_c.trx)
	#	_c = _c.earlier_in_all

func close_tab_from_button(idx: int):
	var c: ChatChannel = channel_container.get_child(idx)
	if c.id is not int:
		return
	disable_channel(c.id)
	SoundManager.play_sound(SoundManager.Sounds.CLOSE_UI)

#func refresh_can_close():
	#return
	#tabbar.tab_close_display_policy = TabBar.CLOSE_BUTTON_SHOW_NEVER if main_channel.visible else TabBar.CLOSE_BUTTON_SHOW_ACTIVE_ONLY

static func get_active_channel() -> ChatChannel:
	var idx: int = instance.channel_container.current_tab
	return instance.channel_container.get_child(idx)

func open_loaded_channels():
	for tab_idx in range(0, channel_container.get_child_count()):
		var tab: ChatChannel = channel_container.get_child(tab_idx)
		if tab.id in SettingsHandler.opened_channels or tab.id == null:
			continue
		instance.channel_container.set_tab_hidden(tab_idx, true)
	for channel_id in SettingsHandler.opened_channels:
		enable_channel(channel_id)
	channel_container.move_child(main_channel, SettingsHandler.where_is_main_chat)

static func new_transmission(packet: PackedStringArray) -> void:
	var sender: int = packet[0].to_int()
	var transmission_number: int = packet[1].to_int()
	var integer_message: Array[int] = []
	for part in packet.slice(2):
		integer_message.append(part.to_int())
	
	var new_message: TransEntry = transmission_entry_scene.instantiate()
	new_message.timestamp = Time.get_ticks_msec()
	new_message.sender = sender
	new_message.trans = transmission_number
	
	# avoid adding duplicate entries if transmission number has already been received recently
	# this is for reconnecting, since the server sends/resends the 10 most recent messages
	if transmission_number in ten_most_recent_transmissions:
		return
	ten_most_recent_transmissions.append(transmission_number)
	if ten_most_recent_transmissions.size() > 10:
		ten_most_recent_transmissions.remove_at(0)
	
	var channel_id = null
	if (len(integer_message) >= 2 and integer_message[0] == SigDB.CHANNEL_SELECTOR):
		channel_id = integer_message[1]
		integer_message = integer_message.slice(2)
		#print(integer_message)
	
	# this is for powering off/on the app
	if not is_instance_valid(history):
		load_history()
	if is_instance_valid(history):
		var _c: ChatEntryNode = history.get_at_cyclic_index(history.last_valid())
		var _i: int = 0
		while _c and _i <= 10:
			#print(_c.trx, " : ", transmission_number)
			#print(_c.sender, " : ", sender)
			#print(_c.message, " : ", integer_message)
			#print("-------------")
			if (
				_c.trx == transmission_number and _c.sender == sender
				and _c.message.size() == integer_message.size()
			):
				var thats_a_dupe: bool = true
				for _j: int in range(_c.message.size()):
					if _c.message[_j] != integer_message[_j]:
						thats_a_dupe = false
						break
				if thats_a_dupe:
					return
			_i += 1
			_c = history.get_at_cyclic_index(history.last_valid() - _i)
	
	var channel: ChatChannel = get_channel_node(channel_id)
	var spooky_channel: ChatChannel = get_channel_node(SigDB.CHANNEL_SKELETON_KEY)
	
	new_message.message = integer_message
	
	if (
		Confetti.evaluate_confetti(integer_message) and
		(
			(get_active_channel().id == channel_id and
			channel.scroll_container.bottom_is_visible())
			or
			(get_active_channel().id == SigDB.CHANNEL_SKELETON_KEY and
			spooky_channel.scroll_container.bottom_is_visible())
		) and
		instance.is_visible_in_tree()
	):
		print("confetti!")
		Confetti.burst()
	
	var ping: bool = false
	if (
		(new_message.sender != Main.instance.previously_accepted_callsign)
		and (
			not instance.get_window().has_focus() or
			(get_active_channel().id != channel_id and get_active_channel().id != SigDB.CHANNEL_SKELETON_KEY) or
			not channel.scroll_container.bottom_is_visible() or
			not instance.is_visible_in_tree()
		)
		and channel_is_selectable(channel_id)
	):
		if SettingsHandler.do_callsign_jingle:
			SoundManager.play_callsign_sound(Main.base_10_to_callsign(new_message.sender))
		else:
			SoundManager.play_sound(SoundManager.Sounds.NOTIFICATION)
		var flash_taskbar: bool = SettingsHandler.request_attention_mode == 2
		var target_cs: String = String.num_int64(Main.instance.previously_accepted_callsign, 8)
		var target_cs2: String = Main.base_10_to_callsign(Main.instance.previously_accepted_callsign)
		var composite_cs: String = ""
		for num: int in integer_message:
			if num < 0:
				if composite_cs == target_cs or composite_cs == target_cs2:
					break
				composite_cs = ""
				continue
			composite_cs += str(num)
		if composite_cs == target_cs or composite_cs == target_cs2:
			SoundManager.play_sound(SoundManager.Sounds.PING)
			ping = true
			if SettingsHandler.request_attention_mode == 1:
				flash_taskbar = true
		if flash_taskbar:
			instance.get_window().request_attention()
		#TODO: make this a setting
		#if OS.get_name() == "Windows" and not instance.get_window().has_focus() and ping:
		#	var _title: String = Localizer.translate("NOTIFICATION_TOAST_TITLE", {"sender": Main.base_10_to_callsign(sender), "channel": channel.get_channel_name()})
		#	var _text: String = DictionaryHandler.signals_to_words(integer_message.slice(0, 64))
		#	const _app_icon: Texture2D = preload("uid://d1lnrhn7myhgj")
		#	DisplayServer.send_toast_notification(_title, _text, _app_icon,
		#		func(_a: int, b: DisplayServer.NotificationStatus):
		#			#print("notification callbacks")
		#			#print(_a)
		#			#print(b)
		#			if b == DisplayServer.NOTIFICATION_ACTIVATED:
		#				if channel_id is int:
		#					open_channel_from_selector(channel_id)
		#				else:
		#					instance.main_channel.show()
		#				instance.get_window().grab_focus()
		#			return
		#	)
		
	var ghost_to_skeleton: bool = true
	if channel_id == SigDB.CHANNEL_SKELETON_KEY:
		new_message.key = SigDB.CHANNEL_SKELETON_KEY
		ghost_to_skeleton = false
	channel.add_message_node(new_message, ping)
	
	if get_active_channel().id != channel_id and get_active_channel().id != SigDB.CHANNEL_SKELETON_KEY:
		spooky_channel.set_notification()
	
	if ghost_to_skeleton:
		var ske_message: TransEntry = transmission_entry_scene.instantiate()
		ske_message.timestamp = new_message.timestamp
		ske_message.sender = new_message.sender
		ske_message.trans = new_message.trans
		ske_message.message = integer_message
		ske_message.key = channel_id
		spooky_channel.add_message_node(ske_message)
	
	if is_instance_valid(history):
		history.add(sender, channel_id, transmission_number, integer_message)

enum State {
	CONNECTING,
	CONNECTED,
	FAILED_TO_CONNECT,
	DISCONNECTING,
	DISCONNECTED,
	WILL_AUTO_RECONNECT_SOON,
	UNKNOWN_WORD,
	INPUT_TOO_LONG,
	INPUT_ENCRYPT_TOO_SHORT,
	INPUT_COMMAND_LENGTH_INVALID,
	INPUT_LENGTH_INVALID,
	DUPLICATE_NAME,
	DUPLICATE_NUMBER,
}

static func channel_exists(id = null) -> bool:
	if id == null:
		return true
	return instance.channel_container.has_node(str(id))

static func channel_is_selectable(id = null) -> bool:
	if id == null:
		return true
	var has: bool = instance.channel_container.has_node(str(id))
	if not has:
		return false
	var node = instance.channel_container.get_node(str(id))
	return not instance.channel_container.is_tab_hidden(node.get_index())

static func open_channel_from_selector(id: int) -> void:
	if get_active_channel().id == id:
		return
	if get_active_channel().id == SigDB.CHANNEL_SKELETON_KEY:
		return
	var has_skeleton_key := SigDB.CHANNEL_SKELETON_KEY in SettingsHandler.opened_channels
	var has_key := id in SettingsHandler.opened_channels
	if has_skeleton_key and not has_key:
		id = SigDB.CHANNEL_SKELETON_KEY
	Chat.get_channel_node(id)
	Chat.focus_channel(id)

## gets channel node given an id.
## if an id is not provided, the default channel is used
## if a channel does not exist, its scene will be instantiated and set up
static func get_channel_node(id = null) -> ChatChannel:
	if id == null:
		return instance.main_channel
	if instance.channel_container.has_node(str(id)):
		return instance.channel_container.get_node(str(id))
	var channel_node: ChatChannel = chat_channel_scene.instantiate()
	instance.channel_container.add_child(channel_node)
	var tab_id = channel_node.get_index()
	channel_node.set_channel_name(id)
	channel_node.try_show_history()
	
	instance.channel_container.set_tab_hidden(tab_id, not SettingsHandler.opened_channels.has(tab_id))
	#instance.channel_container.set_tab_hidden(tab_id, not SettingsHandler.opened_channels.has(SKELETON_KEY))
	
	return channel_node

static func get_current_channel_node() -> ChatChannel:
	return instance.channel_container.get_child(instance.channel_container.current_tab)

static func enable_channel(id: int, save: bool = true):
	var tabber: TabContainer = instance.channel_container
	var had_tab: bool = channel_exists(id)
	var tab_id = get_channel_node(id).get_index()
	tabber.set_tab_hidden(tab_id, false)
	if save and id not in SettingsHandler.opened_channels:
		SettingsHandler.opened_channels.append(id)
		if had_tab:
			save_tab_order()
		else:
			SettingsHandler.save()
	if id == SigDB.CHANNEL_SKELETON_KEY:
		for tab_to_bone in range(tabber.get_tab_count()):
			var bone_id: Variant = (tabber.get_child(tab_to_bone) as ChatChannel).id
			if bone_id is not int:
				continue
			tabber.set_tab_hidden(tab_to_bone, not bone_id in SettingsHandler.opened_channels)

static func disable_channel(id: int):
	var tabber: TabContainer = instance.channel_container
	var tab_id = get_channel_node(id).get_index()
	tabber.set_tab_hidden(tab_id, true)
	if id in SettingsHandler.opened_channels:
		SettingsHandler.opened_channels.erase(id)
		save_tab_order()
	#if id == SKELETON_KEY:
	#	for tab_to_bone in range(tabber.get_tab_count()):
	#		var tab_to_check: Control = tabber.get_tab_control(tab_to_bone)
	#		if tab_to_check is not ChatChannel:
	#			continue
	#		tab_to_check = tab_to_check as ChatChannel
	#		var signal_key = tab_to_check.id
	#		if signal_key is not int:
	#			continue
	#		signal_key = signal_key as int
	#		if not SettingsHandler.opened_channels.has(signal_key):
	#			tabber.set_tab_hidden(tab_to_bone, true)

static func focus_channel(id: int):
	enable_channel(id, false)
	get_channel_node(id).visible = true

func _update_skeleton_key_notification() -> void:
	for c: ChatChannel in channel_container.get_children():
		if c.id == SigDB.CHANNEL_SKELETON_KEY:
			continue
		if c.has_notification():
			return
	get_channel_node(SigDB.CHANNEL_SKELETON_KEY).clear_notification()

func _on_tab_container_tab_changed(tab: int) -> void:
	var cha: ChatChannel = channel_container.get_child(tab)
	cha.clear_notification()
	if cha.id != SigDB.CHANNEL_SKELETON_KEY:
		_update_skeleton_key_notification()
	var debone_zone: bool = SigDB.CHANNEL_SKELETON_KEY not in SettingsHandler.opened_channels
	for c: ChatChannel in channel_container.get_children():
		if cha.id == SigDB.CHANNEL_SKELETON_KEY:
			c.clear_notification()
		if debone_zone:
			continue
		if c.id is not int:
			continue
		if c.id in SettingsHandler.opened_channels:
			continue
		if c.is_visible_in_tree():
			continue
		disable_channel(c.id)
	#refresh_can_close()

static func new_log(state: State, args: Array = []) -> void:
	var new_message: StatusLogEntry = status_log_entry_scene.instantiate()
	new_message.timestamp = Time.get_ticks_msec()
	match state:
		State.CONNECTING:
			new_message.translation_key = "SYSTEM_CONNECTING"
		State.CONNECTED:
			new_message.translation_key = "SYSTEM_CONNECTED"
		State.FAILED_TO_CONNECT:
			new_message.translation_key = "SYSTEM_CONNECTION_FAILED"
		State.DISCONNECTING:
			new_message.translation_key = "SYSTEM_DISCONNECTING"
		State.DISCONNECTED:
			new_message.translation_key = "SYSTEM_DISCONNECTED"
		State.WILL_AUTO_RECONNECT_SOON:
			new_message.translation_key = "SYSTEM_WILL_RECONNECT"
			new_message.translation_plural_n_or_null = int(args[0])
			new_message.arguments = [int(args[0])]
		State.UNKNOWN_WORD:
			# UNKNOWN SIGNAL IS [ %s, %s, %s, etc ]
			var inner: String = ""
			for idx in range(args.size()):
				if idx > 0:
					inner += " "
				inner += str(args[idx])
			new_message.translation_key = "SYSTEM_UNKNOWN_SIGNAL"
			new_message.arguments = [inner]
		State.INPUT_TOO_LONG:
			new_message.translation_key = "SYSTEM_TOO_LONG"
			new_message.arguments = {"maxLength": Main.MAX_MESSAGE_LENGTH, "trxSize": args[0]}
		State.INPUT_ENCRYPT_TOO_SHORT:
			new_message.translation_key = "SYSTEM_CHANNEL_INPUT_TOO_SHORT"
			new_message.arguments = args
		State.INPUT_COMMAND_LENGTH_INVALID:
			new_message.translation_key = "SYSTEM_INPUT_LENGTH_INVALID_TWO"
			new_message.arguments = args
		State.INPUT_LENGTH_INVALID:
			# one arg -> must be equal
			# two args -> range
			if len(args) == 1:
				new_message.translation_key = "SYSTEM_INPUT_LENGTH_INVALID_VAR"
				new_message.arguments = args
		State.DUPLICATE_NAME:
			new_message.translation_key = "SYSTEM_DUPLICATE_NAME"
			new_message.arguments = {
				"sig0": absi(int(args[0])),
				"sig1": absi(int(args[1])),
				"name": args[2]
			}
		State.DUPLICATE_NUMBER:
			new_message.translation_key = "SYSTEM_DUPLICATE_NUMBER"
			new_message.arguments = args
	
	# arbitrary impossible sender for purposes of chat seperators
	new_message.sender = -1574
	get_current_channel_node().add_message_node(new_message)

func _on_message_edit_submit_text(message: String):
	get_current_channel_node().scroll_container.scroll_to_bottom()
	var send_result: Array = Main.instance.send_message(message)#.remove_char(ord(TransmissionEdit.DELIMITER_CHARACTER)))
	if send_result[0]:
		trans_edit.text = ""
	match send_result[1]:
		Main.MessageCompilationResult.MESSAGE_SENT:
			SoundManager.play_sound(SoundManager.Sounds.MESSAGE_SENT)
		Main.MessageCompilationResult.MESSAGE_FAILED:
			SoundManager.play_sound(SoundManager.Sounds.FAIL)
		Main.MessageCompilationResult.COMMAND_SENT:
			SoundManager.play_sound(SoundManager.Sounds.COMMAND_ACCEPTED)
		Main.MessageCompilationResult.SHOW_SENT:
			SoundManager.play_sound(SoundManager.Sounds.OPEN_UI)
		Main.MessageCompilationResult.HIDE_SENT:
			SoundManager.play_sound(SoundManager.Sounds.CLOSE_UI)
		Main.MessageCompilationResult.REDUNDANT:
			SoundManager.play_sound(SoundManager.Sounds.REDUNDANT)

static func save_tab_order():
	instance._save_tab_order()

func _save_tab_order():
	var new_order: PackedInt64Array = []
	var idx: int = 0
	for c: ChatChannel in channel_container.get_children():
		if c.id == null:
			SettingsHandler.where_is_main_chat = idx
		if c.id is not int:
			continue
		if c.id not in SettingsHandler.opened_channels:
			continue
		idx += 1
		new_order.append(c.id)
	SettingsHandler.opened_channels = new_order
	SettingsHandler.save()

func _on_tab_container_active_tab_rearranged(_idx_to):
	save_tab_order()

func _on_save_cooldown_timeout():
	save_history()

#endregion

#region Little Menu

func hide_qt_panel():
	quick_transmission_panel.hide()

func popup_qt_panel():
	quick_transmission_panel.show()
	quick_transmission_panel.reset_size.call_deferred()
	quick_transmission_browser.clear_search()
	quick_transmission_browser.select_search_bar()

func _on_quick_transmission_pressed():
	if quick_transmission_panel.visible:
		hide_qt_panel()
	else:
		popup_qt_panel()

func _on_library_browser_transmission_opened(path_array, tr_name):
	var c0: int = trans_edit.get_caret_column()
	var l0: int = trans_edit.get_caret_line()
	trans_edit.suppress_autocomplete(true)
	trans_edit.insert_text_at_caret(
		DictionaryHandler.signals_to_words(
			LibraryHandler.get_transmission(path_array, tr_name),
			true
		)
	)
	trans_edit.suppress_autocomplete(false)
	var c1: int = trans_edit.get_caret_column()
	var l1: int = trans_edit.get_caret_line()
	trans_edit.grab_focus()
	trans_edit.select(l0, c0, l1, c1)
	hide_qt_panel()
	quick_transmission_browser.clear_search()

#endregion

#region Parse Bar

func _on_message_edit_caret_changed():
	_refresh_parse_bar()

func _on_message_edit_text_changed():
	_refresh_parse_bar()

func _on_message_edit_text_set():
	_refresh_parse_bar()

func _on_parse_bar_box_item_rect_changed():
	if is_node_ready():
		await get_tree().process_frame
		_post_update_parse_bar.call_deferred()

var _fake_result: String = ""
var _sel_sig: String = ""

func reload_parse_par():
	parse_bar_panel.visible = SettingsHandler.do_parsebar
	_refresh_parse_bar()

func _refresh_parse_bar():
	if not SettingsHandler.do_parsebar:
		return
	var input: String = trans_edit.get_selected_text()
	
	if not input:
		input = trans_edit.get_line(trans_edit.get_caret_line())
		#input = trans_edit.get_
		#input = trans_edit.get_line_wrapped_text(trans_edit.get_caret_line())[trans_edit.get_caret_wrap_index()]
	
	if input.length() > 2048:
		input = input.right(2048)
	
	#input = input.remove_char(ord(TransmissionEdit.DELIMITER_CHARACTER))
	
	var result: String = ""
	
	#print(input)
	
	TransmissionCompilation.compile_text(input)
	var d := TransmissionCompilation.get_as_data_dict()
	var starts: PackedInt32Array = d["starts"]
	var lengths: PackedInt32Array = d["lengths"]
	var sigs: PackedInt64Array = d["signals"]
	var prevend: int = 0
	var look_for_c: bool = true
	var _c: int = trans_edit.get_caret_column()
	_fake_result = ""
	_sel_sig = ""
	for idx: int in range(starts.size() + 1):
		var start: int = starts[idx] if idx < starts.size() else (input.length() + 1)
		var end: int = start + lengths[idx] if idx < starts.size() else 0
		var this_is_it: bool = false
		if result:
			result += " "
			if look_for_c:
				_fake_result += " "
		
		if start > prevend:
			var bad: String = input.substr(prevend, start - prevend).strip_edges().replace_chars("\n\t", ord(" "))
			if bad:
				if look_for_c and _c < start:
					look_for_c = false
					this_is_it = true
					_sel_sig = str(bad)
				result += str(
					"[su2 u=", this_is_it, " s=", not this_is_it, "]",
					"[color=#cc4452]",
					bad,
					"[/color][/su2] "
				)
				if look_for_c:
					_fake_result += str(bad, " ")
			this_is_it = false
		if look_for_c and end >= _c:
			look_for_c = false
			this_is_it = true
		if idx < starts.size():
			var sig: int = sigs[idx]
			var toadd: String = DictionaryHandler.get_or_default_signal_name(sig)
			if this_is_it:
				_sel_sig = toadd
			var col: Color
			var hint: String = ""
			if sig < 0:
				col = Color(0.867, 0.933, 1.0, 1.0)
				hint = str("|", sig)
			else:
				col = Color(0.867, 1.0, 0.933, 0.498)
			result += str(
				"[su2 u=", this_is_it, " s=", false, "]",
				"[color=", col.to_html(), "]",
				str("[hint=\"", hint, "\"]") if hint else "",
				toadd.replace("[", "[lb]"),
				"[/hint]" if hint else "",
				"[/color][/su2]"
			)
			if look_for_c:
				_fake_result += str(toadd)
		prevend = end
	
	parse_bar_word.text = result
	_post_update_parse_bar.call_deferred()
	get_viewport().update_mouse_cursor_state.call_deferred()

func _post_update_parse_bar():
	var b: HScrollBar = parse_bar_scroll.get_h_scroll_bar()
	var font = parse_bar_word.get_theme_default_font()
	var px = parse_bar_word.get_theme_default_font_size()
	
	var to: float = font.get_string_size(_fake_result, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	var off: float = font.get_string_size(_sel_sig, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	
	parse_bar_right_spacer.custom_minimum_size.x = parse_bar_scroll.size.x
	var target: float = to - 0.5 * b.page + 0.5 * off
	parse_bar_left_spacer.custom_minimum_size.x = max(-target, 0)
	b.value = max(target, 0)
	if b.value + b.page > b.max_value:
		b.value = b.max_value

#endregion


func _on_visibility_changed():
	if is_visible_in_tree():
		_update_skeleton_key_notification.call_deferred()
