extends SpinFoc


func save() -> void:
	StateVars.font.table_width = value


func load() -> void:
	value = StateVars.font.table_width
