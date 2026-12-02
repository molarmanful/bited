class_name PgNew
extends PanelContainer

@export var pg_x: Container
@export var pg_over_warn: PgOverWarn

@export var input_id: IDVal
@export var input_preset: OptionButton

@export var btn_start: Button
@export var btn_cancel: Button


func _ready() -> void:
	hide()
	btn_start.hide()

	btn_start.pressed.connect(_start)
	btn_cancel.pressed.connect(
		func():
			hide()
			pg_x.show()
	)
	input_id.text_changed.connect(_act_valid)


func begin() -> void:
	input_id.text = ""
	_focus()


func _focus() -> void:
	show()
	input_id.grab_focus()


func _act_valid(_new := input_id.text) -> void:
	if input_id.validate():
		btn_start.hide()
		return
	btn_start.show()


func _start() -> void:
	if input_id.validate():
		return

	hide()
	var ok := await pg_over_warn.warn(input_id.text)
	if not ok:
		_focus()
		return

	match input_preset.selected:
		1:
			StateVars.font = BFont.creep2()
		2:
			StateVars.font = BFont.cozette()
		3:
			StateVars.font = BFont.unifontex()
		_:
			StateVars.font = BFont.new()

	StateVars.font.id = input_id.text
	StateVars.font.init_font()

	StateVars.start_all()
