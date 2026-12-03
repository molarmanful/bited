extends GdUnitTestSuite


func test_pick_no_cycle() -> void:
	var app := TestApp.launch(self)
	await app.import_bdf()
	var layers: Layers = app.child("Layers")
	StateVars.glyph_selected.emit("U+0041", 0x41)
	layers.pick("U+0043")
	StateVars.glyph_selected.emit("U+0043", 0x43)
	layers.pick("U+0041")
	StateVars.db.query("select * from layers_a where parent = 'U+0043';")
	assert_array(StateVars.db.query_result).is_empty()


func test_move() -> void:
	var app := TestApp.launch(self)
	await app.import_bdf()
	var layers: Layers = app.child("Layers")
	StateVars.glyph_selected.emit("U+0041", 0x41)
	layers.pick("U+0043")
	layers.pick("U+0044")
	layers.pick("U+0045")
	layers.move(Vector2(0, 10000), [2])
	StateVars.db.query("select child from layers_a where parent = 'U+0041' order by ord;")
	var qs := StateVars.db.query_result.map(func(q: Dictionary): return q.child)
	assert_array(qs).is_equal(["U+0045", "U+0043", "U+0044"])


func test_flatten_order() -> void:
	var app := TestApp.launch(self)
	await app.import_bdf()
	var layers: Layers = app.child("Layers")
	StateVars.glyph_selected.emit("U+0044", 0x44)
	layers.pick("U+0043")
	StateVars.glyph_selected.emit("U+0041", 0x41)
	layers.pick("U+0044")
	layers.pick("U+0043")
	StateVars.glyph_selected.emit("U+0043", 0x43)
	layers.pick("U+0045")
	layers.del()
	StateVars.db.query("select img from font_a where name = 'U+0041';")
	assert_that(StateVars.db.query_result[0].img).is_null()


func test_undo() -> void:
	var app := TestApp.launch(self)
	await app.import_bdf()
	var layers: Layers = app.child("Layers")
	StateVars.glyph_selected.emit("U+0041", 0x41)
	layers.pick("U+0043")
	layers.flip_y()
	layers.translate(Vector2i(1, 2))
	layers.set_blend(3)
	StateVars.db.query("select * from layers_a where parent = 'U+0041';")
	var expected := StateVars.db.query_result
	await app.runner.simulate_frames(2)
	layers.del()
	await app.click("undo")
	StateVars.db.query("select * from layers_a where parent = 'U+0041';")
	assert_array(StateVars.db.query_result).is_equal(expected)


func test_preset() -> void:
	var app := TestApp.launch(self)
	await app.import_bdf()
	StateVars.glyph_selected.emit("U+0301", 0x301)
	var tree: Tree = app.child("LayerPresets").tree
	tree.get_root().get_child(0).select(0)
	tree.item_activated.emit()
	StateVars.db.query("select child from layers_a where parent = 'U+0301';")
	assert_array(StateVars.db.query_result).is_equal([{child = "U+00B4"}])


func test_swap_preset() -> void:
	var app := TestApp.launch(self)
	await app.import_bdf()
	StateVars.glyph_selected.emit("U+00E1", 0xE1)
	var tree: Tree = app.child("LayerPresets").tree
	tree.get_root().get_child(1).select(0)
	tree.item_activated.emit()
	StateVars.db.query("select child from layers_a where parent = 'U+00E1' order by ord;")
	assert_array(StateVars.db.query_result).is_equal([{child = "U+0061"}, {child = "U+00B4"}])
