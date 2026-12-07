class_name FinderCompiler
extends RefCounted

enum Mode {
	X,
	Q,
	U,
	CAT,
	CAT_Q,
	PAGE,
	PAGE_Q,
	BLOCK,
	BLOCK_Q,
	NAME,
	NAME_Q,
	PARENT,
	PARENT_Q,
	ANCESTOR,
	ANCESTOR_Q,
	CHILD,
	CHILD_Q,
	DESCENDANT,
	DESCENDANT_Q,
	DWIDTH,
	DWIDTH_REL,
	DWIDTH_ABS,
}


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
	const PARENT = ":parent"
	const PARENT_Q = ":parent;"
	const ANCESTOR = ":ancestor"
	const ANCESTOR_Q = ":ancestor;"
	const CHILD = ":child"
	const CHILD_Q = ":child;"
	const DESCENDANT = ":descendant"
	const DESCENDANT_Q = ":descendant;"
	const DWIDTH = ":dwidth"
	const DWIDTH_REL = ":dwidth_rel"
	const DWIDTH_ABS = ":dwidth_abs"
	const AND = "&"
	const OR = "|"
	const NOT = "!"
	const LPAREN = "("
	const RPAREN = ")"


class Sep:
	const AND = " and "
	const OR = " or "
	const NOT = "not "


var _tks: PackedStringArray
var _qs: PackedStringArray
var _binds: Array
var _i_tks := 0
var _skip := 0
var _mode := Mode.X
var _sep := Sep.AND
var _is_not := false
var _args: PackedStringArray


static func exec(q: String):
	var fc := FinderCompiler.new()
	fc._tks = FinderTokenizer.tokenize(q)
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
				. format([fc._query(), StateVars.font.id])
			),
			fc._binds
		)
	)


func _parse() -> void:
	for tk in _tks:
		_i_tks += 1
		if _skip > 0:
			_skip -= 1
			continue

		match tk.to_lower():
			Op.Q:
				_next()
				_mode = Mode.Q
			Op.U:
				_next()
				_mode = Mode.U
			Op.CAT:
				_next()
				_mode = Mode.CAT
			Op.CAT_Q:
				_next()
				_mode = Mode.CAT_Q
			Op.PAGE:
				_next()
				_mode = Mode.PAGE
			Op.PAGE_Q:
				_next()
				_mode = Mode.PAGE_Q
			Op.BLOCK:
				_next()
				_mode = Mode.BLOCK
			Op.BLOCK_Q:
				_next()
				_mode = Mode.BLOCK_Q
			Op.GLYPH:
				_next()
				_push_qs("id in (select code from font_{0})".format([StateVars.font.id]))
			Op.NAME:
				_next()
				_mode = Mode.NAME
			Op.NAME_Q:
				_next()
				_mode = Mode.NAME_Q
			Op.CHILD:
				_next()
				_mode = Mode.CHILD
			Op.CHILD_Q:
				_next()
				_mode = Mode.CHILD_Q
			Op.DESCENDANT:
				_next()
				_mode = Mode.DESCENDANT
			Op.DESCENDANT_Q:
				_next()
				_mode = Mode.DESCENDANT_Q
			Op.PARENT:
				_next()
				_mode = Mode.PARENT
			Op.PARENT_Q:
				_next()
				_mode = Mode.PARENT_Q
			Op.ANCESTOR:
				_next()
				_mode = Mode.ANCESTOR
			Op.ANCESTOR_Q:
				_next()
				_mode = Mode.ANCESTOR_Q
			Op.DWIDTH:
				_next()
				_mode = Mode.DWIDTH
			Op.DWIDTH_REL:
				_next()
				_mode = Mode.DWIDTH_REL
			Op.DWIDTH_ABS:
				_next()
				_mode = Mode.DWIDTH_ABS
			Op.AND:
				_next()
				_sep = Sep.AND
			Op.OR:
				_next()
				_sep = Sep.OR
			Op.NOT:
				_next()
				_is_not = not _is_not
			Op.LPAREN:
				_next()
				var fp := FinderCompiler.new()
				fp._tks = _tks.slice(_i_tks)
				fp._parse()
				_push_qs("({0})".format([fp._query()]))
				_binds.append_array(fp._binds)
				_skip = fp._i_tks
			Op.RPAREN:
				break
			_ when tk.begins_with('"'):
				_args.append(JSON.parse_string(tk))
			_ when tk:
				_args.append(tk)

	_next()


func _next() -> void:
	match _mode:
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
		Mode.PARENT:
			_build_parent()
		Mode.PARENT_Q:
			_build_parent(true)
		Mode.ANCESTOR:
			_build_ancestor()
		Mode.ANCESTOR_Q:
			_build_ancestor(true)
		Mode.CHILD:
			_build_child()
		Mode.CHILD_Q:
			_build_child(true)
		Mode.DESCENDANT:
			_build_descendant()
		Mode.DESCENDANT_Q:
			_build_descendant(true)
		Mode.DWIDTH:
			_build_dwidth()
		Mode.DWIDTH_REL:
			_build_dwidth(false)
		Mode.DWIDTH_ABS:
			_build_dwidth(true)
		_:
			_build_x()

	_mode = Mode.X
	_args.clear()


func _build_u() -> void:
	var xs: PackedStringArray
	for tk in _args:
		var hs := Array(tk.to_upper().split("-", true, 1)).map(
			func(h: String): return h.trim_prefix("U+")
		)
		if hs.all(func(h: String): return h.is_valid_hex_number()):
			xs.append("id between ? and ?")
			_binds.append(hs[0].hex_to_int())
			_binds.append(hs[-1].hex_to_int())
	if xs:
		_push_qs("({0})".format([Sep.OR.join(xs)]))


func _build_cat(r := false) -> void:
	var xs: PackedStringArray
	for tk in _args:
		if tk:
			xs.append(r"category like ? escape '\'")
			_binds.append(("%s" if r else "%%%s%%") % tk)
	if xs:
		_push_qs("({0})".format([Sep.OR.join(xs)]))


func _build_page(r := false) -> void:
	var xs: PackedStringArray
	var ys: PackedStringArray
	for tk in _args:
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
	for tk in _args:
		if tk:
			xs.append(r"b.name like ? escape '\'")
			_binds.append(("%s" if r else "%%%s%%") % tk)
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
	for tk in _args:
		if tk:
			xs.append(r"g like ? escape '\'")
			_binds.append(("%s" if r else "%%%s%%") % tk)
	if xs:
		_push_qs("({0})".format([Sep.OR.join(xs)]))


func _build_parent(r := false) -> void:
	var xs: PackedStringArray
	for tk in _args:
		if tk:
			xs.append(r"parent like ? escape '\'")
			_binds.append(("%s" if r else "%%%s%%") % tk)
	if xs:
		_push_qs(
			"g in (select child from layers_{0} where {1})".format(
				[StateVars.font.id, Sep.OR.join(xs)]
			)
		)


func _build_ancestor(r := false) -> void:
	var xs: PackedStringArray
	for tk in _args:
		if tk:
			xs.append(r"parent like ? escape '\'")
			_binds.append(("%s" if r else "%%%s%%") % tk)
	if xs:
		_push_qs(
			(
				"""
				g in (
					with recursive
						down(name) as (
							select child from layers_{0} where {1}
							union
							select l.child
							from layers_{0} as l
							join down on l.parent = down.name
						)
					select name from down
				)
				"""
				. format([StateVars.font.id, Sep.OR.join(xs)])
			)
		)


func _build_child(r := false) -> void:
	var xs: PackedStringArray
	for tk in _args:
		if tk:
			xs.append(r"child like ? escape '\'")
			_binds.append(("%s" if r else "%%%s%%") % tk)
	if xs:
		_push_qs(
			"g in (select parent from layers_{0} where {1})".format(
				[StateVars.font.id, Sep.OR.join(xs)]
			)
		)


func _build_descendant(r := false) -> void:
	var xs: PackedStringArray
	for tk in _args:
		if tk:
			xs.append(r"child like ? escape '\'")
			_binds.append(("%s" if r else "%%%s%%") % tk)
	if xs:
		_push_qs(
			(
				"""
				g in (
					with recursive
						up(name) as (
							select parent from layers_{0} where {1}
							union
							select l.parent
							from layers_{0} as l
							join up on l.child = up.name
						)
					select name from up
				)
				"""
				. format([StateVars.font.id, Sep.OR.join(xs)])
			)
		)


func _build_dwidth(is_abs: Variant = null) -> void:
	var xs: PackedStringArray
	var bs := [StateVars.font.dwidth if is_abs == null else 0, is_abs]
	for tk in _args:
		var i := tk.find("-", 1)
		var ns := [tk] if i < 0 else [tk.left(i), tk.substr(i + 1)]
		if ns.all(func(n: String): return n.is_valid_int()):
			xs.append("w between ? and ?")
			bs.append_array([ns[0].to_int(), ns[-1].to_int()])
	if xs:
		_push_qs(
			(
				"""
				g in (
					select name
					from (select name, is_abs, dwidth + iif(is_abs, 0, ?) as w from font_{0})
					where is_abs = coalesce(?, is_abs) and ({1})
				)
				"""
				. format([StateVars.font.id, Sep.OR.join(xs)])
			)
		)
		_binds.append_array(bs)


func _build_x(r := false) -> void:
	if _args:
		var xs: PackedStringArray
		for tk in _args:
			xs.append(r"name like ? escape '\'")
			_binds.append(tk if r else "%%%s%%" % tk)
		if xs:
			_push_qs("({0})".format([Sep.OR.join(xs)]))


func _query() -> String:
	return "".join(_qs) if _qs else "0"


func _push_qs(q: String) -> void:
	if _qs:
		_qs.append(_sep)
	if _is_not:
		_qs.append(Sep.NOT)
	_qs.append(q)
	_sep = Sep.AND
	_is_not = false
