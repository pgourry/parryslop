extends SkeletonArcherState


func enter(_previous_state_path: String, _data := {}) -> void:
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_IN)
	tween.finished.connect(skeleton_archer.queue_free)
	tween.tween_property(skeleton_archer.animated_sprite_2d, "modulate", Color(skeleton_archer.animated_sprite_2d.modulate, 0.0), 0.5)
	skeleton_archer.animated_sprite_2d.play("die")
	skeleton_archer.pickup_drop_component.generate_drops()
	GameManager.kill_count += 1


func physics_update(delta: float) -> void:
	skeleton_archer.velocity_component.decelerate(delta)
	skeleton_archer.velocity_component.move()
