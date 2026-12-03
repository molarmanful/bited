extends SpinFoc


func save() -> void:
	StateVars.font.grid_size = value


func load() -> void:
	min_value = StateVars.font.grid_size_min
	value = StateVars.font.grid_size_cor
