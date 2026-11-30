extends GdUnitTestSuite


func test_save_load(id: String, _test_parameters := [["bited"], ["variad"]]) -> void:
	var app := TestApp.launch(self)
	await app.click("import")
	await app.pick_file("res://assets/%s.bdf" % id)
	await app.type("a")
	await app.click("import")
	await app.click("save to bdf")
	await app.pick_file(app.tmp("a.bdf"))
	await app.click("home")
	await app.click("import")
	await app.pick_file(app.tmp("a.bdf"))
	await app.type("b")
	await app.click("import")
	assert_array(font("b")).is_equal(font("a"))


func test_import_err() -> void:
	var app := TestApp.launch(self)
	await app.click("import")
	await app.pick_file(_write_bdf(app, "\nFONT ", "\nCOMMENT "))
	assert_bool(await app.shown("BDFErr")).is_true()


func test_import_warn() -> void:
	var app := TestApp.launch(self)
	await app.click("import")
	await app.pick_file(_write_bdf(app, "\nSTARTPROPERTIES", "\nX\nSTARTPROPERTIES"))
	assert_bool(await app.shown("BDFWarn")).is_true()
	await app.click("continue")
	await app.type("a")
	await app.click("import")
	assert_array(font("a")[0]).is_not_empty()


func _write_bdf(app: TestApp, old: String, new: String) -> String:
	var bdf := FileAccess.get_file_as_string("res://assets/bited.bdf").replace(old, new)
	FileAccess.open(app.tmp("a.bdf"), FileAccess.WRITE).store_string(bdf)
	DirAccess.copy_absolute("res://assets/bited.glyphs.toml", app.tmp("a.glyphs.toml"))
	return app.tmp("a.bdf")


func font(id: String) -> Array:
	var res := []
	for q in [
		"select data from fonts where id = '%s';",
		"select * from font_%s order by name;",
		"select * from layers_%s order by parent, ord;",
	]:
		StateVars.db.query(q % id)
		res.append(StateVars.db.query_result)
	return res
