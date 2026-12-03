extends GdUnitTestSuite


func test_save_bdf(id: String, _test_parameters := [["bited"], ["variad"]]) -> void:
	var src := "res://assets/%s.bdf" % id
	var app := TestApp.launch(self)
	await app.import_bdf(src)
	await app.save_bdf(app.tmp("a.bdf"))
	var saved := FileAccess.get_file_as_string(app.tmp("a.bdf"))
	assert_str(saved).is_equal(FileAccess.get_file_as_string(src))


func test_save_glyph_map(id: String, _test_parameters := [["bited"], ["variad"]]) -> void:
	var src := "res://assets/%s.bdf" % id
	var app := TestApp.launch(self)
	await app.import_bdf(src)
	await app.save_bdf(app.tmp("a.bdf"))
	assert_array(_glyph_map(app.tmp("a.bdf"))).is_equal(_glyph_map(src))


func test_import_err() -> void:
	var app := TestApp.launch(self)
	await app.click("import")
	await app.pick_file(_write_bdf(app, "\nFONT ", "\nCOMMENT "))
	assert_bool(await app.is_visible("BDFErr")).is_true()


func test_import_warn() -> void:
	var app := TestApp.launch(self)
	await app.click("import")
	await app.pick_file(_warn_bdf(app))
	assert_bool(await app.is_visible("BDFWarn")).is_true()


func test_import_warn_continue() -> void:
	var app := TestApp.launch(self)
	await app.click("import")
	await app.pick_file(_warn_bdf(app))
	await app.click("continue")
	await app.type("a")
	await app.click("import")
	assert_object(app.glyph("U+0041")).is_not_null()


func _write_bdf(app: TestApp, old: String, new: String) -> String:
	var bdf := FileAccess.get_file_as_string("res://assets/bited.bdf").replace(old, new)
	FileAccess.open(app.tmp("a.bdf"), FileAccess.WRITE).store_string(bdf)
	DirAccess.copy_absolute("res://assets/bited.glyphs.toml", app.tmp("a.glyphs.toml"))
	return app.tmp("a.bdf")


func _warn_bdf(app: TestApp) -> String:
	return _write_bdf(app, "\nSTARTPROPERTIES", "\nX\nSTARTPROPERTIES")


func _glyph_map(path: String) -> Array:
	var font := BFontR.new()
	font.read_file(path)
	var layers := font.layers
	layers.sort_custom(func(x, y): return [x.parent, x.ord] < [y.parent, y.ord])
	return [font.glyphs, layers]
