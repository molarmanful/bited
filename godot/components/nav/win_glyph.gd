class_name WinGlyph
extends Window

@export var input: GlyphVal

@export var btn_ok: Button
@export var btn_cancel: Button

var _confirm: Confirm


func _ready() -> void:
	hide()
	btn_ok.hide()

	input.validated.connect(btn_ok.set_visible)
	_confirm = Confirm.new(hide, btn_ok, btn_cancel)
	close_requested.connect(_confirm.cancel)


func prompt(text := "") -> bool:
	input.text = text
	input.validate()
	show()
	input.grab_focus()
	return await _confirm.out
