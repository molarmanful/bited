class_name PgBDF
extends PanelContainer

@export var pg_x: Container
@export var pg_bdf_prog: PgBDFProg
@export var pg_bdf_err: PgBDFErr
@export var pg_bdf_warn: PgBDFWarn
@export var over_warn: PgOverWarn

@export var dialog_file: FileDialog
@export var input_path: LineEdit
@export var input_id: IDVal
@export var input_w: SpinBox

@export var btn_start: Button
@export var btn_cancel: Button

var _font: BFont


func _ready() -> void:
	btn_start.hide()

	btn_start.pressed.connect(_start)
	btn_cancel.pressed.connect(
		func():
			hide()
			pg_x.show()
	)
	dialog_file.file_selected.connect(_file_sel)
	dialog_file.canceled.connect(
		func():
			hide.call_deferred()
			pg_x.show.call_deferred()
	)
	input_id.text_changed.connect(_act_valid)


func begin() -> void:
	dialog_file.popup()


func _file_sel(path: String) -> void:
	_font = BFont.new()
	await get_tree().process_frame
	hide()
	pg_bdf_prog.show()
	await get_tree().process_frame
	var err := _font.read_file(path)
	pg_bdf_prog.hide()

	if err:
		pg_bdf_err.err.call_deferred(err)
		return

	if _font.warns:
		hide.call_deferred()
		pg_bdf_warn.warn.call_deferred("\n".join(_font.warns))
		var ok: bool = await pg_bdf_warn.confirm.out
		if not ok:
			pg_x.show()
			return

	input_id.text = ""
	show()
	input_id.grab_focus()
	input_path.text = path
	input_path.caret_column = input_path.text.length()
	input_w.value = _font.dwidth


func _act_valid(_new := input_id.text) -> void:
	if input_id.validate() or not dialog_file.current_file:
		btn_start.hide()
		return
	btn_start.show()


func _start() -> void:
	if input_id.validate() or not dialog_file.current_file:
		return

	hide()
	var ok := await over_warn.warn(input_id.text)
	if not ok:
		show()
		return

	_font.id = input_id.text
	_font.bb.x = input_w.value
	printt("FONT", _font.id)
	StateVars.db.query_with_named_bindings(
		"delete from locals.paths where id = :id;", {id = _font.id}
	)
	StateVars.load_parsed(_font)
	StateVars.start_all()
