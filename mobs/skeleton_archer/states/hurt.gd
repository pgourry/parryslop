extends SkeletonArcherState


func _handle_finished() -> void:
	finished.emit(IDLE)


func enter(_previous_state_path: String, _data := {}) -> void:
	skeleton_archer.animation_component.play("hurt")


func physics_update(delta: float) -> void:
	skeleton_archer.velocity_component.decelerate(delta)
	skeleton_archer.velocity_component.move()
