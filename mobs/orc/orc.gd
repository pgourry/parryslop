class_name Orc extends Mob

@export_subgroup("Stats")
@export var attack_damage := 10
@export var block_damage := 10
@export var dash_strength := 300.0

@onready var _hitbox: Area2D = %Hitbox
@onready var _attack_audio_player: AudioStreamPlayer2D = %AttackAudioPlayer

var _attack_handled := false


func _ready() -> void:
	_hitbox.body_entered.connect(func(body: Node2D) -> void:
		if body is Player and not _attack_handled:
			body.handle_hit(self)
			_attack_handled = true
	)
	
	super()


func _on_idle_state_entered() -> void:
	_animated_sprite_2d.play("idle")


func _on_following_state_entered() -> void:
	_animated_sprite_2d.play("walk")


func _on_attacking_state_entered() -> void:
	_animated_sprite_2d.play("attack")
	_attack_handled = false
	
	super()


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
			if _animated_sprite_2d.frame == 3:
				_attack_audio_player.play()
				_dash()


func _on_animation_finished() -> void:
	match _animated_sprite_2d.animation:
		"attack":
			_transition_to_state(MobState.IDLE)
		"hurt":
			_transition_to_state(MobState.IDLE)
		"die":
			queue_free()


func _dash() -> void:
	var direction := global_position.direction_to(_player.global_position)
	velocity += dash_strength * direction
