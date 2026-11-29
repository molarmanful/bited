extends Node

@export var data_dir := "user://"


func _ready() -> void:
	StateVars.launch(data_dir)


func _exit_tree() -> void:
	StateVars.close()
