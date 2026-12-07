extends GdUnitTestSuite


func before() -> void:
	StateVars.pre_db()
	StateVars.font = BFont.new()
	StateVars.font.id = "fql"
	StateVars.font.bb = Vector2i(5, 8)
	StateVars.db.path = ":memory:"
	StateVars.db.open_db()

	(
		StateVars
		. db
		. query(
			"""-- sql
			attach 'file:res://assets/uc.db?vfs=godot&mode=ro' as uc;

			create table font_fql(
				name text primary key,
				code int not null,
				dwidth int not null,
				is_abs int not null
			);

			create table layers_fql(parent text not null, child text not null);

			create table temp.tbl(
				row int primary key,
				name text not null unique,
				code int not null
			);

			insert into font_fql
			values
				('U+0041', 65, 1, 0),
				('.xyz', -1, 6, 1),
				('a_b', -1, 6, 0),
				('axb', -1, -1, 0);

			insert into layers_fql
			values
				('U+0041', '.xyz'),
				('.xyz', 'a_b'),
				('a_b', 'axb'),
				('U+0042', 'U+0043'),
				('U+0043', 'U+0042');
			"""
		)
	)


func after() -> void:
	StateVars.db.close_db()
	StateVars.font = BFont.new()


func test_tokenize(
	q: String,
	expected: Array,
	_test_parameters := [
		["a|b", ["a", "|", "b"]],
		['"a \\"b\\""', ['"a \\"b\\""']],
		['"a\\_b"', ['"a\\\\_b"']],
		['"a', ['"a"']],
		["(a", ["(", "a", ")"]],
		["a)", ["(", "a", ")"]],
		["a)(b", ["(", "a", ")", "(", "b", ")"]],
	]
) -> void:
	assert_array(FinderTokenizer.tokenize(q)).is_equal(expected)


func test_query(
	q: String,
	expected: Array,
	_test_parameters := [
		["pilcrow", ["U+00B6", "U+204B", "U+F06D8"]],
		[":u 41-42", ["U+0041", "U+0042"]],
		[":u 41 zz", ["U+0041"]],
		[":u 41 :page zzz", ["U+0041"]],
		[':; "paragraph separator"', ["U+2029"]],
		[":cat zl", ["U+2028"]],
		[":cat zl zp", ["U+2028", "U+2029"]],
		[":page iec", ["U+23FB", "U+23FC", "U+23FD", "U+23FE", "U+2B58"]],
		[':block "lisu supplement"', ["U+11FB0"]],
		[":glyph", [".xyz", "a_b", "axb", "U+0041"]],
		[":glyph latin", ["U+0041"]],
		[":name .xyz", [".xyz"]],
		[":name a\\_b", ["a_b"]],
		[":parent U+0041", [".xyz"]],
		[":parent; xyz", []],
		[":ancestor U+0041", [".xyz", "a_b", "axb"]],
		[":ancestor; xyz", []],
		[":ancestor U+0042", ["U+0042", "U+0043"]],
		[":child axb", ["a_b"]],
		[":child; xb", []],
		[":descendant axb", [".xyz", "a_b", "U+0041"]],
		[":descendant; xb", []],
		[":descendant U+0043", ["U+0042", "U+0043"]],
		[":dwidth 6", [".xyz", "U+0041"]],
		[":dwidth 0 11", ["a_b"]],
		[":dwidth 6-11", [".xyz", "a_b", "U+0041"]],
		[":dwidth_rel -1-1", ["axb", "U+0041"]],
		[":dwidth_rel -2--1", ["axb"]],
		[":dwidth_rel 6", ["a_b"]],
		[":dwidth_abs 6", [".xyz"]],
		["paragraph & separator", ["U+10FB", "U+1368", "U+2029"]],
		[":cat zl | :cat zp", ["U+2028", "U+2029"]],
		["(:cat zl) | :cat zp", ["U+2028", "U+2029"]],
		[":cat zl |", ["U+2028"]],
		[":u 2028-2029 !:cat zl", ["U+2029"]],
		["(:cat zl | :cat zp) :u 2029-202a", ["U+2029"]],
		[":glyph a | :cat zl", ["a_b", "axb", "U+0041", "U+2028"]],
	]
) -> void:
	FinderCompiler.exec(q)
	StateVars.db.query("select name from temp.tbl order by row;")
	var ns := StateVars.db.query_result.map(func(r: Dictionary) -> String: return r.name)
	assert_array(ns).is_equal(expected)
