extends XLFDVal

@export var prop: NodePath


func save() -> void:
	StateVars.font.set_indexed(prop, text)


func load() -> void:
	text = StateVars.font.get_indexed(prop)
