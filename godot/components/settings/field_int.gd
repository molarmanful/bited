extends SpinFoc

@export var prop: NodePath


func save() -> void:
	StateVars.font.set_indexed(prop, value)


func load() -> void:
	value = StateVars.font.get_indexed(prop)
