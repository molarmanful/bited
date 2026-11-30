class_name FinderCompiler
extends RefCounted

enum Mode { X, Q, U, CAT, CAT_Q, PAGE, PAGE_Q, BLOCK, BLOCK_Q, NAME, NAME_Q }


class Op:
	const Q = ":;"
	const U = ":u"
	const CAT = ":cat"
	const CAT_Q = ":cat;"
	const PAGE = ":page"
	const PAGE_Q = ":page;"
	const BLOCK = ":block"
	const BLOCK_Q = ":block;"
	const GLYPH = ":glyph"
	const NAME = ":name"
	const NAME_Q = ":name;"
	const AND = "&"
	const OR = "|"
	const NOT = "!"
	const LPAREN = "("
	const RPAREN = ")"


class Sep:
	const AND = " and "
	const OR = " or "
	const NOT = "not "


var tks: PackedStringArray
var qs: PackedStringArray
var binds: Array
var i_tks := 0
var skip := 0
var mode := Mode.X
var sep := Sep.AND
var is_not := false
var args: PackedStringArray


static func exec(q: String):
	var fc := FinderCompiler.new()
	fc.tks = FinderTokenizer.tokenize(q)
	fc._parse()

	(
		StateVars
		. db
		. query_with_bindings(
			(
				"""-- sql
				delete from temp.tbl;

				insert into temp.tbl
				select row_number() over (order by id, g) - 1, g, id
				from (
					select id, name, category, printf('U+%04X', id) as g from uc.data
					union all
					select code, name, null, name from font_{1} where code < 0
				)
				where
					{0};

				select changes() as count;
				"""
				. format([fc.query(), StateVars.font.id])
			),
			fc.binds
		)
	)


func _parse() -> void:
	for tk in tks:
		i_tks += 1
		if skip > 0:
			skip -= 1
			continue

		match tk.to_lower():
			Op.Q:
				_next()
				mode = Mode.Q
			Op.U:
				_next()
				mode = Mode.U
			Op.CAT:
				_next()
				mode = Mode.CAT
			Op.CAT_Q:
				_next()
				mode = Mode.CAT_Q
			Op.PAGE:
				_next()
				mode = Mode.PAGE
			Op.PAGE_Q:
				_next()
				mode = Mode.PAGE_Q
			Op.BLOCK:
				_next()
				mode = Mode.BLOCK
			Op.BLOCK_Q:
				_next()
				mode = Mode.BLOCK_Q
			Op.GLYPH:
				_next()
				_push_qs("id in (select code from font_{0})".format([StateVars.font.id]))
			Op.NAME:
				_next()
				mode = Mode.NAME
			Op.NAME_Q:
				_next()
				mode = Mode.NAME_Q
			Op.AND:
				_next()
				sep = Sep.AND
			Op.OR:
				_next()
				sep = Sep.OR
			Op.NOT:
				_next()
				is_not = not is_not
			Op.LPAREN:
				_next()
				var fp := FinderCompiler.new()
				fp.tks = tks.slice(i_tks)
				fp._parse()
				_push_qs("({0})".format([fp.query()]))
				binds.append_array(fp.binds)
				skip = fp.i_tks
			Op.RPAREN:
				break
			_ when tk.begins_with('"'):
				args.append(JSON.parse_string(tk))
			_ when tk:
				args.append(tk)

	_next()


func _next() -> void:
	match mode:
		Mode.Q:
			_build_x(true)
		Mode.U:
			_build_u()
		Mode.CAT:
			_build_cat()
		Mode.CAT_Q:
			_build_cat(true)
		Mode.PAGE:
			_build_page()
		Mode.PAGE_Q:
			_build_page(true)
		Mode.BLOCK:
			_build_block()
		Mode.BLOCK_Q:
			_build_block(true)
		Mode.NAME:
			_build_name()
		Mode.NAME_Q:
			_build_name(true)
		_:
			_build_x()

	mode = Mode.X
	args.clear()


func _build_u() -> void:
	var xs: PackedStringArray
	for tk in args:
		var hs := Array(tk.to_upper().split("-", true, 1)).map(
			func(h: String): return h.trim_prefix("U+")
		)
		if hs.all(func(h: String): return h.is_valid_hex_number()):
			xs.append("id between ? and ?")
			binds.append(hs[0].hex_to_int())
			binds.append(hs[-1].hex_to_int())
	if xs:
		_push_qs("({0})".format([Sep.OR.join(xs)]))


func _build_cat(r := false) -> void:
	var xs: PackedStringArray
	for tk in args:
		if tk:
			xs.append(r"category like ? escape '\'")
			binds.append(("%s" if r else "%%%s%%") % tk)
	if xs:
		_push_qs("({0})".format([Sep.OR.join(xs)]))


func _build_page(r := false) -> void:
	var xs: PackedStringArray
	var ys: PackedStringArray
	for tk in args:
		if tk:
			xs.append(r"name like ? escape '\'")
			ys.append(("%s" if r else "%%%s%%") % tk)
	if xs:
		StateVars.db.query_with_bindings(
			"select id from uc.pages where {0};".format([" or ".join(xs)]), ys
		)
		xs.clear()
		for q in StateVars.db.query_result:
			xs.append("select code from uc.p_{0}".format([q.id]))
		if xs:
			_push_qs("id in ({0})".format([" union ".join(xs)]))


func _build_block(r := false) -> void:
	var xs: PackedStringArray
	for tk in args:
		if tk:
			xs.append(r"b.name like ? escape '\'")
			binds.append(("%s" if r else "%%%s%%") % tk)
	if xs:
		_push_qs(
			(
				"""
				id in (
					select d.id
					from uc.blocks as b
					join uc.data as d on d.id between b.start and b.end - 1
					where {0}
				)
				"""
				. format([Sep.OR.join(xs)])
			)
		)


func _build_name(r := false) -> void:
	var xs: PackedStringArray
	for tk in args:
		if tk:
			xs.append(r"g like ? escape '\'")
			binds.append(("%s" if r else "%%%s%%") % tk)
	if xs:
		_push_qs("({0})".format([Sep.OR.join(xs)]))


func _build_x(r := false) -> void:
	if args:
		var xs: PackedStringArray
		for tk in args:
			xs.append(r"name like ? escape '\'")
			binds.append(tk if r else "%%%s%%" % tk)
		if xs:
			_push_qs("({0})".format([Sep.OR.join(xs)]))


func query() -> String:
	return "".join(qs) if qs else "0"


func _push_qs(q: String) -> void:
	if qs:
		qs.append(sep)
	if is_not:
		qs.append(Sep.NOT)
	qs.append(q)
	sep = Sep.AND
	is_not = false
