class_name TestApp
extends RefCounted

var runner: GdUnitSceneRunner
var dir := DirAccess.create_temp("bited")


static func launch(suite: GdUnitTestSuite) -> TestApp:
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


func import_bdf(path := "res://assets/bited.bdf", id := "a") -> void:
	await click("import")
	await pick_file(path)
	await type(id)
	await click("import")


func new_font(id: String, preset := 0) -> void:
	await click("new")
	await type(id)
	child("preset").select(preset)
	await click("start")


func open_font(id: String) -> void:
	await click("load")
	var tree: Tree = child("DB").tree
	for item in tree.get_root().get_children():
		if item.get_text(0) == id:
			item.select(0)
	await click("load")


func new_glyph(gname: String) -> void:
	await click("create new named glyph")
	await type(gname)
	await click("create")


func save_setting(setting: String, value: int) -> void:
	await click("settings")
	var spin: SpinBox = child(setting)
	spin.value = value
	await click("save & close")


func show_unicode() -> void:
	var charsets: Charsets = child("Charsets")
	charsets.unicode.select(0)
	await runner.simulate_frames(2)


func click(label: String) -> void:
	var button: BaseButton = await find(
		func() -> BaseButton:
			for b: BaseButton in children("BaseButton"):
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
			for l: LineEdit in children("LineEdit"):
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
			for d: FileDialog in children("FileDialog"):
				if d.visible:
					return d
			return null
	)
	dialog.current_path = ProjectSettings.globalize_path(path)
	dialog.file_selected.emit(dialog.current_path)
	dialog.hide()


func shown(name: String) -> bool:
	return await find(child(name).is_visible_in_tree)


func find(f: Callable) -> Variant:
	for i in 100:
		var res: Variant = f.call()
		if res:
			return res
		await runner.simulate_frames(1)
	push_error("timed out")
	return null


func tmp(file: String) -> String:
	return dir.get_current_dir().path_join(file)


func child(name: String) -> Node:
	return StateVars.find_child(name, true, false)


func children(name: String) -> Array[Node]:
	return StateVars.find_children("*", name, true, false)
