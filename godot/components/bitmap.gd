class_name Bitmap
extends RefCounted

var cells: BitGlyph
var dim: int:
	get:
		return cells.get_size().x
var data_code := -1
var data_name := ""

var dwidth := 0
var is_abs := false
var dwidth_calc: int:
	get:
		return StateVars.font.dwidth * int(not is_abs) + dwidth
var origin: Vector2i:
	get:
		return _corner_bl - Vector2i(0, StateVars.font.desc)
var _corner_bl: Vector2i:
	get:
		return (Vector2i(dim, dim) - Vector2i(dwidth_calc, -StateVars.font.bb.y)) / 2


func _init(d: int, cs := BitGlyph.create(Vector2i(d, d)), dc := -1, dn := "") -> void:
	cells = cs
	data_code = dc
	data_name = dn


func save(over := true) -> void:
	var gen := to_gen()
	StateVars.font.save_glyph(gen, over)


func save_dwidth() -> void:
	(
		StateVars
		. db
		. query_with_named_bindings(
			(
				"""-- sql
				update font_{0} set dwidth = :dwidth, is_abs = :is_abs where name = :name;
				"""
				. format([StateVars.font.id])
			),
			{dwidth = dwidth, is_abs = int(is_abs), name = data_name}
		)
	)
	StateVars.font.glyph_saved.emit(to_gen())


func load() -> Dictionary:
	(
		StateVars
		. db
		. query_with_named_bindings(
			(
				"""-- sql
				select
					f.name,
					f.code,
					f.dwidth,
					f.is_abs,
					f.bb_x,
					f.bb_y,
					f.off_x,
					f.off_y,
					f.img,
					u.name as uname,
					u.category
				from font_{0} as f
				left join uc.data as u on u.id = f.code
				where
					f.name = :name;
				"""
				. format([StateVars.font.id])
			),
			{name = data_name}
		)
	)
	var qs := StateVars.db.query_result
	if not qs:
		data_code = -1
		data_name = ""
		return {}

	update_cells(qs[0])
	return qs[0]


func to_gen() -> Dictionary:
	var bounds := cells.used_rect()
	var bl := Vector2i(bounds.position.x, bounds.end.y)
	var off := (bl - origin) * Vector2i(1, -1) if bounds.size else bounds.size
	var img: PackedByteArray
	if bounds:
		img = cells.region(bounds).to_bytes()

	return meta().merged(
		{bb_x = bounds.size.x, bb_y = bounds.size.y, off_x = off.x, off_y = off.y, img = img}
	)


func meta() -> Dictionary:
	return {name = data_name, code = data_code, dwidth = dwidth, is_abs = is_abs}


func _from_gen(gen: Dictionary) -> void:
	data_name = gen.name
	data_code = gen.code
	is_abs = gen.is_abs
	dwidth = gen.dwidth


func update_cells(gen := to_gen()) -> void:
	cells = place(gen)


func place(gen: Dictionary) -> BitGlyph:
	_from_gen(gen)
	var bg := BitGlyph.create_from_bytes(
		Vector2i(gen.bb_x, gen.bb_y), gen.img if gen.img else PackedByteArray()
	)
	var off := Vector2i(gen.off_x, -gen.off_y) + origin - Vector2i(0, gen.bb_y)
	bg.crop(Rect2i(-off, Vector2i(dim, dim)))
	return bg


func set_is_abs(ia: bool) -> void:
	var d := dwidth_calc
	is_abs = ia
	dwidth = d - StateVars.font.dwidth * int(not is_abs)
