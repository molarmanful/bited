class_name FontProp
extends HBoxContainer

const ScnFontProp := preload("font_prop.tscn")

@export var text_key: Label
@export var input_type: OptionButton
@export var input_str: LineEdit
@export var input_num: SpinBox
@export var btn_del: Button

var type := 0:
	set(t):
		type = t
		input_num.visible = bool(type)
		input_str.visible = not type
var key: String
var _props: Dictionary
var _val: Variant = ""


static func create(p: Dictionary) -> FontProp:
	var prop: FontProp = ScnFontProp.instantiate()
	prop._props = p
	return prop


func _ready() -> void:
	_refresh()

	btn_del.pressed.connect(_del)
	input_type.item_selected.connect(func(sel: int): type = sel)


func save() -> void:
	_props[key] = input_num.value as int if type else input_str.text


func load() -> void:
	_val = _props[key]
	type = _val is int
	_refresh()


func _del() -> void:
	_props.erase(key)
	queue_free()


func _refresh() -> void:
	text_key.text = key
	input_type.selected = type
	if type:
		input_num.value = _val
	else:
		input_str.text = _val
