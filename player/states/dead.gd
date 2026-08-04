extends PlayerState


func enter(_previous_state_path: String, _data := {}) -> void:
	player.animation_component.remove_fading_effect()
	player.animation_component.play("die")
	player.collision_shape_2d.set_deferred("disabled", true)


func physics_update(delta: float) -> void:
	player.velocity_component.decelerate(delta)
	player.velocity_component.move()
