extends OrcState


func enter(_previous_state_path: String, _data := {}) -> void:
	orc.animation_component.play("idle")


func physics_update(delta: float) -> void:
	orc.velocity_component.decelerate(delta)
	orc.velocity_component.move()
	
	if orc.follow_component.target != null:
		var distance := orc.global_position.distance_to(orc.follow_component.target.global_position)
		if distance < orc.follow_component.min_radius or distance > orc.attack_range:
			finished.emit(FOLLOWING)
		elif orc.attack_cooldown_timer.is_stopped():
			finished.emit(DASHATTACK)
