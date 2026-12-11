extends VBoxContainer

@onready var tabber: TabBar = $Header/Tabber
@onready var tab_parent: Control = $TabContainer
@onready var chat: Chat = $TabContainer/Chat

func _ready():
	tabber.current_tab = 0
	_show_tab(0)
	Radio.reload_localization.connect(_refresh_loc)
	Radio.notification_status_changed.connect(_refresh_notif)
	_refresh_loc()

func _refresh_loc():
	tabber.set_tab_title(1, Localizer.translate("TAB_LIBRARY"))
	tabber.set_tab_title(2, Localizer.translate("TAB_SOURCES"))
	tabber.set_tab_title(3, Localizer.translate("TAB_REFERENCES"))
	_refresh_notif()

func _refresh_notif():
	if tabber.current_tab != 0 and chat.has_ping():
		tabber.set_tab_title(0,
			Localizer.translate("CHAT_CHANNEL_PINGED", 
				Localizer.translate("TAB_CHAT")
			)
		)
	elif tabber.current_tab != 0 and chat.has_unread():
		tabber.set_tab_title(0,
			Localizer.translate("CHAT_CHANNEL_UNREAD", 
				Localizer.translate("TAB_CHAT")
			)
		)
	else:
		tabber.set_tab_title(0, Localizer.translate("TAB_CHAT"))
	tabber.queue_redraw()

func _on_tabber_tab_changed(tab: int):
	_show_tab(tab)

func _show_tab(tab: int):
	for idx in range(tab_parent.get_child_count()):
		tab_parent.get_child(idx).visible = idx == tab
	_refresh_notif()

func _on_library_force_select():
	tabber.current_tab = 1
	_show_tab(1)

func _input(event):
	if event.is_action_pressed("tab_chat"):
		tabber.current_tab = 0
		_show_tab(0)
		accept_event()
		return
	if event.is_action_pressed("tab_library"):
		tabber.current_tab = 1
		_show_tab(1)
		accept_event()
		return
	if event.is_action_pressed("tab_sources"):
		tabber.current_tab = 2
		_show_tab(2)
		accept_event()
		return
	if event.is_action_pressed("tab_references"):
		tabber.current_tab = 3
		_show_tab(3)
		accept_event()
		return

func _on_tabber_draw():
	if tabber.current_tab == 0:
		return
	var rect: Rect2 = tabber.get_tab_rect(0)
	var from: Vector2 = Vector2(rect.position.x, rect.position.y + rect.size.y + 1)
	var to: Vector2 = Vector2(rect.position.x + rect.size.x, rect.position.y + rect.size.y + 1)
	if chat.has_ping():
		tabber.draw_line(from, to, Color.html("ff6679"), 2)
	elif chat.has_unread():
		tabber.draw_line(from, to, Color.html("66a1ff"), 2)
