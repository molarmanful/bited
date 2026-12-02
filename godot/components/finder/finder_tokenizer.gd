class_name FinderTokenizer
extends RefCounted

enum Mode { X, STR, STR_ESC }


class Op:
	const AND = "&"
	const OR = "|"
	const NOT = "!"
	const LPAREN = "("
	const RPAREN = ")"


var _tks: PackedStringArray
var _tk := ""
var _mode := Mode.X
var _balance := 0


static func tokenize(q: String) -> PackedStringArray:
	var ftk := FinderTokenizer.new(q)
	return ftk._tks


func _init(q: String) -> void:
	for c in q:
		match _mode:
			Mode.STR:
				_tk += c
				match c:
					"\\":
						_mode = Mode.STR_ESC
					'"':
						_mode = Mode.X

			Mode.STR_ESC:
				if c not in ['"', "\\"]:
					_tk += "\\"
				_tk += c
				_mode = Mode.STR

			_ when c == '"':
				_mode = Mode.STR
				_next()
				_tk += c

			_ when c in [Op.AND, Op.OR, Op.NOT, Op.LPAREN, Op.RPAREN]:
				_next()
				if c == Op.LPAREN:
					_balance += 1
				if c == Op.RPAREN:
					if _balance:
						_balance -= 1
					else:
						_tks.insert(0, Op.LPAREN)
				_tks.append(c)

			_ when not c.strip_edges():
				_next()

			_:
				_tk += c

	match _mode:
		Mode.STR:
			_tk += '"'
		Mode.STR_ESC:
			_tk += "\\\\"
	_next()

	for _i in _balance:
		_tks.append(Op.RPAREN)


func _next() -> void:
	if _tk:
		_tks.append(_tk)
		_tk = ""
