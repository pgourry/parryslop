extends OrcState

@export var health_damage := 10
@export var stamina_damage := 10.0
@export var push_strength := 300.0
@export var min_cooldown := 1.0
@export var max_cooldown := 2.0


func _handle_frames() -> void:
	if orc.animated_sprite_2d.animation == "attack":
		match orc.animated_sprite_2d.frame:
			3:
				orc.attack_audio_player.play()
				_dash()


func _handle_finished() -> void:
	if orc.animated_sprite_2d.animation == "attack":
		finished.emit(IDLE)


func _handle_hitbox(body: Node2D) -> void:
	if body is Player:
		body.handle_hit(orc, health_damage, stamina_damage, push_strength)


func _dash() -> void:
	var attack_direction := orc.global_position.direction_to(orc.follow_component.target.global_position)
	orc.velocity_component.add_velocity(orc.dash_strength * attack_direction)


func enter(_previous_state_path: String, _data := {}) -> void:
	orc.animated_sprite_2d.frame_changed.connect(_handle_frames)
	orc.animated_sprite_2d.animation_finished.connect(_handle_finished)
	orc.animated_sprite_2d.play("attack")
	orc.attack_cooldown_timer.start(randf_range(min_cooldown, max_cooldown))
	
	orc.hitbox.body_entered.connect(_handle_hitbox)


func exit() -> void:
	orc.animated_sprite_2d.frame_changed.disconnect(_handle_frames)
	orc.animated_sprite_2d.animation_finished.disconnect(_handle_finished)
	
	orc.hitbox.body_entered.disconnect(_handle_hitbox)


func physics_update(delta: float) -> void:
	orc.velocity_component.decelerate(delta)
	orc.velocity_component.move()
