class_name Confirm
extends RefCounted

signal out(ok: bool)


func _init(close: Callable, btn_ok: BaseButton, btn_cancel: BaseButton) -> void:
	out.connect(close.unbind(1))
	if btn_ok:
		btn_ok.pressed.connect(ok)
	btn_cancel.pressed.connect(cancel)


func ok() -> void:
	out.emit(true)


func cancel() -> void:
	out.emit(false)
