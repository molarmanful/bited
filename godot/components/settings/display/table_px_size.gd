extends SpinFoc


func save() -> void:
	StateVars.font.thumb_px_size = value


func load() -> void:
	value = StateVars.font.thumb_px_size
