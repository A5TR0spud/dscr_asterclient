extends RefCounted
class_name SettingsHandler

static var do_formatting: bool = true
static var truncate_message_size: int = 63
static var preferred_callsign: int = -1
static var font_size: int = 18
static var image_default: bool = false
static var opened_channels: Array = []
static var where_is_main_chat: int = 0
static var theme_color: int = 57
static var master_volume: float = 1.0
static var music_volume: float = 1.0
static var ping_volume: float = 1.0
static var img_invert_yaw: bool = false
static var img_invert_pitch: bool = false
static var img_invert_zoom: bool = false
static var do_bbcode: bool = false
static var color_signal_mode: int = 0
static var request_attention_mode: int = 0
static var use_at_undef: bool = false
static var language: String = ""
static var use_m0_ui: bool = false
static var websocket_address: String = Main.DSCR_URL
static var websocket_addresses: Array = [Main.DSCR_URL]
static var current_dictionary: String = "DICTIONARY-1.save"
static var confetti: bool = true
static var number_auto_sep: bool = true
static var backup_callsign: int = -1
static var failsafe_callsign_increment: bool = true
static var stretch_canvas: bool = false
static var stretch_scale: float = 1
static var right_handed_sidebar: bool = true
static var use_m0_elements: bool = true
static var crunch_image: bool = false
static var do_parsebar: bool = true
static var periodic_table_visualization: int = 0
static var require_pipe_escape: bool = true
static var low_contrast_mode: bool = true
static var do_callsign_jingle: bool = false

static func validate_and_set_language(code: String = language):
	if not LocaleMenu.is_lang_valid(code):
		LocaleMenu.open()
		return
	language = code
	TranslationServer.set_locale(language)
	Radio.reload_localization.emit()
	save()

static func apply_ui_scale(scale: float = stretch_scale):
	Main.instance.get_tree().root.content_scale_factor = scale

static func stretch_or_unstretch_canvas():
	var window: Window = Main.instance.get_tree().root
	window.content_scale_mode = (
		Window.CONTENT_SCALE_MODE_CANVAS_ITEMS if stretch_canvas else Window.CONTENT_SCALE_MODE_DISABLED
	)
	window.content_scale_factor = stretch_scale

static func delete_wss(address: String) -> void:
	if websocket_addresses.has(address):
		websocket_addresses.erase(address)
		save()

static func change_wss(old_address: String, new_address: String) -> void:
	var idx: int = websocket_addresses.find(old_address)
	if idx >= 0:
		websocket_addresses[idx] = new_address
		save()

static func add_wss(address: String) -> void:
	websocket_addresses.append(address)
	save()

static func initialize() -> void:
	# Setting names kept in PascalCase to keep backwards compatibility
	# also for some reason TMfDS uses PascalCase too. blegh.
	do_formatting = SaveSystem.settings.get_or_add("DoFormatting", do_formatting)
	image_default = SaveSystem.settings.get_or_add("ImageDefault", image_default)
	truncate_message_size = SaveSystem.settings.get_or_add("TruncateMessageSize", truncate_message_size)
	preferred_callsign = SaveSystem.settings.get_or_add("PreferredCallsign", preferred_callsign)
	font_size = SaveSystem.settings.get_or_add("FontSize", font_size)
	opened_channels = SaveSystem.settings.get_or_add("OpenedChannels", []).map(func (a): return int(a))
	theme_color = SaveSystem.settings.get_or_add("ThemeColor", theme_color)
	master_volume = SaveSystem.settings.get_or_add("MasterVolume", master_volume)
	music_volume = SaveSystem.settings.get_or_add("music_volume", music_volume)
	ping_volume = SaveSystem.settings.get_or_add("ping_volume", ping_volume)
	evaluate_volume()
	img_invert_pitch = SaveSystem.settings.get_or_add("img_invert_pitch", img_invert_pitch)
	img_invert_yaw = SaveSystem.settings.get_or_add("img_invert_yaw", img_invert_yaw)
	img_invert_zoom = SaveSystem.settings.get_or_add("img_invert_zoom", img_invert_zoom)
	do_bbcode = SaveSystem.settings.get_or_add("do_bbcode", do_bbcode)
	# update compat
	color_signal_mode = SaveSystem.settings.get_or_add("color_signal_mode", 1 if do_bbcode else 0)
	use_at_undef = SaveSystem.settings.get_or_add("use_at_undef", use_at_undef)
	language = SaveSystem.settings.get_or_add("language", language)
	use_m0_ui = SaveSystem.settings.get_or_add("use_m0_ui", use_m0_ui)
	if language == "m0":
		language = "en"
		use_m0_ui = true
	validate_and_set_language.call_deferred()
	websocket_address = SaveSystem.settings.get_or_add("WebsocketAddress", websocket_address)
	websocket_addresses = SaveSystem.settings.get_or_add("wss_addresses", websocket_addresses)
	if websocket_address not in websocket_addresses:
		websocket_addresses.append(websocket_address)
	if Main.DSCR_URL not in websocket_addresses:
		websocket_addresses.append(Main.DSCR_URL)
	current_dictionary = SaveSystem.settings.get_or_add("current_dictionary", current_dictionary)
	confetti = SaveSystem.settings.get_or_add("confetti", confetti)
	number_auto_sep = SaveSystem.settings.get_or_add("number_auto_sep", number_auto_sep)
	backup_callsign = SaveSystem.settings.get_or_add("backup_callsign", backup_callsign)
	failsafe_callsign_increment = SaveSystem.settings.get_or_add("failsafe_callsign_increment", failsafe_callsign_increment)
	stretch_canvas = SaveSystem.settings.get_or_add("stretch_canvas", stretch_canvas)
	stretch_scale = SaveSystem.settings.get_or_add("stretch_scale", stretch_scale)
	stretch_or_unstretch_canvas.call_deferred()
	where_is_main_chat = SaveSystem.settings.get_or_add("where_is_main_chat", where_is_main_chat)
	right_handed_sidebar = SaveSystem.settings.get_or_add("right_handed_sidebar", right_handed_sidebar)
	use_m0_elements = SaveSystem.settings.get_or_add("use_m0_elements", use_m0_elements)
	crunch_image = SaveSystem.settings.get_or_add("crunch_image", crunch_image)
	do_parsebar = SaveSystem.settings.get_or_add("do_parsebar", do_parsebar)
	periodic_table_visualization = SaveSystem.settings.get_or_add("periodic_table_visualization", periodic_table_visualization)
	require_pipe_escape = SaveSystem.settings.get_or_add("require_pipe_escape", require_pipe_escape)
	low_contrast_mode = SaveSystem.settings.get_or_add("low_contrast_mode", low_contrast_mode)
	request_attention_mode = SaveSystem.settings.get_or_add("request_attention_mode", request_attention_mode)
	do_callsign_jingle = SaveSystem.settings.get_or_add("do_callsign_jingle", do_callsign_jingle)

static func evaluate_volume() -> void:
	AudioServer.set_bus_volume_linear(
		AudioServer.get_bus_index("System"),
		master_volume * 0.667
	)
	AudioServer.set_bus_mute(
		AudioServer.get_bus_index("System"),
		master_volume <= 0.01
	)

	AudioServer.set_bus_volume_linear(
		AudioServer.get_bus_index("Music"),
		music_volume * 0.667
	)
	AudioServer.set_bus_mute(
		AudioServer.get_bus_index("Music"),
		music_volume <= 0.01
	)
	
	AudioServer.set_bus_volume_linear(
		AudioServer.get_bus_index("Ping"),
		ping_volume
	)
	AudioServer.set_bus_mute(
		AudioServer.get_bus_index("Ping"),
		ping_volume <= 0.01
	)

static func save() -> void:
	SaveSystem.save_settings()

static func export() -> void:
	SaveSystem.settings.set("DoFormatting", do_formatting)
	SaveSystem.settings.set("ImageDefault", image_default)
	SaveSystem.settings.set("TruncateMessageSize", truncate_message_size)
	SaveSystem.settings.set("PreferredCallsign", preferred_callsign)
	SaveSystem.settings.set("FontSize", font_size)
	SaveSystem.settings.set("OpenedChannels", opened_channels)
	SaveSystem.settings.set("ThemeColor", theme_color)
	SaveSystem.settings.set("MasterVolume", master_volume)
	SaveSystem.settings.set("img_invert_pitch", img_invert_pitch)
	SaveSystem.settings.set("img_invert_zoom", img_invert_zoom)
	SaveSystem.settings.set("img_invert_yaw", img_invert_yaw)
	SaveSystem.settings.set("do_bbcode", do_bbcode)
	SaveSystem.settings.set("color_signal_mode", color_signal_mode)
	SaveSystem.settings.set("use_at_undef", use_at_undef)
	SaveSystem.settings.set("language", language)
	SaveSystem.settings.set("use_m0_ui", use_m0_ui)
	SaveSystem.settings.set("wss_addresses", websocket_addresses)
	SaveSystem.settings.set("WebsocketAddress", websocket_address)
	SaveSystem.settings.set("current_dictionary", current_dictionary)
	SaveSystem.settings.set("confetti", confetti)
	SaveSystem.settings.set("music_volume", music_volume)
	SaveSystem.settings.set("ping_volume", ping_volume)
	SaveSystem.settings.set("number_auto_sep", number_auto_sep)
	SaveSystem.settings.set("backup_callsign", backup_callsign)
	SaveSystem.settings.set("failsafe_callsign_increment", failsafe_callsign_increment)
	SaveSystem.settings.set("stretch_canvas", stretch_canvas)
	SaveSystem.settings.set("stretch_scale", stretch_scale)
	SaveSystem.settings.set("where_is_main_chat", where_is_main_chat)
	SaveSystem.settings.set("right_handed_sidebar", right_handed_sidebar)
	SaveSystem.settings.set("use_m0_elements", use_m0_elements)
	SaveSystem.settings.set("crunch_image", crunch_image)
	SaveSystem.settings.set("do_parsebar", do_parsebar)
	SaveSystem.settings.set("periodic_table_visualization", periodic_table_visualization)
	SaveSystem.settings.set("require_pipe_escape", require_pipe_escape)
	SaveSystem.settings.set("low_contrast_mode", low_contrast_mode)
	SaveSystem.settings.set("request_attention_mode", request_attention_mode)
	SaveSystem.settings.set("do_callsign_jingle", do_callsign_jingle)
