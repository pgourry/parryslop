class_name LevelComponent extends Node

signal level_changed

var level := 1: set = _set_level


func _set_level(value: int) -> void:
	level = value
	level_changed.emit()
