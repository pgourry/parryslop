class_name PickupDropComponent extends Node2D

@export var drops: Dictionary[PackedScene, float] = {}
@export var value_boost := 1.0


func generate_drops() -> void:
	for pickup in drops:
		var drop_chance := drops[pickup]
		if randf() <= drop_chance:
			drop_pickup(pickup)


func drop_pickup(pickup_scene: PackedScene) -> void:
	var pickup: Pickup = pickup_scene.instantiate()
	pickup.global_position = global_position
	
	if pickup is ExperienceGem:
		pickup.experience *= value_boost
	
	get_tree().current_scene.add_child.call_deferred(pickup)
