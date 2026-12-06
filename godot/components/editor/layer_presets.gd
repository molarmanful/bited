class_name LayerPresets
extends Window

@export var layers: Layers
@export var btn: Button
@export var tree: Tree

var _grid: Grid:
	get:
		return layers.grid
var _parent_code: int:
	get:
		return layers.grid.pattern.bitmap.data_code


func _ready() -> void:
	_grid.refreshed.connect(_refresh)

	visibility_changed.connect(func(): btn.set_pressed_no_signal(visible))
	close_requested.connect(hide)

	btn.toggled.connect(
		func(on: bool):
			if on:
				popup()
			else:
				hide()
	)
	tree.item_activated.connect(_choose)


func _refresh() -> void:
	tree.clear()
	tree.create_item()

	(
		StateVars
		. db
		. query_with_named_bindings(
			(
				"""-- sql
				with recursive
					up(name) as (
						select :parent
						union
						select l.parent
						from layers_{0} as l
						join up on l.child = up.name
					),
					parts as (
						select
							c.*,
							n.ord is null as last,
							not exists (
								select 1
								from uc.comps
								where
									(parent, variant) = (c.parent, c.variant)
									and (xform or blend)
							) as plain
						from uc.comps as c
						left join uc.comps as n
							on (n.parent, n.variant, n.ord) = (c.parent, c.variant, c.ord + 1)
					),
					tree(id, parent, depth, first, next, child, xform, blend) as (
						select '', null, 0, 0, null, :code, 0, 0
						union all
						select
							t.id || format('/%d.%d', p.variant, p.ord),
							t.id,
							t.depth + 1,
							p.ord = 0,
							iif(p.last, t.next, t.id || format('/%d.%d', p.variant, p.ord + 1)),
							p.child,
							p.xform,
							max(t.blend, p.blend)
						from tree as t
						join parts as p on p.parent = t.child
						where
							t.depth = 0
							or (p.plain and t.xform = 0 and t.blend <= 1)
					),
					moves(at, next, cost, key, layer) as (
						select
							id,
							next,
							0,
							format('%06X0', child),
							json_array(child, xform, 0, blend)
						from tree
						where
							depth > 0
						union all
						select
							t.id,
							t.next,
							1 + (s.xform != 0),
							format('%06X%d', s.syn, s.xform),
							json_array(s.syn, t.xform, s.xform, t.blend)
						from tree as t
						join uc.synonyms as s on s.code = t.child
						join font_{0} as f on f.code = s.syn
						union all
						select parent, id, depth > 1, '', null from tree where first
					),
					walk(at, cost, key, layers) as (
						select '', 0, '', json_array()
						union all
						select
							m.next,
							w.cost + m.cost as cost,
							w.key || m.key as key,
							iif(
								m.layer is null,
								w.layers,
								json_insert(w.layers, '$[#]', json(m.layer))
							)
						from walk as w
						join moves as m on m.at = w.at
						order by
							cost,
							key
					),
					presets as (
						select
							p.variant,
							l.key as ord,
							l.value ->> 0 as child,
							l.value ->> 1 as xform,
							l.value ->> 2 as sx,
							l.value ->> 3 as blend
						from (
							select row_number() over () - 1 as variant, layers
							from (select distinct layers from walk where at is null limit 32)
						) as p
						join json_each(p.layers) as l
					)
				select
					f.name not in (select name from up) as ok,
					c.variant,
					c.child as code,
					c.xform,
					c.sx,
					c.blend,
					d.name as uc,
					coalesce(f.name, format('U+%04X', c.child)) as name,
					f.dwidth,
					f.is_abs,
					f.img,
					coalesce(f.bb_x, 0) as bb_x,
					coalesce(f.bb_y, 0) as bb_y,
					coalesce(f.off_x, 0) as off_x,
					coalesce(f.off_y, 0) as off_y
				from presets as c
				left join uc.data as d on d.id = c.child
				left join font_{0} as f on f.code = c.child
				order by
					c.variant desc,
					c.ord;
				"""
				. format([StateVars.font.id])
			),
			{parent = layers.parent_name, code = _parent_code}
		)
	)
	var qs := StateVars.db.query_result
	if not qs:
		return

	var item: TreeItem = null
	var dis := Color(tree.get_theme_color("danger"), 0.7)
	for q in qs:
		q.xform = BFont.xmul(q.sx, q.xform)
		var s := BFont.shift(q.xform, q) if q.img else Vector2i.ZERO
		q.dx = s.x
		q.dy = s.y
		if not item or item.get_metadata(0) != q.variant:
			item = tree.create_item(null, 0)
			item.set_metadata(0, q.variant)
			item.set_text(0, "#%d" % (q.variant + 1))

		var sub := tree.create_item(item, 0)
		sub.set_metadata(0, q)
		layers.render_layer(sub, q)
		sub.set_selectable(0, false)

		if not q.ok:
			item.set_text(0, "#%d ×" % (q.variant + 1))
			item.set_selectable(0, false)
			item.set_custom_color(0, dis)
			sub.set_custom_color(0, dis)


func _choose() -> void:
	var sel := tree.get_selected()
	if not sel:
		return
	var ls := sel.get_children().map(func(c): return c.get_metadata(0))
	ls.reverse()

	(
		StateVars
		. db
		. query_with_named_bindings(
			(
				"""-- sql
				delete from layers_{0} where parent = :parent;

				insert into layers_{0}(parent, ord, child, off_x, off_y, xform, blend)
				select
					:parent,
					key,
					value ->> 'name',
					value ->> 'dx',
					value ->> 'dy',
					value ->> 'xform',
					value ->> 'blend'
				from json_each(:ls);
				"""
				. format([StateVars.font.id])
			),
			{parent = layers.parent_name, ls = JSON.stringify(ls)}
		)
	)

	layers.flatten()
	layers.select_top()
