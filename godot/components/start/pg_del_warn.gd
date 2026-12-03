class_name PgDelWarn
extends PanelContainer

@export var label: Label

@export var btn_ok: Button
@export var btn_back: Button

var _confirm: Confirm


func _ready() -> void:
	hide()

	_confirm = Confirm.new(hide, btn_ok, btn_back)


func warn(id: String) -> bool:
	label.text = "You are about to delete the font at ID '%s'. Continue?" % id
	show()
	btn_back.grab_focus()
	return await _confirm.out
