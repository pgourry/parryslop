class_name SkeletonArcher extends Mob

@export var projectile: PackedScene = null

@onready var _attack_audio_player: AudioStreamPlayer2D = %AttackAudioPlayer


func _process_idle_state(delta: float) -> void:
	velocity = velocity.move_toward(Vector2.ZERO, deceleration * delta)
	
	if _player == null:
		return
		
	var distance := global_position.distance_to(_player.global_position)
	if distance < attacking_min_radius or distance > attacking_max_radius:
		_transition_to_state(MobState.FOLLOWING)


func _on_idle_state_entered() -> void:
	_animated_sprite_2d.play("idle")


func _on_following_state_entered() -> void:
	_animated_sprite_2d.play("walk")


func _on_attacking_state_entered() -> void:
	_animated_sprite_2d.play("attack")


func _on_hurt_state_entered() -> void:
	_animated_sprite_2d.play("hurt")


func _on_dead_state_entered() -> void:
	_animated_sprite_2d.play("die")
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_IN)
	tween.tween_property(_animated_sprite_2d, "modulate", Color(_animated_sprite_2d.modulate, 0.0), 0.5)
	
	_drop_experience()


func _on_frame_changed() -> void:
	match _animated_sprite_2d.animation:
		"attack":
			if _animated_sprite_2d.frame == 6 and projectile != null:
				_attack_audio_player.play()
				var arrow: Projectile = projectile.instantiate()
				arrow.projectile_owner = self
				arrow.global_position = global_position
				arrow.look_at(_player.global_position)
				get_tree().current_scene.add_child.call_deferred(arrow)


func _on_animation_finished() -> void:
	match _animated_sprite_2d.animation:
		"attack":
			_transition_to_state(MobState.IDLE)
		"hurt":
			_transition_to_state(MobState.IDLE)
		"die":
			queue_free()


func _setup_attack_timer() -> void:
	_attack_timer.one_shot = false
	_attack_timer.wait_time = randf_range(min_attack_cooldown, max_attack_cooldown)
	_attack_timer.timeout.connect(func() -> void:
		call_deferred("_transition_to_state", MobState.ATTACKING)
		_attack_timer.wait_time = randf_range(min_attack_cooldown, max_attack_cooldown)
		print(_attack_timer.wait_time)
	)
	add_child(_attack_timer)
	_attack_timer.start()
