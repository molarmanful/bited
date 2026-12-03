class_name Preview
extends PanelContainer

@export var window: Window
@export var presets: OptionButton
@export var input: TextEdit
@export var btn_font: Button
@export var input_scale: SpinBox
@export var btn_dl: Button
@export var file_dl: FileDialog

var _font: FontFileGen
var _queue := ""

var _preset_tree: Dictionary[String, Array] = {
	"BASIC":
	[
		"hamburgefontsiv",
		"boxing wizards",
		"grumpy wizards",
		"weird a-z",
		"kerning",
		"grids",
		"briem",
		"stephenson blake",
		"kern king",
		"kern a-z",
		"min kern pairs",
		"nick",
		"numbers",
	],
	"LATIN":
	[
		"latin",
		"latin word vomit",
		"apostrophes",
		"diacritics a-z",
		"diacritics lang",
		"diacritics pseudo",
		"diacritics extras",
		"news headlines",
	],
	"GREEK":
	[
		"greek pangrams",
		"greek smg",
	],
	"CYRILLIC":
	[
		"cyrillic",
		"cyr hamburgefontsiv",
		"cyr a-z",
		"cyr kerning",
		"cyr grids",
		"serbian",
		"bulgarian",
		"ukrainian",
	],
	"PROGRAMMING":
	[
		"programming",
		"apl",
	],
	"UNICODE":
	[
		"kuhn demo",
	],
}


func _ready() -> void:
	window.hide()

	presets.add_separator("PRESETS")
	for k in _preset_tree.keys():
		presets.add_separator(k)
		for p in _preset_tree[k]:
			presets.add_item(p)
	presets.select(0)

	StateVars.font.glyph_saved.connect(
		func(gen: Dictionary):
			if not window.visible or not _font.queried.erase(gen.code):
				return
			if not _queue:
				refresh.call_deferred()
			_queue += char(gen.code)
	)
	StateVars.glyphs_changed.connect(_rebuild_visible)
	StateVars.settings_saved.connect(_rebuild_visible)
	window.close_requested.connect(
		func():
			window.hide()
			_font = null
	)
	presets.item_selected.connect(_preset)
	input.text_changed.connect(func(): presets.selected = 0)
	input.lines_edited_from.connect(_load_lines)
	btn_font.toggled.connect(_apply_font.unbind(1))
	input_scale.value_changed.connect(_apply_font.unbind(1))
	btn_dl.pressed.connect(file_dl.popup)
	file_dl.file_selected.connect(_download)


func _preset(i: int) -> void:
	var file := FileAccess.open(
		"res://assets/preview/%s.txt" % presets.get_item_text(i), FileAccess.READ
	)
	input.text = file.get_as_text()
	input.set_v_scroll(0)


func preview() -> void:
	if not _font:
		_rebuild()
	window.popup()
	input.grab_focus()


func refresh() -> void:
	if _font and _font.load_str(_queue):
		_apply_font()
	_queue = ""


func _rebuild_visible() -> void:
	if window.visible:
		_rebuild()


func _rebuild() -> void:
	_font = FontFileGen.new()
	_font.load_str(input.text + input.placeholder_text)
	_apply_font()


func _load_lines(from: int, to: int) -> void:
	if not _font:
		return
	var s := ""
	for i in range(mini(from, to), mini(maxi(from, to) + 1, input.get_line_count())):
		s += input.get_line(i)
	if _font.load_str(s):
		_apply_font()


func _apply_font() -> void:
	input.remove_theme_font_override("font")
	input.remove_theme_font_size_override("font_size")
	var np = not btn_font.button_pressed
	input_scale.visible = np
	btn_dl.visible = np
	if np:
		input.add_theme_font_size_override("font_size", _font.fixed_size * int(input_scale.value))
		input.add_theme_font_override("font", _font)


func _download(path: String) -> void:
	if not path or not _font:
		return
	var fs := _font.fixed_size
	var v := SubViewport.new()
	v.transparent_bg = true
	v.render_target_update_mode = SubViewport.UPDATE_ONCE
	var sz := _font.get_multiline_string_size(input.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
	v.size = Vector2i(sz.ceil()).maxi(1)
	var c := Control.new()
	c.draw.connect(
		func():
			c.draw_multiline_string(
				_font,
				Vector2(0, _font.get_ascent(fs)),
				input.text,
				HORIZONTAL_ALIGNMENT_LEFT,
				-1,
				fs
			)
	)
	v.add_child(c)
	add_child(v)
	await RenderingServer.frame_post_draw
	v.get_texture().get_image().save_png(path)
	v.queue_free()
