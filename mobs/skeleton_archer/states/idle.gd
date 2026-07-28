extends SkeletonArcherState


func enter(_previous_state_path: String, _data := {}) -> void:
	skeleton_archer.animation_component.play("idle")


func physics_update(delta: float) -> void:
	skeleton_archer.velocity_component.decelerate(delta)
	skeleton_archer.velocity_component.move()
	
	if skeleton_archer.follow_component.target != null:
		skeleton_archer.follow_component.look_at_target()
		var distance := skeleton_archer.global_position.distance_to(skeleton_archer.follow_component.target.global_position)
		if distance < skeleton_archer.follow_component.min_radius or distance > skeleton_archer.attack_range:
			finished.emit(FOLLOWING)
		elif skeleton_archer.attack_cooldown_timer.is_stopped():
			finished.emit(SHOOTARROW)
