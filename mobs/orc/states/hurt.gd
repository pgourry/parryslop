extends OrcState


func _handle_finished() -> void:
	if orc.animated_sprite_2d.animation == "hurt":
		finished.emit(IDLE)


func enter(_previous_state_path: String, _data := {}) -> void:
	orc.animated_sprite_2d.animation_finished.connect(_handle_finished)
	orc.animated_sprite_2d.play("hurt")
	orc.hurt_audio_player.play()


func exit() -> void:
	orc.animated_sprite_2d.animation_finished.disconnect(_handle_finished)


func physics_update(delta: float) -> void:
	orc.velocity_component.decelerate(delta)
	orc.velocity_component.move()
