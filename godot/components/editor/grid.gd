class_name Grid
extends PanelContainer

signal refreshed

@export var editor: Editor
@export var layers: Layers
@export var node_wrapper: Container
@export var node_root: TextureRect
@export var node_ladd: TextureRect
@export var node_lsub: TextureRect
@export var node_view_lines: SubViewport
@export var node_lines: GridLines
@export var node_placeholder: Label

@export_group("Inputs")
@export var input_dwidth: SpinBox

@export_group("Button Groups")
@export var tools_group: ButtonGroup
@export var cmode_group: ButtonGroup

@export_group("Buttons")
@export var btn_is_abs: Button
@export var btn_prev_glyph: Button
@export var btn_next_glyph: Button
@export var btn_prev_uc: Button
@export var btn_next_uc: Button
@export var btn_flip_x: Button
@export var btn_flip_y: Button
@export var btn_rot_ccw: Button
@export var btn_rot_cw: Button
@export var btn_left: Button
@export var btn_down: Button
@export var btn_up: Button
@export var btn_right: Button
@export var btn_grid_clr: Button

var dim_grid: int:
	get:
		return StyleVars.grid_size_cor
var w_cell: int:
	get:
		return StyleVars.grid_px_size_cor
var w_grid: int:
	get:
		return dim_grid * w_cell
var pressed := false
var pattern: Pattern
var toolman := Tool.new(self)
var _table: Table:
	get:
		return editor.table

var _size_grid: Vector2i:
	get:
		return Vector2i(w_grid, w_grid)

var _tool_sel := "pen":
	set(t):
		_tool_sel = t
		toolman.tools[_tool_sel].pre()


func _ready() -> void:
	pattern = Pattern.new(node_root)
	node_ladd.texture = ImageTexture.new()
	node_lsub.texture = node_ladd.texture

	StateVars.settings.connect(refresh)
	StateVars.edit.connect(_start_edit)
	StateVars.edit_refresh.connect(refresh)
	StyleVars.set_grid.connect(refresh.bind(true))

	theme_changed.connect(pattern.update_tex)

	node_wrapper.visibility_changed.connect(
		func():
			node_placeholder.visible = not node_wrapper.visible
			editor.node_info.visible = node_wrapper.visible
			if not node_wrapper.visible:
				layers.hide()
	)

	input_dwidth.value_changed.connect(func(_new: float): _dwidth())

	tools_group.pressed.connect(func(btn: BaseButton): _tool_sel = btn.name)
	cmode_group.pressed.connect(
		func(btn: BaseButton):
			if layers.has_layers:
				layers.set_blend(Tool.CMode[btn.name] - Tool.CMode.T)
			else:
				toolman.cmode = Tool.CMode[btn.name]
	)

	btn_is_abs.toggled.connect(_is_abs)
	btn_prev_glyph.pressed.connect(_off_glyph.bind(-1))
	btn_next_glyph.pressed.connect(_off_glyph.bind(1))
	btn_prev_uc.pressed.connect(_off_uc.bind(-1))
	btn_next_uc.pressed.connect(_off_uc.bind(1))
	btn_flip_x.pressed.connect(_flip_x)
	btn_flip_y.pressed.connect(_flip_y)
	btn_rot_ccw.pressed.connect(_rot_ccw)
	btn_rot_cw.pressed.connect(_rot_cw)
	btn_left.pressed.connect(_translate.bind(Vector2i.LEFT))
	btn_down.pressed.connect(_translate.bind(Vector2i.DOWN))
	btn_up.pressed.connect(_translate.bind(Vector2i.UP))
	btn_right.pressed.connect(_translate.bind(Vector2i.RIGHT))
	btn_grid_clr.pressed.connect(_clear)

	refresh()


func _process(_delta: float) -> void:
	toolman.tools[_tool_sel].handle()
	pattern.update_tex()
	StateVars.undo_step()


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		_tt_line()
		return
	if e is not InputEventMouseButton:
		return
	if [MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_UP].has(e.button_index):
		return
	if not pressed and not toolman.tools[_tool_sel].enabled():
		return

	pressed = e.pressed
	toolman.tools[_tool_sel].handle(Tool.State.START if pressed else Tool.State.END)


func _start_edit(data_name: String, data_code: int) -> void:
	pattern.bitmap.data_name = data_name
	pattern.bitmap.data_code = data_code
	pattern.bitmap.dwidth = 0
	pattern.bitmap.is_abs = false
	pattern.cells.fill(false)
	pattern.bitmap.save(false)
	_table.to_update = true
	refresh(true)


func refresh(hard := false) -> void:
	if hard:
		pattern.clear()

	var row := pattern.bitmap.load()
	refreshed.emit()

	if not pattern.bitmap.data_name:
		editor.node_info.hide()
		node_wrapper.hide()
		return
	editor.node_info.show()
	node_wrapper.show()

	btn_is_abs.set_pressed_no_signal(pattern.bitmap.is_abs)
	btn_is_abs.tooltip_text = (
		"dwidth mode: %s" % ("dwidth" if pattern.bitmap.is_abs else "offset")
	)

	input_dwidth.allow_lesser = true
	input_dwidth.prefix = "w:" if pattern.bitmap.is_abs else "o:"
	input_dwidth.min_value = (-StateVars.font.dwidth * int(not pattern.bitmap.is_abs))
	input_dwidth.set_value_no_signal(pattern.bitmap.dwidth)
	input_dwidth.allow_lesser = false

	editor.node_info_text.text = StateVars.get_info(
		pattern.bitmap.data_name, pattern.bitmap.data_code, false, row
	)
	pattern.update_node()
	pattern.dirty = true
	_update_grid()


func _update_grid() -> void:
	tooltip_text = ""

	node_root.custom_minimum_size = _size_grid
	node_root.self_modulate = get_theme_color("fg")
	node_ladd.self_modulate = get_theme_color("layer_add")
	node_lsub.self_modulate = get_theme_color("layer_sub")

	node_view_lines.size = _size_grid
	node_lines.queue_redraw()
	await RenderingServer.frame_post_draw
	node_view_lines.get_parent().queue_redraw()


func _tt_line() -> void:
	tooltip_text = ""
	var pos := get_local_mouse_position()
	var origin := pattern.bitmap.origin
	var e := w_cell / 2

	for k in node_lines.lines_h:
		var v: int = node_lines.lines_h[k]
		var n := origin.y - v
		var nw := n * w_cell
		var p := pos.y
		if nw - e <= p and p <= nw + e:
			tooltip_text += (
				"%s%s: %d\n"
				% [
					node_lines.names[k],
					" x" if k == "origin" else "",
					v,
				]
			)

	for k in node_lines.lines_v:
		var v: int = node_lines.lines_v[k]
		var n := origin.x + v
		var nw := n * w_cell
		var p := pos.x
		if nw - e <= p and p <= nw + e:
			tooltip_text += (
				"%s%s: %d\n"
				% [
					node_lines.names[k],
					" y" if k == "origin" else "",
					v,
				]
			)


func _off_glyph(off: int) -> void:
	if _table.viewmode == Table.Mode.RANGE:
		(
			StateVars
			. db
			. query_with_named_bindings(
				(
					"""-- sql
					select name, code
					from font_{0}
					where
						(code between :a and :b)
						and ({1})
					order by
						{2}
					limit 1;
					"""
					. format(
						[
							StateVars.font.id,
							"code <= :code" if off < 0 else "code >= :code",
							"code desc, name desc" if off < 0 else "code, name",
						]
					)
				),
				{a = _table.start, b = _table.end - 1, code = pattern.bitmap.data_code + off}
			)
		)
	else:
		(
			StateVars
			. db
			. query_with_named_bindings(
				(
					"""-- sql
					select o.name, o.code
					from temp.tbl as o
					join temp.tbl as c on c.name = :name
					join font_{0} as i on o.name = i.name
					where
						{1}
					order by
						{2}
					limit 1;
					"""
					. format(
						[
							StateVars.font.id,
							"o.row <= c.row + :off" if off < 0 else "o.row >= c.row + :off",
							"o.row desc" if off < 0 else "o.row"
						]
					)
				),
				{off = off, name = pattern.bitmap.data_name}
			)
		)

	var qs := StateVars.db.query_result
	if not qs:
		return
	_start_edit(qs[0].name, qs[0].code)


func _off_uc(off: int) -> void:
	if _table.viewmode == Table.Mode.RANGE:
		var code1 := pattern.bitmap.data_code + off
		if code1 < _table.start or code1 >= _table.end:
			return
		_start_edit("U+%04X" % code1, code1)

	else:
		match _table.viewmode:
			Table.Mode.GLYPHS, Table.Mode.FINDER:
				(
					StateVars
					. db
					. query_with_named_bindings(
						"""-- sql
						select o.name, o.code
						from temp.tbl as o
						join temp.tbl as i on o.row = i.row + :off
						where
							i.name = :name;
						""",
						{off = off, name = pattern.bitmap.data_name}
					)
				)

			Table.Mode.PAGE:
				(
					StateVars
					. db
					. query_with_named_bindings(
						(
							"""-- sql
							select o.name, o.code
							from temp.tbl as o
							join temp.tbl as i on i.name = :name
							where
								o.code >= 0
								and {0}
							order by
								{1}
							limit 1;
							"""
							. format(
								[
									"o.row <= i.row + :off" if off < 0 else "o.row >= i.row + :off",
									"o.row desc" if off < 0 else "o.row"
								]
							)
						),
						{off = off, name = pattern.bitmap.data_name}
					)
				)

		var qs := StateVars.db.query_result
		if not qs:
			return
		_start_edit(qs[0].name, qs[0].code)


func _op(f: Callable) -> void:
	f.call()
	pattern.dirty = true
	pattern.bitmap.save()


func xform(x: int) -> void:
	var b := pattern.bitmap
	var q := b.to_gen()
	var s := BFont.shift(x, q)
	_op(
		func():
			b.update_cells(BFont.compose(q, [q.merged({xform = x, dx = s.x, dy = s.y, blend = 0})]))
	)


func _flip_x() -> void:
	if layers.has_layers:
		layers.flip_x()
	else:
		xform(1)


func _flip_y() -> void:
	if layers.has_layers:
		layers.flip_y()
	else:
		xform(2)


func _rot_ccw() -> void:
	if layers.has_layers:
		layers.rot_ccw()
	else:
		xform(6)


func _rot_cw() -> void:
	if layers.has_layers:
		layers.rot_cw()
	else:
		xform(5)


func _translate(dst: Vector2i) -> void:
	if layers.has_layers:
		layers.translate(dst)
	else:
		_op(func(): pattern.cells.translate(dst))


func _clear() -> void:
	if layers.has_layers:
		layers.clear_xform()
	else:
		_op(func(): pattern.cells.fill(false))


func _dwidth() -> void:
	pattern.bitmap.dwidth = int(input_dwidth.value)
	pattern.bitmap.save_dwidth()
	refresh(true)


func _is_abs(on: bool) -> void:
	pattern.bitmap.set_is_abs(on)
	pattern.bitmap.save_dwidth()
	refresh()
