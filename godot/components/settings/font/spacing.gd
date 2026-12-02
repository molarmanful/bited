extends OptionButton

var _opts := ["M", "P", "C"]


func save() -> void:
	StateVars.font.spacing = _opts[selected]


func load() -> void:
	selected = _opts.find(StateVars.font.spacing)
