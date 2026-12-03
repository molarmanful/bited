class_name WinGlyph
extends Window

signal out(ok: bool)

@export var input: GlyphVal

@export var btn_ok: Button
@export var btn_cancel: Button


func _ready() -> void:
	hide()
	btn_ok.hide()

	input.validated.connect(btn_ok.set_visible)
	out.connect(func(_ok: bool): hide())
	close_requested.connect(out.emit.bind(false))
	btn_ok.pressed.connect(out.emit.bind(true))
	btn_cancel.pressed.connect(out.emit.bind(false))


func prompt(text := "") -> bool:
	input.text = text
	input.validate()
	show()
	input.grab_focus()
	return await out
