class_name PgOverWarn
extends PanelContainer

@export var btn_ok: Button
@export var btn_back: Button
@export var label: Label

var _confirm: Confirm


func _ready() -> void:
	hide()

	_confirm = Confirm.new(hide, btn_ok, btn_back)


func warn(id: String) -> bool:
	if not StateVars.has_font(id):
		return true

	label.text = ("Font with ID '%s' already exists in the database. Overwrite?" % id)
	show()
	btn_back.grab_focus()
	return await _confirm.out
