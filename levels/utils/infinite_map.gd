class_name InfiniteMap extends Node2D

@export var grid_length := 3
@export var map_section_scenes: Array[PackedScene] = []

@onready var map_grid_container: Node2D = %MapGridContainer
@onready var grid_center_marker: Marker2D = %GridCenterMarker

var _map_grid: Array[Array] = []
var _map_size := Vector2i.ZERO
var _allowed_vertical_distance := 0.0
var _allowed_horizontal_distance := 0.0


func _ready() -> void:
	assert(map_section_scenes.size() > 0, "InfiniteMap needs at least 1 MapSection scene in its array")
	_setup_grid()


func _setup_grid() -> void:
	grid_length = maxi(grid_length, ceili(sqrt(map_section_scenes.size())))
	
	var map_sections: Array[MapSection] = []
	for index in range(grid_length ** 2):
		var section_scene_index := index % map_section_scenes.size()
		map_sections.append(map_section_scenes[section_scene_index].instantiate())
	map_sections.shuffle()
	
	var max_width := 0
	for row_index in range(grid_length):
		var row: Array[MapSection] = []
		var max_height := 0
		var width := 0
		for column_index in range(grid_length):
			var grid_index := row_index * grid_length + column_index
			var map_section := map_sections[grid_index]
			map_grid_container.add_child(map_section)
			map_section.position.x = width
			width += map_section.section_size.x
			map_section.position.y = _map_size.y
			max_height = maxi(max_height, map_section.section_size.y)
			row.append(map_section)
		_map_size.y += max_height
		_map_grid.append(row)
		max_width = maxi(max_width, width)
	_map_size.x = max_width
	
	map_grid_container.position -= _map_size / 2.0
	
	_allowed_vertical_distance = float(_map_size.y) / (grid_length * 2.0)
	_allowed_horizontal_distance = float(_map_size.x) / (grid_length * 2.0)


func _shift_row(forward: bool) -> void:
	if forward:
		var row: Array[MapSection] = _map_grid.pop_front()
		for map_section in row:
			map_section.position.y += _map_size.y
		_map_grid.append(row)
	else:
		var row: Array[MapSection] = _map_grid.pop_back()
		for map_section in row:
			map_section.position.y -= _map_size.y
		_map_grid.insert(0, row)
	
	var center_movement := float(_map_size.y) / grid_length
	grid_center_marker.position.y += center_movement if forward else -center_movement


func _shift_column(forward: bool) -> void:
	if forward:
		for row in _map_grid:
			var map_section: MapSection = row.pop_front()
			map_section.position.x += _map_size.x
			row.append(map_section)
	else:
		for row in _map_grid:
			var map_section: MapSection = row.pop_back()
			map_section.position.x -= _map_size.x
			row.insert(0, map_section)
	
	var center_movement := float(_map_size.x) / grid_length
	grid_center_marker.position.x += center_movement if forward else -center_movement


func check_and_shift_grid(entity_global_position: Vector2) -> void:
	var vertical_distance := entity_global_position.y - grid_center_marker.global_position.y
	if absf(vertical_distance) > _allowed_vertical_distance:
		_shift_row(vertical_distance > 0)
	
	var horizontal_distance := entity_global_position.x - grid_center_marker.global_position.x
	if absf(horizontal_distance) > _allowed_horizontal_distance:
		_shift_column(horizontal_distance > 0)
