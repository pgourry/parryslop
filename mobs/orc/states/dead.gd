extends OrcState


func enter(previous_state_path: String, _data := {}) -> void:
	if previous_state_path != DEAD:
		orc.animation_component.play("die")
		orc.pickup_drop_component.generate_drops()
		GameManager.kill_count += 1


func physics_update(delta: float) -> void:
	orc.velocity_component.decelerate(delta)
	orc.velocity_component.move()
