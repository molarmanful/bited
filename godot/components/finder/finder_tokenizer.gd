class_name FinderTokenizer
extends RefCounted

enum Mode { X, STR, STR_ESC }


class Op:
	const AND = "&"
	const OR = "|"
	const NOT = "!"
	const LPAREN = "("
	const RPAREN = ")"


var tks: PackedStringArray
var tk := ""
var mode := Mode.X
var balance := 0


static func tokenize(q: String) -> PackedStringArray:
	var ftk := FinderTokenizer.new(q)
	return ftk.tks


func _init(q: String) -> void:
	for c in q:
		match mode:
			Mode.STR:
				tk += c
				match c:
					"\\":
						mode = Mode.STR_ESC
					'"':
						mode = Mode.X

			Mode.STR_ESC:
				if c not in ['"', "\\"]:
					tk += "\\"
				tk += c
				mode = Mode.STR

			_ when c == '"':
				mode = Mode.STR
				_next()
				tk += c

			_ when c in [Op.AND, Op.OR, Op.NOT, Op.LPAREN, Op.RPAREN]:
				_next()
				if c == Op.LPAREN:
					balance += 1
				if c == Op.RPAREN:
					if balance:
						balance -= 1
					else:
						tks.insert(0, Op.LPAREN)
				tks.append(c)

			_ when not c.strip_edges():
				_next()

			_:
				tk += c

	match mode:
		Mode.STR:
			tk += '"'
		Mode.STR_ESC:
			tk += "\\\\"
	_next()

	for _i in balance:
		tks.append(Op.RPAREN)


func _next() -> void:
	if tk:
		tks.append(tk)
		tk = ""
