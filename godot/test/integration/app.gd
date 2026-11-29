class_name TestApp
extends RefCounted

var runner: GdUnitSceneRunner
var dir := DirAccess.create_temp("bited")


static func launch(suite: GdUnitTestSuite) -> RefCounted:
	var app := new()
	var main: Node = suite.auto_free(load("res://components/main.tscn").instantiate())
	main.data_dir = app.dir.get_current_dir()
	Engine.get_main_loop().root.size = Vector2i(1920, 1080)
	Engine.get_main_loop().node_added.connect(
		func(node: Node) -> void:
			if node is FileDialog:
				node.use_native_dialog = false
	)
	app.runner = suite.scene_runner(main)
	return app


func tmp(file: String) -> String:
	return dir.get_current_dir().path_join(file)


func find(f: Callable) -> Variant:
	for i in 100:
		var res: Variant = f.call()
		if res:
			return res
		await runner.simulate_frames(1)
	push_error("timed out")
	return null


func shown(pattern: String) -> bool:
	return await find(StateVars.find_child(pattern, true, false).is_visible_in_tree)


func click(label: String) -> void:
	var button: BaseButton = await find(
		func() -> BaseButton:
			for b: BaseButton in StateVars.find_children("*", "BaseButton", true, false):
				if b.is_visible_in_tree() and label in [b.text, b.tooltip_text]:
					return b
			return null
	)
	runner.set_mouse_position(button.get_screen_transform() * (button.size / 2))
	runner.simulate_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	await runner.await_input_processed()


func type(text: String) -> void:
	await find(
		func() -> bool:
			for l: LineEdit in StateVars.find_children("*", "LineEdit", true, false):
				if l.has_focus():
					return true
			return false
	)
	for c in text:
		var e := InputEventKey.new()
		e.unicode = c.unicode_at(0)
		e.pressed = true
		Input.parse_input_event(e)


func pick_file(path: String) -> void:
	var dialog: FileDialog = await find(
		func() -> FileDialog:
			for d: FileDialog in StateVars.find_children("*", "FileDialog", true, false):
				if d.visible:
					return d
			return null
	)
	dialog.current_path = ProjectSettings.globalize_path(path)
	dialog.file_selected.emit(dialog.current_path)
	dialog.hide()
