extends OrcState

func enter(_previous_state_path: String, _data := {}) -> void:
	orc.animation_component.play("walk")


func physics_update(delta: float) -> void:
	orc.follow_component.follow(delta)
	orc.obstacle_avoidance_component.add_avoidance(delta)
	orc.velocity_component.move()
		
	if orc.follow_component.target != null:
		var distance := orc.global_position.distance_to(orc.follow_component.target.global_position)
		if distance >= orc.follow_component.min_radius and distance <= orc.attack_range:
			finished.emit(IDLE)
	else:
		finished.emit(IDLE)
