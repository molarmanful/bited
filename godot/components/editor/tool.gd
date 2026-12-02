class_name Tool
extends RefCounted

enum State { X, START, END }
enum CMode { DEFAULT, T, F, INV, CELL, MAX }

var cmode := CMode.DEFAULT
var tools: Dictionary[String, _Tool]
var _grid: Grid
var _prev: BitGlyph
var _mask: BitGlyph
var _op := OP_BIT_OR
var _pivot: Vector2i

var _pos: Vector2i:
	get:
		return Vector2i(_grid.get_local_mouse_position() / _grid.w_cell)


func _init(g: Grid) -> void:
	_grid = g
	tools = {
		pen = ToolPen.new(self),
		line = ToolLine.new(self),
		rect = ToolRect.new(self),
		move = ToolMove.new(self)
	}


class _Tool:
	var name := "tool"
	var c_grid: Grid:
		get:
			return c_tool._grid
	var c_tool: Tool
	var p: Vector2i

	func _init(t: Tool) -> void:
		c_tool = t

	func pre() -> void:
		c_grid.pattern.node.mouse_default_cursor_shape = (Control.CURSOR_CROSS)

	func enabled() -> bool:
		return not c_grid.layers.has_layers

	func handle(state := State.X) -> void:
		if state == State.END:
			end()
			return

		if not c_grid.pressed:
			return

		p = c_tool._pos
		if state == State.START:
			start()

		update()
		c_grid.pattern.dirty = true

	func start() -> void:
		var a := get_a()
		match c_tool.cmode:
			CMode.T:
				c_tool._op = OP_BIT_OR
			CMode.F:
				c_tool._op = OP_SUBTRACT
			CMode.INV:
				c_tool._op = OP_BIT_XOR
			_:
				c_tool._op = OP_BIT_OR if a else OP_SUBTRACT
		c_tool._prev = c_grid.pattern.cells.dup()
		c_tool._mask = BitGlyph.create(c_tool._prev.get_size())
		c_tool._pivot = p
		c_grid.grab_focus()

	func get_a() -> bool:
		return c_tool.cmode != CMode.CELL or not c_grid.pattern.cells.get_bit(p)

	func update() -> void:
		pass

	func end() -> void:
		c_grid.pattern.bitmap.save()

	func apply_mask() -> void:
		c_grid.pattern.cells.copy_from(c_tool._prev)
		c_grid.pattern.cells.op(c_tool._op, c_tool._mask)


class ToolPen:
	extends _Tool

	func _init(t: Tool) -> void:
		super(t)
		name = "pen"

	func get_a() -> bool:
		return not c_grid.pattern.cells.get_bit(p)

	func update() -> void:
		super()
		c_tool._mask.line(c_tool._pivot, p)
		apply_mask()
		c_tool._pivot = p


class ToolLine:
	extends _Tool

	func _init(t: Tool) -> void:
		super(t)
		name = "line"

	func update() -> void:
		super()
		c_tool._mask.fill(false)
		c_tool._mask.line(c_tool._pivot, p)
		apply_mask()


class ToolRect:
	extends _Tool

	func _init(t: Tool) -> void:
		super(t)
		name = "rect"

	func update() -> void:
		super()
		c_tool._mask.fill(false)
		c_tool._mask.rect(
			Rect2i(c_tool._pivot, p - c_tool._pivot).abs().grow_individual(0, 0, 1, 1)
		)
		apply_mask()


class ToolMove:
	extends _Tool

	func _init(t: Tool) -> void:
		super(t)
		name = "move"

	func pre() -> void:
		c_grid.pattern.node.mouse_default_cursor_shape = Control.CURSOR_MOVE

	func enabled() -> bool:
		return true

	func update() -> void:
		super()
		if c_grid.layers.has_layers:
			c_grid.layers.preview(p - c_tool._pivot)
		else:
			c_grid.pattern.cells.copy_from(c_tool._prev)
			c_grid.pattern.cells.translate(p - c_tool._pivot)

	func end() -> void:
		if c_grid.layers.has_layers:
			if p != c_tool._pivot:
				c_grid.layers.translate(p - c_tool._pivot)
		else:
			super()
