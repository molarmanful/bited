class_name WinFinder
extends Window

signal query(q: String)

@export var input: LineEdit
@export var btn_ok: Button

var _timer_input := Timer.new()


func _init() -> void:
	_timer_input.one_shot = true
	add_child(_timer_input)


func _ready() -> void:
	hide()

	input.text_changed.connect(
		func(_q):
			_timer_input.stop()
			_timer_input.start(0.4)
	)
	input.text_submitted.connect(
		func(_q):
			_timer_input.stop()
			_timer_input.timeout.emit()
	)
	_timer_input.timeout.connect(func(): query.emit(input.text))
	close_requested.connect(hide)
	btn_ok.pressed.connect(hide)


func find() -> void:
	show()
	input.grab_focus()
