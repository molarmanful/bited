class_name Virt
extends RefCounted

signal changed

var length := 0:
	set(n):
		length = maxi(0, n)
		changed.emit()
var w_sizer := 0:
	set(n):
		w_sizer = n
		changed.emit()
var h_view := 0:
	set(n):
		h_view = n
		changed.emit()
var v_scroll := 0:
	set(n):
		var w := Vector2i(i0, i1)
		v_scroll = n
		if w != Vector2i(i0, i1):
			changed.emit()

var size_table: Vector2i:
	get:
		return _dims * _size_item_gap + Vector2i.ONE

var len_ideal: int:
	get:
		return _row1 * _cols - i0
var i0: int:
	get:
		return _row0 * _cols
var i1: int:
	get:
		return mini(length, _row1 * _cols)

var pad_top: int:
	get:
		return _row0 * _size_item_gap.y
var _w_item: int:
	get:
		return StateVars.font.thumb_size_cor
var _h_item: int:
	get:
		return 25 + _w_item
var _size_item: Vector2i:
	get:
		return Vector2i(_w_item, _h_item)
var _size_item_gap: Vector2i:
	get:
		return _size_item + Vector2i.ONE

var _cols: int:
	get:
		var tw := StateVars.font.table_width
		if tw > 0:
			return tw
		var w := maxi(1, w_sizer / _size_item_gap.x - 1)
		if tw < 0:
			return mini(absi(tw), w)
		return w
var _rows: int:
	get:
		return ceil(length / float(_cols))
var _dims: Vector2i:
	get:
		return Vector2i(_cols, _rows)

var _rows_view: int:
	get:
		return h_view / _size_item_gap.y
var _rows_off: int:
	get:
		return 2
var _row_top: int:
	get:
		return v_scroll / _size_item_gap.y
var _row_bottom: int:
	get:
		return _row_top + _rows_view
var _row0: int:
	get:
		return clampi(_row_top - _rows_off, 0, _row1)
var _row1: int:
	get:
		return mini(_rows, _row_bottom + _rows_off)
