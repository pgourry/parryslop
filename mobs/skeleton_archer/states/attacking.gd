extends SkeletonArcherState


func _handle_frames() -> void:
	if skeleton_archer.animated_sprite_2d.animation == "attack" and skeleton_archer.projectile != null:
		match skeleton_archer.animated_sprite_2d.frame:
			6:
				skeleton_archer.attack_audio_player.play()
				_shoot_arrow()


func _handle_finished() -> void:
	if skeleton_archer.animated_sprite_2d.animation == "attack":
		finished.emit(IDLE)


func _shoot_arrow() -> void:
	if skeleton_archer.follow_component.target != null:
		var arrow: Projectile = skeleton_archer.projectile.instantiate()
		arrow.projectile_owner = skeleton_archer
		arrow.global_position = skeleton_archer.global_position
		arrow.look_at(skeleton_archer.follow_component.target.global_position)
		get_tree().current_scene.add_child.call_deferred(arrow)


func enter(_previous_state_path: String, _data := {}) -> void:
	skeleton_archer.animated_sprite_2d.frame_changed.connect(_handle_frames)
	skeleton_archer.animated_sprite_2d.animation_finished.connect(_handle_finished)
	skeleton_archer.animated_sprite_2d.play("attack")
	skeleton_archer.attack_cooldown_timer.start(randf_range(skeleton_archer.min_attack_cooldown, skeleton_archer.max_attack_cooldown))


func exit() -> void:
	skeleton_archer.animated_sprite_2d.frame_changed.disconnect(_handle_frames)
	skeleton_archer.animated_sprite_2d.animation_finished.disconnect(_handle_finished)


func physics_update(delta: float) -> void:
	skeleton_archer.velocity_component.decelerate(delta)
	skeleton_archer.velocity_component.move()
