extends SpinFoc


func save() -> void:
	StateVars.font.grid_px_size = value


func load() -> void:
	value = StateVars.font.grid_px_size_cor
