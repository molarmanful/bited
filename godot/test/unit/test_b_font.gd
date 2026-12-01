extends GdUnitTestSuite


func test_compose_bbox() -> void:
	var lo := {
		off_x = 1,
		off_y = -1,
		dx = 0,
		dy = 0,
		xform = 0,
		blend = 0,
		bb_x = 1,
		bb_y = 1,
		img = PackedByteArray([0x80])
	}
	var hi := lo.merged({off_x = 3, off_y = 2}, true)
	var d := BFont.compose({}, [lo, hi])
	assert_that(Rect2i(d.off_x, d.off_y, d.bb_x, d.bb_y)).is_equal(Rect2i(1, -1, 3, 4))
	assert_array(d.img).is_equal(PackedByteArray([0x20, 0, 0, 0x80]))


func test_xform_rect(
	xform: int,
	expected: Rect2i,
	_test_parameters := [
		[1, Rect2i(-4, 2, 3, 4)],
		[2, Rect2i(1, -6, 3, 4)],
		[4, Rect2i(-6, -4, 4, 3)],
		[5, Rect2i(2, -4, 4, 3)],
	]
) -> void:
	assert_that(BFont.xform_rect(Rect2i(1, 2, 3, 4), xform)).is_equal(expected)


func test_xmul(
	a: int,
	b: int,
	expected: int,
	_test_parameters := [
		[1, 2, 3],
		[5, 6, 0],
		[1, 4, 6],
		[4, 1, 5],
	]
) -> void:
	assert_int(BFont.xmul(a, b)).is_equal(expected)
