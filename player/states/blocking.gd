extends PlayerState


func enter(previous_state_path: String, _data := {}) -> void:
	if previous_state_path != RIPOSTE:
		player.parry_chain = 0
	
	player.current_parry_time = 0.0
	player.character_sprite.play("block")


func physics_update(delta: float) -> void:
	player.velocity_component.decelerate(delta)
	
	player.current_parry_time += delta
	
	player.velocity_component.move()
	
	if not Input.is_action_pressed("block") or player.stamina_component.stamina <= 0:
		finished.emit(READY)
