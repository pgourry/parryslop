extends OrcState


func enter(_previous_state_path: String, _data := {}) -> void:
	orc.animated_sprite_2d.play("idle")


func physics_update(delta: float) -> void:
	orc.velocity_component.decelerate(delta)
	orc.velocity_component.move()
	
	if orc.follow_component.target != null:
		var distance := orc.global_position.distance_to(orc.follow_component.target.global_position)
		if distance < orc.attacking_min_radius or distance > orc.attacking_max_radius:
			finished.emit(FOLLOWING)
		elif orc.can_attack():
			finished.emit(ATTACKING)
