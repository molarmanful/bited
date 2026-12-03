class_name WinAddProp
extends Window

@export var prop_val: PropVal
@export var btn_ok: Button
@export var btn_cancel: Button

var _confirm: Confirm


func _ready() -> void:
	hide()

	_confirm = Confirm.new(hide, null, btn_cancel)
	prop_val.validated.connect(btn_ok.set_visible)
	close_requested.connect(_confirm.cancel)
	btn_ok.pressed.connect(_ok)


func add(p: Dictionary) -> bool:
	prop_val.props = p
	prop_val.text = ""
	popup()
	prop_val.grab_focus()
	return await _confirm.out


func _ok() -> void:
	if prop_val.validate():
		return
	_confirm.ok()
