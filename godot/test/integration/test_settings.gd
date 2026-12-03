extends GdUnitTestSuite


func test_editor_grid_size() -> void:
	var app := TestApp.launch(self)
	await app.import_bdf()
	await app.new_glyph("x")
	await app.save_setting("editor_grid_size", 40)
	var grid: Grid = app.child("Grid")
	assert_that(grid.node_root.texture.get_size()).is_equal(Vector2(40, 40))


func test_editor_cell_size() -> void:
	var app := TestApp.launch(self)
	await app.import_bdf()
	await app.new_glyph("x")
	await app.save_setting("editor_cell_size", 20)
	var grid: Grid = app.child("Grid")
	var root := grid.node_root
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
	await app.show_unicode()
	await app.save_setting("table_cell_scale", 3)
	assert_that(_placeholder(app).texture.get_size()).is_equal(Vector2(60, 60))


func test_new_font_sizes() -> void:
	var app := TestApp.launch(self)
	await app.import_bdf()
	await app.save_setting("table_cell_scale", 3)
	await app.click("home")
	await app.new_font("b", 3)
	await app.show_unicode()
	assert_that(_placeholder(app).texture.get_size()).is_equal(Vector2(40, 40))


func test_sizes_persist() -> void:
	var app := TestApp.launch(self)
	await app.import_bdf()
	await app.save_setting("editor_cell_size", 20)
	await app.click("home")
	await app.new_font("b")
	await app.click("home")
	await app.open_font("a")
	await app.click("settings")
	var spin: SpinBox = app.child("editor_cell_size")
	assert_float(spin.value).is_equal(20.0)


func _placeholder(app: TestApp) -> TextureRect:
	for g: Glyph in app.children("Glyph"):
		if g.data_name == "U+0000":
			return g.node_tex
	return null
