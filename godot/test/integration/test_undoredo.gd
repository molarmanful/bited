extends GdUnitTestSuite

const App := preload("res://test/integration/app.gd")


func test_undo() -> void:
	var app := await launch()
	var gs := glyphs()
	await new_glyph(app, "undoredo0")
	await app.click("undo")
	assert_array(glyphs()).is_equal(gs)


func test_redo() -> void:
	var app := await launch()
	await new_glyph(app, "undoredo0")
	var gs := glyphs()
	await app.click("undo")
	await app.click("redo")
	assert_array(glyphs()).is_equal(gs)


func test_edit_clears_redo() -> void:
	var app := await launch()
	await new_glyph(app, "undoredo0")
	await app.click("undo")
	await new_glyph(app, "undoredo1")
	var gs := glyphs()
	await app.click("redo")
	assert_array(glyphs()).is_equal(gs)


func launch() -> RefCounted:
	var app := App.launch(self)
	await app.click("import")
	await app.pick_file("res://assets/bited.bdf")
	await app.type("a")
	await app.click("import")
	return app


func new_glyph(app: RefCounted, gname: String) -> void:
	await app.click("create new named glyph")
	await app.type(gname)
	await app.click("create")


func glyphs() -> Array:
	StateVars.db.query("select * from font_a order by name;")
	return StateVars.db.query_result
