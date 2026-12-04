extends OptionButton

@export var prop: NodePath
@export var opts: PackedStringArray


func save() -> void:
	StateVars.font.set_indexed(prop, opts[selected])


func load() -> void:
	selected = opts.find(StateVars.font.get_indexed(prop))
