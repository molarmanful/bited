class_name WinOverWarn
extends Window

@export var btn_ok: Button
@export var btn_nvm: Button
@export var label: Label

var _confirm: Confirm


func _ready() -> void:
	hide()

	_confirm = Confirm.new(hide, btn_ok, btn_nvm)
	close_requested.connect(_confirm.cancel)


func warn(id: String) -> bool:
	if not StateVars.has_font(id):
		return true

	label.text = ("Font with ID '%s' already exists in the database. Overwrite?" % id)
	show()
	btn_nvm.grab_focus()
	return await _confirm.out
