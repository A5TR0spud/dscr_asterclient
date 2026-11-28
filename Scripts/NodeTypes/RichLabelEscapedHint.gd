extends RichTextLabel
class_name RichLabelEscapedHint

func _make_custom_tooltip(for_text: String) -> Object:
	if for_text.is_empty():
		return null
	var lab: Label = Label.new()
	lab.text = AutocompleteManager.decode_special_chars(for_text)
	return lab
