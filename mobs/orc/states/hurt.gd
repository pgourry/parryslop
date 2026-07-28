extends OrcState


func _handle_finished() -> void:
	finished.emit(IDLE)


func enter(_previous_state_path: String, _data := {}) -> void:
	orc.animation_component.play("hurt")


func physics_update(delta: float) -> void:
	orc.velocity_component.decelerate(delta)
	orc.velocity_component.move()
