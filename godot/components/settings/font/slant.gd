extends OptionButton

var _opts := ["R", "I", "O", "RI", "RO"]


func save() -> void:
	StateVars.font.slant = _opts[selected]


func load() -> void:
	selected = _opts.find(StateVars.font.slant)
