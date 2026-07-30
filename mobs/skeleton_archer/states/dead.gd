extends SkeletonArcherState


func enter(previous_state_path: String, _data := {}) -> void:
	if previous_state_path != DEAD:
		skeleton_archer.animation_component.play("die")
		skeleton_archer.pickup_drop_component.generate_drops()
		GameManager.kill_count += 1


func physics_update(delta: float) -> void:
	skeleton_archer.velocity_component.decelerate(delta)
	skeleton_archer.velocity_component.move()
