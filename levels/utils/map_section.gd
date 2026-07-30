class_name MapSection extends TileMapLayer

@export var section_index := 0

signal player_entered(index: int)

var _area_2d := Area2D.new()
var _collision_shape := CollisionShape2D.new()


func _ready() -> void:
	var map_shape := RectangleShape2D.new()
	map_shape.size = get_used_rect().size
	_collision_shape.shape = map_shape
	
	add_child(_area_2d)
	_area_2d.add_child(_collision_shape)
	
	_area_2d.collision_layer = 0
	_area_2d.collision_mask = 0
	_area_2d.set_collision_mask_value(GameManager.PLAYER_PHYSICS_LAYER, true)
	
	_area_2d.body_entered.connect(func(body: Node2D) -> void:
		if body is Player:
			player_entered.emit(section_index)
	)
