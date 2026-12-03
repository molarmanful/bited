class_name Glyph
extends PanelContainer

const ScnGlyph := preload("glyph.tscn")

@export var node_code: Label
@export var node_tex: TextureRect
@export var btn_l: Button
@export var btn_r: Button

var ind := -1
var data_name := ""
var data_code := -1:
	set(c):
		data_code = c
		if c >= 0:
			data_name = "U+%04X" % data_code
		_refresh()

var selected := false:
	set(x):
		if selected == x:
			return
		selected = x
		_set_variation()
var nop := false:
	set(x):
		if nop == x:
			return
		nop = x
		_set_variation()
var edit := false:
	set(x):
		if edit == x:
			return
		edit = x
		_set_variation()
var _table: Table


static func create(t: Table) -> Glyph:
	var glyph := ScnGlyph.instantiate()
	glyph._table = t
	return glyph


func _ready() -> void:
	_set_thumb()

	StyleVars.theme_changed.connect(_set_thumb)


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_LEFT and not e.pressed:
			_lclick()
		elif e.button_index == MOUSE_BUTTON_RIGHT and not e.pressed:
			_rclick()


func _refresh() -> void:
	_set_label()
	_set_thumb()


func refresh_tex(gen: Dictionary) -> void:
	if _table.thumb_bitmap.dim != StateVars.font.thumb_size_pre:
		_table.thumb_bitmap = Bitmap.new(StateVars.font.thumb_size_pre)
	var img := _table.thumb_bitmap.place(gen).to_image()
	if data_name in _table.thumbs:
		_table.thumbs[data_name].update(img)
	else:
		_table.thumbs[data_name] = ImageTexture.create_from_image(img)
	_set_thumb()


func _set_thumb() -> void:
	var s := StateVars.font.thumb_size
	node_tex.custom_minimum_size = Vector2i(s, s)
	node_tex.self_modulate = get_theme_color("fg")
	if data_name in _table.thumbs:
		node_tex.texture = _table.thumbs[data_name]
		node_tex.self_modulate.a = 1
		return
	node_tex.texture = Thumb.tex.texture
	node_tex.self_modulate.a = .69


func _lclick() -> void:
	var shift := Input.is_physical_key_pressed(KEY_SHIFT)
	var ctrl := Input.is_physical_key_pressed(KEY_CTRL)

	_table.node_focus.grab_focus()

	if _table.pick_layer:
		if nop:
			return
		_table.editor.grid.layers.pick(data_name)
		return

	if shift and ctrl:
		_table.sel.select_range_inv(self)
		return

	if shift:
		_table.sel.select_range(self)
		return

	if ctrl:
		_table.sel.select_inv(self)
		return

	if not nop and selected and _table.sel.is_alone():
		StateVars.glyph_selected.emit(data_name, data_code)
		return

	_table.sel.select(self)


func _rclick() -> void:
	pass


func _set_variation() -> void:
	if nop and selected:
		theme_type_variation = "GlyphNopSel"
	if edit and selected:
		theme_type_variation = "GlyphEditSel"
	elif selected:
		theme_type_variation = "GlyphSel"
	elif edit:
		theme_type_variation = "GlyphEdit"
	elif nop:
		theme_type_variation = "GlyphNop"
	else:
		theme_type_variation = ""


func _set_label() -> void:
	if data_code < 0 or _is_noprint(data_code):
		node_code.text = data_name
		node_code.theme_type_variation = "GlyphTxt"
		return
	node_code.text = char(data_code)
	node_code.theme_type_variation = "GlyphUC"


static func _is_noprint(n: int) -> bool:
	const R: Array[int] = [0, 1, 0xD800, 0xDFFF + 1]
	return R.bsearch(n, false) % 2
