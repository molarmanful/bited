class_name PgBDFWarn
extends PanelContainer

@export var input: TextEdit

@export var btn_ok: Button
@export var btn_cancel: Button

var confirm: Confirm


func _ready() -> void:
	hide()

	confirm = Confirm.new(hide, btn_ok, btn_cancel)


func warn(e: String) -> bool:
	input.text = e
	show()
	btn_cancel.grab_focus()
	return await confirm.out
