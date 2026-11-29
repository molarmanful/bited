extends GdUnitTestSuite

const BDF := """\
STARTFONT 2.1
FONT -a-b-Regular-R-Normal--8-80-75-75-M-50-ISO10646-1
STARTPROPERTIES 1
FONT_DESCENT 1
ENDPROPERTIES
CHARS 2
STARTCHAR U+0041
ENCODING 65
DWIDTH 5 0
BBX 2 2 0 0
BITMAP
80
40
ENDCHAR
STARTCHAR U+0042
ENCODING 66
DWIDTH 0 0
BBX 0 0 0 0
BITMAP
ENDCHAR
ENDFONT
"""

const TOML := """\
[glyphs."U+0042"]
layers = [{ child = "U+0041" }]
"""


func test_valid() -> void:
	var font := BFontR.new()
	assert_str(font.read_file(write(BDF, TOML))).is_empty()
	assert_array(font.warns).is_empty()


func test_err(
	old: String,
	new: String,
	_test_parameters := [
		["\nFONT ", "\nCOMMENT "],
		["-R-Normal-", "-R-"],
		["\nFONT -", "\nFONT x-"],
	]
) -> void:
	assert_str(BFontR.new().read_file(write(BDF.replace(old, new)))).is_not_empty()


func test_warn(
	old: String,
	new: String,
	_test_parameters := [
		["-a-b-", "--b-"],
		["-a-b-", "-a--"],
		["-Regular-", "--"],
		["-R-Normal-", "-X-Normal-"],
		["-Normal-", "--"],
		["--8-", "--x-"],
		["-75-75-", "-x-75-"],
		["-75-75-", "-75-x-"],
		["-M-", "-X-"],
		["\nFONT_DESCENT 1", "\nFONT_DESCENT 1\nFONT_DESCENT 1"],
		["\nFONT_DESCENT 1", "\nFONT_DESCENT x"],
		["\nFONT_DESCENT 1", '\nCOPYRIGHT "x'],
		["\nFONT_DESCENT 1", "\nFONT_DESCENT -1"],
		["\nFONT_DESCENT 1", "\nCAP_HEIGHT -1"],
		["\nFONT_DESCENT 1", "\nX_HEIGHT -1"],
		["\nFONT_DESCENT 1", "\nBITED_DWIDTH -1"],
		["\nFONT_DESCENT 1", '\nBITED_TABLE_WIDTH "x"'],
		["\nFONT_DESCENT 1", "\nBITED_TABLE_CELL_SCALE -1"],
		["\nFONT_DESCENT 1", "\nBITED_EDITOR_GRID_SIZE -1"],
		["\nSTARTPROPERTIES", "\nFONT -a\nSTARTPROPERTIES"],
		["\nSTARTPROPERTIES", "\nDWIDTH -1 0\nSTARTPROPERTIES"],
		["\nSTARTPROPERTIES", "\nX\nSTARTPROPERTIES"],
		["\nCHARS", "\nENDFONT\nCHARS"],
		["\nSTARTCHAR", "\nX\nSTARTCHAR"],
		["\nENDFONT", "\nSTARTCHAR U+0041\nENDCHAR\nENDFONT"],
		["\nENDFONT", "\nSTARTCHAR U+0043\nENCODING 65\nBITMAP\nENDCHAR\nENDFONT"],
		["\nBITMAP", "\nBBX 2 2 0 0\nBITMAP"],
		["\nSTARTCHAR U+0041\nENCODING 65", "\nSTARTCHAR A\nENCODING x"],
		["\nBBX 2 2 0 0", "\nBBX -2 2 0 0"],
		["\nBBX 2 2 0 0", "\nBBX 2 -2 0 0"],
		["\nBBX 2 2 0 0", "\nBBX 2 2 0"],
		["\nDWIDTH 5 0", "\nDWIDTH -1 0"],
		["\nDWIDTH 5 0", ""],
		["\n80\n", "\nx\n"],
		["\nSTARTCHAR U+0041\nENCODING 65", "\nSTARTCHAR 1\nENCODING -1"],
		["\nBITMAP", "\nX\nBITMAP"],
		["\nENDFONT\n", "\n"],
	]
) -> void:
	var font := BFontR.new()
	font.read_file(write(BDF.replace(old, new)))
	assert_array(font.warns).is_not_empty()


func test_toml_warn(
	old: String,
	new: String,
	_test_parameters := [
		['"U+0041"', '"U+0043"'],
		[
			'[glyphs."U+0042"]',
			'[glyphs."U+0041"]\nlayers = [{ child = "U+0042" }]\n[glyphs."U+0042"]'
		],
		['"U+0041" }', '"U+0041", blend = 4 }'],
		['"U+0041" }', '"U+0041", xform = 8 }'],
		['[glyphs."U+0042"]', '[glyphs."U+0042"'],
	]
) -> void:
	var font := BFontR.new()
	font.read_file(write(BDF, TOML.replace(old, new)))
	assert_array(font.warns).is_not_empty()


func write(bdf: String, toml := "") -> String:
	var t := create_temp_file("bdf", "a.glyphs.toml")
	t.store_string(toml)
	t.close()
	var f := create_temp_file("bdf", "a.bdf")
	f.store_string(bdf)
	f.close()
	return f.get_path()
