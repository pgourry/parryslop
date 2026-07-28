extends SkeletonArcherState


func _handle_finished() -> void:
	finished.emit(IDLE)


func _shoot_arrow() -> void:
	if skeleton_archer.follow_component.target != null and skeleton_archer.projectile != null:
		var arrow: Projectile = skeleton_archer.projectile.instantiate()
		arrow.projectile_owner = skeleton_archer
		arrow.global_position = skeleton_archer.global_position
		arrow.look_at(skeleton_archer.follow_component.target.global_position)
		get_tree().current_scene.add_child.call_deferred(arrow)


func enter(_previous_state_path: String, _data := {}) -> void:
	skeleton_archer.animation_component.play("attack")
	skeleton_archer.attack_cooldown_timer.start(randf_range(skeleton_archer.min_attack_cooldown, skeleton_archer.max_attack_cooldown))


func physics_update(delta: float) -> void:
	skeleton_archer.follow_component.look_at_target()
	skeleton_archer.velocity_component.decelerate(delta)
	skeleton_archer.velocity_component.move()
