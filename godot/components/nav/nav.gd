extends PanelContainer

@export var table: Table
@export var preview: Preview
@export var font_name: Label
@export var settings: Window
@export var dialog_save: FileDialog
@export var dialog_load: FileDialog

@export var win_bdf_prog: Window
@export var txt_bdf_prog: Label
@export var win_bdf_err: WinBDFErr
@export var win_bdf_warn: WinBDFWarn
@export var win_new_glyph: WinGlyph
@export var win_rename_glyph: WinGlyph
@export var win_finder: WinFinder

@export var btn_home: Button
@export var btn_save: Button
@export var btn_load: Button
@export var btn_preview: Button
@export var btn_settings: Button
@export var btn_new_glyph: Button
@export var btn_rename_glyph: Button
@export var btn_finder: Button
@export var btn_sexify: Button
@export var btn_sepsexify: Button
@export var btn_octify: Button
@export var btn_braille: Button
@export var btn_undo: Button
@export var btn_redo: Button

var _font: BFont


func _ready() -> void:
	_refresh()

	StateVars.settings.connect(_refresh)
	StateVars.new_glyph.connect(_new_glyph)

	win_finder.query.connect(_finder)
	btn_home.pressed.connect(StateVars.all_start)
	btn_save.pressed.connect(_save_font_pre)
	dialog_save.file_selected.connect(_save_font)
	btn_load.pressed.connect(_load_font_pre)
	dialog_load.file_selected.connect(_load_font)
	btn_preview.pressed.connect(
		func():
			preview.window.hide()
			preview.preview()
	)
	btn_settings.pressed.connect(settings.popup)
	btn_new_glyph.pressed.connect(_new_glyph)
	btn_rename_glyph.pressed.connect(_rename_glyph)
	btn_finder.pressed.connect(win_finder.find)
	btn_sexify.pressed.connect(_antgen.bind("p_block2x3"))
	btn_sepsexify.pressed.connect(_antgen.bind("p_block2x3sep"))
	btn_octify.pressed.connect(_antgen.bind("p_block2x4"))
	btn_braille.pressed.connect(_antgen.bind("p_block2x4braille"))
	btn_undo.pressed.connect(_undo)
	btn_redo.pressed.connect(_undo.bind(true))


func _refresh() -> void:
	font_name.text = StateVars.font.family


func _save_font_pre():
	var path := StateVars.path()
	if not path:
		dialog_save.popup()
		return
	_save_font(path)


func _save_font(path: String) -> void:
	if not path:
		return
	StateVars.set_path(path)

	var bdf := FileAccess.open(path, FileAccess.WRITE)
	var glyphs := FileAccess.open(path.trim_suffix(".bdf") + ".glyphs.toml", FileAccess.WRITE)
	bdf.store_string(StateVars.font.to_bdf())
	glyphs.store_string(StateVars.font.to_glyphs_toml())


func _load_font_pre():
	var path := StateVars.path()
	if not path:
		dialog_load.popup()
		return
	_load_font(path)


func _load_font(path: String) -> void:
	if not path:
		return
	StateVars.set_path(path)

	_font = BFont.new()
	await get_tree().process_frame
	win_bdf_prog.popup()
	await get_tree().process_frame
	var err := _font.read_file(path)
	win_bdf_prog.hide()

	if err:
		win_bdf_err.err.call_deferred(_font.e)
		return

	if _font.warns:
		win_bdf_warn.warn.call_deferred("\n".join(_font.warns))
		var ok: bool = await win_bdf_warn.out
		if not ok:
			return

	_font.id = StateVars.font.id
	StateVars.load_parsed(_font)
	StateVars.start_all()


func _new_glyph(post := func(): pass) -> void:
	var ok := await win_new_glyph.prompt()
	if not ok:
		return

	var gname := win_new_glyph.input.text
	StateVars.db.insert_row("font_" + StateVars.font.id, {name = gname})
	if post.is_valid():
		post.call(gname)
	table.reset_full()
	table.to_update = true
	StateVars.edit.emit(gname, -1)


func _rename_glyph() -> void:
	var old := table.sel.named()
	var ok := await win_rename_glyph.prompt(old)
	if not ok:
		return

	var gname := win_rename_glyph.input.text
	if not (
		StateVars
		. db
		. query_with_named_bindings(
			(
				"""-- sql
				begin;

				update font_{0} set name = :new where name = :old;

				update layers_{0}
				set
					parent = iif(parent = :old, :new, parent),
					child = iif(child = :old, :new, child)
				where
					:old in (parent, child);

				commit;
				"""
				. format([StateVars.font.id])
			),
			{new = gname, old = old}
		)
	):
		StateVars.db.query("rollback;")
		return

	if table.grid.pattern.bitmap.data_name == old:
		table.grid.pattern.bitmap.data_name = gname
	table.grid.refresh()
	table.reset_full()
	table.to_update = true


func _finder(q: String) -> void:
	table.node_header.text = "FINDER"
	table.node_subheader.text = q
	table.charsets.deselect_all()
	table.set_finder(q)


func _antgen(tbl: String) -> void:
	if not (
		(
			StateVars
			. db
			. query(
				(
					"""-- sql
					begin;

					create table temp.src as
					select r.row as key, f.name
					from uc.{1}_in as r
					left join font_{0} as f on f.code = r.code;

					create table temp.gens as
					with recursive
						down(name) as (
							select name from temp.src where name is not null
							union
							select l.child
							from layers_{0} as l
							join down on l.parent = down.name
						)
					select g.row, g.code, format('U+%04X', g.code) as name
					from uc.{1} as g
					where
						(g.row & (g.row - 1))
						and name not in down
						and not exists (
							select 1
							from temp.src as s
							where
								s.name is null
								and (s.key = 0 or ((g.row >> (s.key - 1)) & 1))
						);

					delete from layers_{0} where parent in (select name from temp.gens);

					insert into layers_{0}(parent, ord, child)
					select g.name, s.key, s.name
					from temp.gens as g
					join temp.src as s on s.key = 0 or ((g.row >> (s.key - 1)) & 1);

					insert or replace into font_{0}(name, code)
					select name, code from temp.gens
					returning name;
					"""
					. format([StateVars.font.id, tbl])
				)
			)
		)
		and StateVars.db.query_result
	):
		StateVars.db.query("rollback;")
		return

	var names := StateVars.db.query_result.map(func(q): return q.name)
	for gname in names:
		StateVars.font.flatten(gname)
	StateVars.font.flatten_parents(names)
	StateVars.db.query("drop table temp.src; drop table temp.gens; commit;")

	StateVars.table_refresh.emit()
	StateVars.edit_refresh.emit()


func _undo(redo := false) -> void:
	StateVars.undo(redo)
	StateVars.edit_refresh.emit()
	table.thumbs.clear()
	table.reset_full()
	table.to_update = true
