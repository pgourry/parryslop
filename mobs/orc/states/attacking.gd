extends OrcState


func _handle_frames() -> void:
	if orc.animated_sprite_2d.animation == "attack":
		match orc.animated_sprite_2d.frame:
			3:
				orc.attack_audio_player.play()
				_dash()


func _handle_finished() -> void:
	if orc.animated_sprite_2d.animation == "attack":
		finished.emit(IDLE)


func _dash() -> void:
	if orc.attack_component.target != null:
		var attack_direction = orc.global_position.direction_to(orc.attack_component.target.global_position)
		orc.velocity_component.add_velocity(orc.dash_strength * attack_direction)


func enter(_previous_state_path: String, _data := {}) -> void:
	orc.animated_sprite_2d.frame_changed.connect(_handle_frames)
	orc.animated_sprite_2d.animation_finished.connect(_handle_finished)
	orc.animated_sprite_2d.play("attack")
	orc.attack_component.attack(randf_range(orc.min_attack_cooldown, orc.max_attack_cooldown))


func exit() -> void:
	orc.animated_sprite_2d.frame_changed.disconnect(_handle_frames)
	orc.animated_sprite_2d.animation_finished.disconnect(_handle_finished)


func physics_update(delta: float) -> void:
	orc.velocity_component.decelerate(delta)
	orc.velocity_component.move()
