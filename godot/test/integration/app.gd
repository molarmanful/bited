# gdlint: disable=max-public-methods
class_name TestApp
extends RefCounted

var _runner: GdUnitSceneRunner
var _dir := DirAccess.create_temp("bited")


static func launch(suite: GdUnitTestSuite) -> TestApp:
	var app := new()
	var main: Node = suite.auto_free(load("res://components/main.tscn").instantiate())
	main.data_dir = app._dir.get_current_dir()
	Engine.get_main_loop().root.size = Vector2i(1920, 1080)
	Engine.get_main_loop().node_added.connect(
		func(node: Node) -> void:
			if node is FileDialog:
				node.use_native_dialog = false
	)
	app._runner = suite.scene_runner(main)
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
	_item(child("DB").tree, id).select(0)
	await click("load")


func new_glyph(gname: String) -> void:
	await click("create new named glyph")
	await type(gname)
	await click("create")


func save_setting(setting: String, value: int) -> void:
	await click("settings")
	child(setting).value = value
	await click("save & close")


func save_bdf(path: String) -> void:
	await click("save to bdf")
	await pick_file(path)


func show_charset(text: String) -> void:
	_item(child("Charsets"), text).select(0)
	await _runner.simulate_frames(2)


func open_glyph(gname: String) -> void:
	var g := glyph(gname)
	await _click_at(g)
	await _click_at(g)


func pick_layers(gnames: Array[String]) -> void:
	await click("pick glyphs from table")
	for gname in gnames:
		await _click_at(glyph(gname))
	await click("pick glyphs from table")


func drag_layer(gname0: String, gname1: String) -> void:
	var tree: Tree = child("Layers").tree
	var rows := tree.get_root().get_children()
	var a := _item_rect(tree, rows[layers().find(gname0)]).get_center()
	var b := _item_rect(tree, rows[layers().find(gname1)])
	_runner.set_mouse_position(a)
	_runner.simulate_mouse_button_press(MOUSE_BUTTON_LEFT)
	_runner.simulate_mouse_move(b.end - Vector2(b.size.x / 2, 2))
	_runner.simulate_mouse_button_release(MOUSE_BUTTON_LEFT)
	await _runner.await_input_processed()


func apply_preset(label: String) -> void:
	await click("layer presets")
	var tree: Tree = child("LayerPresets").tree
	var pos := _item_rect(tree, _item(tree, label)).get_center()
	await _press(pos)
	await _press(pos, true)


func click(label: String) -> void:
	var button: BaseButton = await _find(
		func() -> BaseButton:
			for b: BaseButton in children("BaseButton"):
				if b.is_visible_in_tree() and label in [b.text, b.tooltip_text.get_slice("\n", 0)]:
					return b
			return null
	)
	await _click_at(button)


func type(text: String) -> void:
	await _find(
		func() -> bool: return children("LineEdit").any(func(l: LineEdit): return l.has_focus())
	)
	for c in text:
		var e := InputEventKey.new()
		e.unicode = c.unicode_at(0)
		e.pressed = true
		Input.parse_input_event(e)


func pick_file(path: String) -> void:
	var dialog: FileDialog = await _find(
		func() -> FileDialog:
			for d: FileDialog in children("FileDialog"):
				if d.visible:
					return d
			return null
	)
	dialog.current_path = ProjectSettings.globalize_path(path)
	dialog.file_selected.emit(dialog.current_path)
	dialog.hide()


func _click_at(control: Control) -> void:
	await _press(control.get_screen_transform() * (control.size / 2))


func _press(pos: Vector2, double := false) -> void:
	_runner.set_mouse_position(pos)
	_runner.simulate_mouse_button_pressed(MOUSE_BUTTON_LEFT, double)
	await _runner.await_input_processed()


func tmp(file: String) -> String:
	return _dir.get_current_dir().path_join(file)


func is_visible(name: String) -> bool:
	return await _find(child(name).is_visible_in_tree)


func layers() -> Array:
	return child("Layers").tree.get_root().get_children().map(
		func(item: TreeItem): return item.get_text(0).get_slice(" ", 0)
	)


func glyph(gname: String) -> Glyph:
	for g: Glyph in children("Glyph"):
		if g.visible and g.data_name == gname:
			return g
	return null


func child(name: String) -> Node:
	return StateVars.find_child(name, true, false)


func children(name: String) -> Array[Node]:
	return StateVars.find_children("*", name, true, false)


func _find(f: Callable) -> Variant:
	for i in 100:
		var res: Variant = f.call()
		if res:
			return res
		await _runner.simulate_frames(1)
	push_error("timed out")
	return null


func _item(tree: Tree, text: String) -> TreeItem:
	var item := tree.get_root()
	while item and item.get_text(0) != text:
		item = item.get_next_in_tree()
	return item


func _item_rect(tree: Tree, item: TreeItem) -> Rect2:
	return tree.get_screen_transform() * tree.get_item_area_rect(item)
