class_name InfiniteMap extends Node2D

@export var map_section_scenes: Array[PackedScene] = []

var _map_grid: Array[MapSection] = []
var _map_length := 3


func _ready() -> void:
	_map_length = maxi(3, ceili(sqrt(map_section_scenes.size())))
	for section_index in range(_map_length ** 2):
		var section_scene_index := section_index % map_section_scenes.size()
		var map_section: MapSection = map_section_scenes[section_scene_index].instantiate()
		_map_grid.append(map_section)
	_map_grid.shuffle()
