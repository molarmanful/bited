extends GdUnitTestSuite


func test_undo() -> void:
	var app := TestApp.launch(self)
	await app.import_bdf()
	var gs := _glyphs()
	await app.new_glyph("undoredo0")
	await app.click("undo")
	assert_array(_glyphs()).is_equal(gs)


func test_redo() -> void:
	var app := TestApp.launch(self)
	await app.import_bdf()
	await app.new_glyph("undoredo0")
	var gs := _glyphs()
	await app.click("undo")
	await app.click("redo")
	assert_array(_glyphs()).is_equal(gs)


func test_edit_clears_redo() -> void:
	var app := TestApp.launch(self)
	await app.import_bdf()
	await app.new_glyph("undoredo0")
	await app.click("undo")
	await app.new_glyph("undoredo1")
	var gs := _glyphs()
	await app.click("redo")
	assert_array(_glyphs()).is_equal(gs)


func _glyphs() -> Array:
	StateVars.db.query("select * from font_a order by name;")
	return StateVars.db.query_result
