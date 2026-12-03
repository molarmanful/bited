extends GdUnitTestSuite


func test_editor_grid_size() -> void:
	var app := TestApp.launch(self)
	await app.import_bdf()
	await app.open_glyph("U+0041")
	await app.save_setting("editor_grid_size", 40)
	assert_that(app.child("Grid").node_root.texture.get_size()).is_equal(Vector2(40, 40))


func test_editor_cell_size() -> void:
	var app := TestApp.launch(self)
	await app.import_bdf()
	await app.open_glyph("U+0041")
	await app.save_setting("editor_cell_size", 20)
	var root: TextureRect = app.child("Grid").node_root
	assert_that(root.custom_minimum_size).is_equal(root.texture.get_size() * 20)


func test_table_columns() -> void:
	var app := TestApp.launch(self)
	await app.import_bdf()
	await app.save_setting("table_columns", 4)
	var row := app.children("Glyph").filter(func(g: Glyph): return g.visible and not g.position.y)
	assert_int(row.size()).is_equal(4)


func test_table_cell_scale() -> void:
	var app := TestApp.launch(self)
	await app.import_bdf()
	await app.show_charset("Unicode (Full)")
	await app.save_setting("table_cell_scale", 3)
	assert_that(app.glyph("U+0000").node_tex.texture.get_size()).is_equal(Vector2(60, 60))


func test_new_font_sizes() -> void:
	var app := TestApp.launch(self)
	await app.import_bdf()
	await app.save_setting("table_cell_scale", 3)
	await app.click("home")
	await app.new_font("b", 3)
	await app.show_charset("Unicode (Full)")
	assert_that(app.glyph("U+0000").node_tex.texture.get_size()).is_equal(Vector2(40, 40))


func test_sizes_persist() -> void:
	var app := TestApp.launch(self)
	await app.import_bdf()
	await app.save_setting("editor_cell_size", 20)
	await app.click("home")
	await app.new_font("b")
	await app.click("home")
	await app.open_font("a")
	await app.click("settings")
	assert_float(app.child("editor_cell_size").value).is_equal(20.0)
