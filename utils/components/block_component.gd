class_name BlockComponent extends Node2D

@export var stamina_component: StaminaComponent = null
@export var velocity_component: VelocityComponent = null
@export var character_sprite: AnimatedSprite2D = null
@export var block_particles: GPUParticles2D = null
@export var block_sound_effect: AudioStream = null

@onready var audio_stream_player_2d: AudioStreamPlayer2D = $AudioStreamPlayer2D


func _ready() -> void:
	await owner.ready
	
	assert(block_sound_effect != null, "BlockComponent has no sound effect associated")
	audio_stream_player_2d.stream = block_sound_effect


func block(attacker: Node2D, stamina_damage: float = 0.0, push_strength: float = 0.0) -> void:
	var hit_direction := global_position.direction_to(attacker.global_position)
	var hit_left := hit_direction.x < 0
	
	if character_sprite != null:
		character_sprite.flip_h = hit_left
	
	if block_particles != null:
		var particles_abs_position := absf(block_particles.position.x)
		block_particles.position.x = -particles_abs_position if hit_left else particles_abs_position
		block_particles.restart()
	
	if velocity_component != null and push_strength > 0.0:
		velocity_component.add_velocity(push_strength * -hit_direction)
	
	if stamina_component != null and stamina_damage > 0.0:
		stamina_component.take_damage(stamina_damage)
	
	audio_stream_player_2d.play()
	
	if attacker is Projectile:
		attacker.destroy()
	else:
		var attacker_velocity: VelocityComponent = Components.get_component(attacker, "VelocityComponent")
		if attacker_velocity != null:
			attacker_velocity.add_velocity(push_strength * hit_direction)
