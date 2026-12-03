extends Node

signal theme_changed

const THEMES := ["system", "dark", "light"]


func _ready() -> void:
	refresh_theme()

	StateVars.settings_saved.connect(refresh_theme)


func refresh_theme() -> void:
	var x := clampi(StateVars.cfg.get_value("display", "scale", 1), 1, 3)
	get_tree().root.content_scale_factor = x

	for win in get_tree().get_nodes_in_group("win_scale"):
		win.content_scale_factor = x

	var t: String = StateVars.cfg.get_value("display", "theme", "system")
	var theme := t if t != "system" else "dark" if DisplayServer.is_dark_mode() else "light"

	StateVars.root.set_theme(load("res://components/themes/%s.tres" % theme))
	theme_changed.emit()
