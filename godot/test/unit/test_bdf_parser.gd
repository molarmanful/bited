extends GdUnitTestSuite

const _BDF := """\
STARTFONT 2.1
FONT -a-b-Bold-i-Condensed-s-8-80-72-96-c-50-ISO10646-1
STARTPROPERTIES 11
FOUNDRY "x"
FONT_DESCENT 1
CAP_HEIGHT 2
X_HEIGHT 3
COPYRIGHT "x ""y"" z"
BITED_DWIDTH 4
BITED_TABLE_WIDTH -5
BITED_TABLE_CELL_SCALE 6
BITED_EDITOR_GRID_SIZE 7
NUM 8
STR "z"
ENDPROPERTIES
CHARS 2
STARTCHAR U+0041
ENCODING 65
DWIDTH 5 0
BBX 2 3 1 -1
BITMAP
80
40
C0
ENDCHAR
STARTCHAR U+0042
ENCODING 66
DWIDTH 0 0
BBX 0 0 0 0
BITMAP
ENDCHAR
ENDFONT
"""

const _TOML := """\
[glyphs."U+0042"]
layers = [{ child = "U+0041", off_x = 1, off_y = -1, blend = 2, xform = 3 }]
"""


func test_valid() -> void:
	var font := BFontR.new()
	assert_str(font.read_file(_write(_BDF, _TOML))).is_empty()
	assert_array(font.warns).is_empty()


func test_glyphs() -> void:
	var expected := [
		{
			"name": "U+0041",
			"code": 65,
			"dwidth": 5,
			"is_abs": true,
			"bb_x": 2,
			"bb_y": 3,
			"off_x": 1,
			"off_y": -1,
			"img": PackedByteArray([0x80, 0x40, 0xC0]),
		},
		{
			"name": "U+0042",
			"code": 66,
			"dwidth": 0,
			"is_abs": true,
			"bb_x": 0,
			"bb_y": 0,
			"off_x": 0,
			"off_y": 0,
			"img": PackedByteArray(),
		},
	]
	assert_array(_parse().glyphs).is_equal(expected)


func test_layers() -> void:
	var expected := [
		{
			"parent": "U+0042",
			"ord": 0,
			"child": "U+0041",
			"off_x": 1,
			"off_y": -1,
			"blend": 2,
			"xform": 3,
		},
	]
	assert_array(_parse().layers).is_equal(expected)


func test_xlfd() -> void:
	var font := _parse()
	var actual := [
		font.foundry,
		font.family,
		font.weight,
		font.slant,
		font.setwidth,
		font.add_style,
		font.bb.y,
		font.resolution,
		font.spacing,
	]
	var expected := ["a", "b", "Bold", "I", "Condensed", "s", 8, Vector2i(72, 96), "C"]
	assert_array(actual).is_equal(expected)


func test_props() -> void:
	var font := _parse()
	var actual := [
		font.desc,
		font.cap_h,
		font.x_h,
		font.copyright,
		font.bb.x,
		font.table_width,
		font.thumb_px_size,
		font.grid_size,
		font.props,
	]
	var expected := [1, 2, 3, 'x "y" z', 4, -5, 6, 7, {"NUM": 8, "STR": "z"}]
	assert_array(actual).is_equal(expected)


func test_relative_dwidth(
	toml: String,
	_test_parameters := [
		["[default]\nis_abs = false"],
		['[glyphs."U+0041"]\nis_abs = false'],
	]
) -> void:
	var glyph := _parse(_BDF, toml).glyphs[0]
	assert_array([glyph.dwidth, glyph.is_abs]).is_equal([1, false])


func test_err(
	old: String,
	new: String,
	_test_parameters := [
		["\nFONT ", "\nCOMMENT "],
		["-i-Condensed-", "-i-"],
		["\nFONT -", "\nFONT x-"],
	]
) -> void:
	assert_str(BFontR.new().read_file(_write(_BDF.replace(old, new), _TOML))).is_not_empty()


func test_warn(
	old: String,
	new: String,
	_test_parameters := [
		["-a-b-", "--b-"],
		["-a-b-", "-a--"],
		["-Bold-", "--"],
		["-i-Condensed-", "-x-Condensed-"],
		["-Condensed-", "--"],
		["-s-8-", "-s-x-"],
		["-72-96-", "-x-96-"],
		["-72-96-", "-72-x-"],
		["-c-", "-x-"],
		["\nFONT_DESCENT 1", "\nFONT_DESCENT 1\nFONT_DESCENT 1"],
		["\nFONT_DESCENT 1", "\nFONT_DESCENT x"],
		['\nSTR "z"', '\nSTR "z'],
		["\nFONT_DESCENT 1", "\nFONT_DESCENT -1"],
		["\nCAP_HEIGHT 2", "\nCAP_HEIGHT -1"],
		["\nX_HEIGHT 3", "\nX_HEIGHT -1"],
		["\nBITED_DWIDTH 4", "\nBITED_DWIDTH -1"],
		["\nBITED_TABLE_WIDTH -5", '\nBITED_TABLE_WIDTH "x"'],
		["\nBITED_TABLE_CELL_SCALE 6", "\nBITED_TABLE_CELL_SCALE -1"],
		["\nBITED_EDITOR_GRID_SIZE 7", "\nBITED_EDITOR_GRID_SIZE -1"],
		["\nSTARTPROPERTIES", "\nFONT -a\nSTARTPROPERTIES"],
		["\nSTARTPROPERTIES", "\nDWIDTH -1 0\nSTARTPROPERTIES"],
		["\nSTARTPROPERTIES", "\nX\nSTARTPROPERTIES"],
		["\nCHARS", "\nENDFONT\nCHARS"],
		["\nSTARTCHAR U+0042", "\nX\nSTARTCHAR U+0042"],
		["\nSTARTCHAR U+0042", "\nSTARTCHAR U+0041"],
		["\nENCODING 66", "\nENCODING 65"],
		["\nDWIDTH 5 0", "\nDWIDTH 5 0\nDWIDTH 5 0"],
		["\nSTARTCHAR U+0041\nENCODING 65", "\nSTARTCHAR A\nENCODING x"],
		["\nBBX 2 3 1 -1", "\nBBX -2 3 1 -1"],
		["\nBBX 2 3 1 -1", "\nBBX 2 -3 1 -1"],
		["\nBBX 2 3 1 -1", "\nBBX 2 3 1"],
		["\nDWIDTH 5 0", "\nDWIDTH -1 0"],
		["\nDWIDTH 5 0", ""],
		["\n80\n", "\nx\n"],
		["\nENCODING 65", "\nENCODING -1"],
		["\nDWIDTH 5 0", "\nX\nDWIDTH 5 0"],
		["\nENDFONT\n", "\n"],
	]
) -> void:
	assert_array(_parse(_BDF.replace(old, new), "").warns).is_not_empty()


func test_toml_warn(
	old: String,
	new: String,
	_test_parameters := [
		['"U+0041"', '"U+0043"'],
		['"U+0041"', '"U+0042"'],
		["blend = 2", "blend = 4"],
		["xform = 3", "xform = 8"],
		['[glyphs."U+0042"]', '[glyphs."U+0042"'],
	]
) -> void:
	assert_array(_parse(_BDF, _TOML.replace(old, new)).warns).is_not_empty()


func _parse(bdf := _BDF, toml := _TOML) -> BFontR:
	var font := BFontR.new()
	font.read_file(_write(bdf, toml))
	return font


func _write(bdf: String, toml: String) -> String:
	var t := create_temp_file("bdf", "a.glyphs.toml")
	t.store_string(toml)
	t.close()
	var f := create_temp_file("bdf", "a.bdf")
	f.store_string(bdf)
	f.close()
	return f.get_path()
