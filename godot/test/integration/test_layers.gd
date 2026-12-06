extends GdUnitTestSuite


func test_pick_no_cycle() -> void:
	var app := TestApp.launch(self)
	await app.import_bdf()
	await app.open_glyph("U+0041")
	await app.pick_layers(["U+0043"])
	await app.open_glyph("U+0043")
	await app.pick_layers(["U+0041"])
	assert_array(app.layers()).is_empty()


func test_move() -> void:
	var app := TestApp.launch(self)
	await app.import_bdf()
	await app.open_glyph("U+0041")
	await app.pick_layers(["U+0043", "U+0044", "U+0045"])
	await app.drag_layer("U+0045", "U+0043")
	assert_array(app.layers()).is_equal(["U+0044", "U+0043", "U+0045"])


func test_delete_flattens_parents() -> void:
	var app := TestApp.launch(self)
	await app.import_bdf()
	await app.open_glyph("U+0044")
	await app.pick_layers(["U+0043"])
	await app.open_glyph("U+0041")
	await app.pick_layers(["U+0044", "U+0043"])
	await app.open_glyph("U+0043")
	await app.pick_layers(["U+0045"])
	await app.click("delete selected layers")
	var thumb: Image = app.glyph("U+0041").node_tex.texture.get_image()
	assert_that(thumb.get_used_rect()).is_equal(Rect2i())


func test_undo_delete() -> void:
	var app := TestApp.launch(self)
	await app.import_bdf()
	await app.open_glyph("U+0041")
	await app.pick_layers(["U+0043"])
	await app.click("flip vert")
	await app.click("up 1px")
	await app.click("color mode: first-cell")
	var expected := _row(app)
	await app.click("delete selected layers")
	await app.click("undo")
	assert_array(_row(app)).is_equal(expected)


func test_preset() -> void:
	var app := TestApp.launch(self)
	await app.import_bdf()
	await app.show_charset("Combining Diacritical Marks")
	await app.open_glyph("U+0301")
	await app.apply_preset("#1")
	assert_array(app.layers()).is_equal(["U+00B4"])


func test_swap_preset() -> void:
	var app := TestApp.launch(self)
	await app.import_bdf()
	await app.open_glyph("U+00E1")
	await app.apply_preset("#2")
	assert_array(app.layers()).is_equal(["U+00B4", "U+0061"])


func test_nested_preset() -> void:
	var app := TestApp.launch(self)
	await app.import_bdf()
	await app.show_charset("Latin Extended-B")
	await app.open_glyph("U+01D6")
	await app.apply_preset("#2")
	assert_array(app.layers()).is_equal(["U+0304", "U+0308", "U+0075"])


func _row(app: TestApp) -> Array:
	var item: TreeItem = app.child("Layers").tree.get_root().get_child(0)
	return [item.get_text(0), item.get_icon(0).get_image().get_data(), item.get_button(0, 0)]
