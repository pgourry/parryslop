extends SkeletonArcherState

func enter(_previous_state_path: String, _data := {}) -> void:
	skeleton_archer.animation_component.play("walk")


func physics_update(delta: float) -> void:
	skeleton_archer.follow_component.follow(delta)
	skeleton_archer.obstacle_avoidance_component.add_avoidance(delta)
	skeleton_archer.velocity_component.move()
		
	if skeleton_archer.follow_component.target != null:
		var distance := skeleton_archer.global_position.distance_to(skeleton_archer.follow_component.target.global_position)
		if distance >= skeleton_archer.follow_component.min_radius and distance <= skeleton_archer.attack_range:
			finished.emit(IDLE)
	else:
		finished.emit(IDLE)
