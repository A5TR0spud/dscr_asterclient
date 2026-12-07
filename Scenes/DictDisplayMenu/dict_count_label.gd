extends Label

func _ready():
	Radio.reload_dict.connect(refresh)
	Radio.reload_localization.connect(refresh)

func refresh():
	var keys_size = DictionaryHandler.word_keys.size()
	text = Localizer.translate_plural("DICT_COUNT", keys_size, keys_size)
