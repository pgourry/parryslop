class_name MapSection extends TileMapLayer

signal player_entered(grid_position: Vector2i)

var _collision_shape := CollisionShape2D.new()

var area_2d := Area2D.new()
var grid_position := Vector2i.ZERO
var section_size := Vector2i.ZERO


func _ready() -> void:
	var map_shape := RectangleShape2D.new()
	section_size = get_used_rect().size * tile_set.tile_size
	map_shape.size = section_size - Vector2i(20, 20)
	_collision_shape.shape = map_shape
	
	add_child(area_2d)
	area_2d.add_child(_collision_shape)
	
	_collision_shape.position = section_size / 2.0
	
	area_2d.collision_layer = 0
	area_2d.collision_mask = 0
	area_2d.set_collision_mask_value(GameManager.PLAYER_PHYSICS_LAYER, true)
	
	area_2d.body_entered.connect(func(body: Node2D) -> void:
		if body is Player:
			player_entered.emit(grid_position)
	)
