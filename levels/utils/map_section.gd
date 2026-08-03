class_name MapSection extends TileMapLayer

var section_size := Vector2i.ZERO


func _ready() -> void:
	section_size = get_used_rect().size * tile_set.tile_size
