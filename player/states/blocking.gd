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


func handle_hit(attacker: Node2D, _health_damage: int = 0, stamina_damage: float = 0.0, push_strength: float = 0.0) -> void:
	if player.current_parry_time <= player.parry_time and player.parry_chain < player.max_parry_chain:
		var should_riposte := player.parry_component.parry(attacker)
		if should_riposte:
			finished.emit(RIPOSTE)
		player.parried.emit(attacker)
	else:
		player.block_component.block(attacker, stamina_damage, push_strength)
