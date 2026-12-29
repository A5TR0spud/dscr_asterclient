extends MarginContainer
class_name ChatChannel
@onready var chat_display = $ScrollContainer/ChatDisplay
@onready var scroll_container: AutoScrollContainer = $ScrollContainer
@onready var scroll_bar: VScrollBar = $ScrollContainer.get_v_scroll_bar()
@onready var scroll_down_button: Button = $ScrollToNew
static var trx_scene = preload("uid://d4neakrhevfia")
var default_channel: bool = true
var id = null
var _unread_notification: bool = false
var _unread_ping: bool = false

const HIDE_EXCESS_TRANSMISSIONS: int = 32

var shown_transmissions: int = 0

var current_head_idx: int = 0
var current_head: ChatEntryNode = null
var fin: bool = false

func _ready() -> void:
	Radio.reload_localization.connect(update_name)
	update_margins()
	Radio.reload_settings.connect(update_margins)
	scroll_bar.value_changed.connect(_on_scroll)
	scroll_bar.changed.connect(set_scroll_down_vis)
	scroll_down_button.hide()

func update_margins():
	self.add_theme_constant_override("margin_bottom", 0 if SettingsHandler.do_parsebar else 12)

func _recalculate_sep(node: ChatEntry, adding: bool):
	var idx: int = node.get_index()
	var count: int = chat_display.get_child_count()
	if count == 1:
		node.set_sep_visibility(true)
		return
	var has_before: bool = idx > 0
	var has_after: bool = idx < count - 1
	var before_message: ChatEntry = chat_display.get_child(idx - 1) if has_before else null
	var after_message: ChatEntry = chat_display.get_child(idx + 1) if has_after else null
	var before_sender: int = before_message.sender if before_message is ChatEntry else -1
	var after_sender: int = after_message.sender if after_message is ChatEntry else -2
	var sender: int = node.sender
	if adding:
		if has_before:
			before_message.set_sep_visibility(before_sender != sender)
		if has_after:
			node.set_sep_visibility(after_sender != sender)
		else:
			node.set_sep_visibility(true)
	else:
		if has_before and has_after:
			before_message.set_sep_visibility(before_sender != after_sender)
		elif has_before and not has_after:
			before_message.set_sep_visibility(true)

func add_message_node(message: ChatEntry, mark_ping: bool = false):
	if message is TransEntry:
		shown_transmissions += 1
	message.tree_exiting.connect(_recalculate_sep.bind(message, false))
	chat_display.add_child(message)
	_recalculate_sep(message, true)
	
	if (
		(Chat.instance.channel_container.current_tab != get_index() and
		id != SigDB.CHANNEL_SKELETON_KEY and
		Chat.get_current_channel_node().id != SigDB.CHANNEL_SKELETON_KEY)
		or 
		not Chat.instance.is_visible_in_tree()
	):
		set_notification(mark_ping)
	#try_show_history()

func _input(event):
	if not is_visible_in_tree():
		return
	if event.is_action_pressed("ui_page_up", true):
		scroll_bar.value -= scroll_bar.page * 0.8
		accept_event()
	elif event.is_action_pressed("ui_page_down", true):
		scroll_bar.value += scroll_bar.page * 0.8
		accept_event()

func _on_scroll(val):
	if val < 0.01:
		try_show_one_history()
		scroll_bar.set_value_no_signal.call_deferred(0.1)
	elif scroll_container.is_scrolled_to_bottom():
		try_hide_history()
	set_scroll_down_vis()

func set_scroll_down_vis():
	scroll_down_button.visible = not scroll_container.bottom_is_visible()

func has_next() -> bool:
	if current_head == null:
		return false
	var ni: int = Chat.history.get_previous_idx(current_head_idx, id == SigDB.CHANNEL_SKELETON_KEY)
	if ni < 0:
		return false
	var n: ChatEntryNode = Chat.history.catalog[ni]
	if n == null:
		return false
	# failsafe to prevent leaks
	if id != SigDB.CHANNEL_SKELETON_KEY and n.has_channel:
		if n.channel != id:
			return false
	return true

func advance() -> bool:
	if current_head == null:
		return false
	var ni: int = Chat.history.get_previous_idx(current_head_idx, id == SigDB.CHANNEL_SKELETON_KEY)
	if ni < 0:
		return false
	var n: ChatEntryNode = Chat.history.catalog[ni]
	if n == null:
		return false
	# failsafe to prevent leaks
	if id != SigDB.CHANNEL_SKELETON_KEY and n.has_channel:
		if n.channel != id:
			return false
	current_head = n
	current_head_idx = ni
	return true

func try_show_one_history() -> bool:
	if fin:
		return false
	if current_head == null:
		current_head_idx = Chat.history.get_head_idx(id)
		if current_head_idx < 0:
			return false
		current_head = Chat.history.catalog[current_head_idx]
		var i: int = 0
		while current_head and i < shown_transmissions:
			if not advance():
				fin = true
				return false
			i += 1
	if current_head == null:
		return false
	var trx: TransEntry = trx_scene.instantiate()
	trx.message = current_head.message
	trx.timestamp = current_head.date_timestamp
	trx.timestamp_is_unix = true
	trx.sender = current_head.sender
	trx.trans = current_head.trx
	trx.is_historical = true
	#print("channel: ", id)
	#print("from: ", current_head.channel)
	#print("to idx: ", current_head.earlier_in_channel)
	@warning_ignore("incompatible_ternary")
	trx.key = current_head.channel if current_head.has_channel and id == SigDB.CHANNEL_SKELETON_KEY else null
	chat_display.add_child(trx)
	chat_display.move_child(trx, 0)
	_recalculate_sep(trx, true)
	shown_transmissions += 1
	if not advance():
		fin = true
	#else:
		#print("to: ", current_head.channel)
	return true

func try_show_history():
	if Chat.history == null:
		await Chat.instance.ready_for_history
	while shown_transmissions < HIDE_EXCESS_TRANSMISSIONS:
		if not try_show_one_history():
			return
		if fin:
			return

func try_hide_history():
	if shown_transmissions > HIDE_EXCESS_TRANSMISSIONS and scroll_container.is_scrolled_to_bottom():
		current_head = null
		fin = false
		for c in chat_display.get_children():
			if scroll_bar.page + 64 >= scroll_bar.max_value - scroll_bar.min_value:
				break
			if c is StatusLogEntry:
				c.queue_free()
			if c is TransEntry:
				c.queue_free()
				shown_transmissions -= 1
				if shown_transmissions <= HIDE_EXCESS_TRANSMISSIONS:
					break
	shown_transmissions = 0
	for c in chat_display.get_children():
		if c is TransEntry and not c.is_queued_for_deletion():
			shown_transmissions += 1

func _on_chat_display_child_entered_tree(_node):
	try_hide_history()

func set_channel_name(_id):
	self.name = str(_id)
	default_channel = false
	self.id = _id
	update_name()

func set_notification(pinged: bool = false):
	_unread_notification = true
	if pinged:
		_unread_ping = true
	update_name()
	Radio.notification_status_changed.emit()

func clear_notification():
	_unread_notification = false
	_unread_ping = false
	update_name()
	Radio.notification_status_changed.emit()

func has_notification() -> bool:
	return _unread_notification

func get_channel_name() -> String:
	if default_channel:
		return Localizer.translate(
			"CHAT_CHANNEL_NONE",
			DictionaryHandler.get_or_default_signal_name(SigDB.CHANNEL_SELECTOR)
		)
	return DictionaryHandler.get_or_default_signal_name(id) if id < 0 else str(id)

func update_name():
	var new_name: String
	if _unread_ping:
		new_name = Localizer.translate("CHAT_CHANNEL_PINGED", get_channel_name())
	elif _unread_notification:
		new_name = Localizer.translate("CHAT_CHANNEL_UNREAD", get_channel_name())
	else:
		new_name = get_channel_name()
	Chat.instance.channel_container.set_tab_title(
		get_index(), new_name
	)

func get_prefix() -> PackedInt64Array:
	if default_channel:
		return []
	else:
		return [SigDB.CHANNEL_SELECTOR, id]

func _on_scroll_to_new_pressed():
	scroll_container.scroll_to_bottom()
	try_hide_history()

func _on_visibility_changed():
	if not is_instance_valid(scroll_container):
		return
	if is_visible_in_tree() and scroll_container.bottom_is_visible():
		clear_notification()
