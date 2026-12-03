extends GdUnitTestSuite


func test_undo() -> void:
	var app := TestApp.launch(self)
	await app.import_bdf()
	await app.new_glyph("undoredo0")
	await app.click("undo")
	assert_object(app.glyph("undoredo0")).is_null()


func test_redo() -> void:
	var app := TestApp.launch(self)
	await app.import_bdf()
	await app.new_glyph("undoredo0")
	await app.click("undo")
	await app.click("redo")
	assert_object(app.glyph("undoredo0")).is_not_null()


func test_edit_clears_redo() -> void:
	var app := TestApp.launch(self)
	await app.import_bdf()
	await app.new_glyph("undoredo0")
	await app.click("undo")
	await app.new_glyph("undoredo1")
	await app.click("redo")
	assert_object(app.glyph("undoredo0")).is_null()
