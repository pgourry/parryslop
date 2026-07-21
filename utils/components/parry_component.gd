class_name ParryComponent extends Node2D

@export var character_sprite: AnimatedSprite2D = null
@export var block_particles: GPUParticles2D = null
@export var parry_sound_effect: AudioStream = null

@onready var audio_stream_player_2d: AudioStreamPlayer2D = $AudioStreamPlayer2D

signal parried(attacker: Node2D)


func _ready() -> void:
	await owner.ready
	
	assert(parry_sound_effect != null, "ParryComponent has no sound effect associated")
	audio_stream_player_2d.stream = parry_sound_effect


func parry(attacker: Node2D) -> bool:
	var hit_direction := global_position.direction_to(attacker.global_position)
	var hit_left := hit_direction.x < 0
	
	if character_sprite != null:
		character_sprite.flip_h = hit_left
	
	if block_particles != null:
		var particles_abs_position := absf(block_particles.position.x)
		block_particles.position.x = -particles_abs_position if hit_left else particles_abs_position
		block_particles.restart()
	
	audio_stream_player_2d.play()
	
	parried.emit(attacker)
	
	if attacker is Projectile:
		var is_player := owner is Player
		attacker.deflect(self, not is_player, is_player)
		return false
	else:
		return true
