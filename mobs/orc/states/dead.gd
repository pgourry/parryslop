extends OrcState


func enter(_previous_state_path: String, _data := {}) -> void:
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_IN)
	tween.finished.connect(orc.queue_free)
	tween.tween_property(orc.animated_sprite_2d, "modulate", Color(orc.animated_sprite_2d.modulate, 0.0), 0.5)
	orc.animated_sprite_2d.play("die")
	orc.pickup_drop_component.generate_drops()
	GameManager.kill_count += 1


func physics_update(delta: float) -> void:
	orc.velocity_component.decelerate(delta)
	orc.velocity_component.move()
