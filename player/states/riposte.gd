extends PlayerState


func _on_animation_finished() -> void:
	if Input.is_action_pressed("block"):
		finished.emit(BLOCKING)
	else:
		finished.emit(READY)


func enter(_previous_state_path: String, _data := {}) -> void:
	player.animation_component.play("riposte")
	
	player.parry_chain += 1


func exit() -> void:
	player.become_invincible()


func physics_update(delta: float) -> void:
	player.velocity_component.decelerate(delta)
	player.velocity_component.move()
