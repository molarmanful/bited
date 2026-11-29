extends GdUnitTestSuite

const App := preload("res://test/integration/app.gd")


func test_save_load(id: String, _test_parameters := [["bited"], ["variad"]]) -> void:
	var app := App.launch(self)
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
