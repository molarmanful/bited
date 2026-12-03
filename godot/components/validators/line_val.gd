class_name LineVal
extends LineFoc

signal validated(ok: bool)


func _ready() -> void:
	super()
	text_changed.connect(validate)


func sub(new: String) -> String:
	return new


func check() -> String:
	return ""


func validate(new := text) -> String:
	var old_len := text.length()
	var old_caret := caret_column
	text = sub(new)
	caret_column = old_caret + text.length() - old_len

	var err := check()
	if err:
		tooltip_text = err
		theme_type_variation = "LineEditErr"
		validated.emit(false)
		return err

	tooltip_text = ""
	theme_type_variation = ""
	validated.emit(true)
	return ""
