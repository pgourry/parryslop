extends SkeletonArcherState


func _handle_finished() -> void:
	if skeleton_archer.animated_sprite_2d.animation == "hurt":
		finished.emit(IDLE)


func enter(_previous_state_path: String, _data := {}) -> void:
	skeleton_archer.animated_sprite_2d.animation_finished.connect(_handle_finished)
	skeleton_archer.animated_sprite_2d.play("hurt")
	skeleton_archer.hurt_audio_player.play()


func exit() -> void:
	skeleton_archer.animated_sprite_2d.animation_finished.disconnect(_handle_finished)


func physics_update(delta: float) -> void:
	skeleton_archer.velocity_component.decelerate(delta)
	skeleton_archer.velocity_component.move()
