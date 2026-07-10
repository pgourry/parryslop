extends PlayerState


func _on_frame_changed() -> void:
	match player.character_sprite.animation:
		"riposte":
			if player.character_sprite.frame == 1:
				player.attack_audio_player.play()


func _on_animation_finished() -> void:
	match player.character_sprite.animation:
		"riposte":
			if Input.is_action_pressed("block"):
				finished.emit(BLOCKING)
			else:
				finished.emit(READY)


func enter(_previous_state_path: String, _data := {}) -> void:
	player.character_sprite.frame_changed.connect(_on_frame_changed)
	player.character_sprite.animation_finished.connect(_on_animation_finished)
	player.character_sprite.play("riposte")
	
	player.parry_chain += 1


func exit() -> void:
	player.character_sprite.frame_changed.disconnect(_on_frame_changed)
	player.character_sprite.animation_finished.disconnect(_on_animation_finished)


func physics_update(delta: float) -> void:
	player.velocity_component.decelerate(delta)
	player.velocity_component.move()
