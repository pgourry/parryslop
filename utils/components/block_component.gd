class_name BlockComponent extends Node2D

@export var character_sprite: AnimatedSprite2D = null
@export var block_particles: GPUParticles2D = null
@export var block_sound_effect: AudioStream = null

@onready var audio_stream_player_2d: AudioStreamPlayer2D = $AudioStreamPlayer2D


func _ready() -> void:
	await owner.ready
	
	assert(block_sound_effect != null, "BlockComponent has no sound effect associated")
	audio_stream_player_2d.stream = block_sound_effect


func block(attacker: Node2D) -> void:
	var hit_direction := global_position.direction_to(attacker.global_position)
	var hit_left := hit_direction.x < 0
	
	if character_sprite != null:
		character_sprite.flip_h = hit_left
	
	if block_particles != null:
		var particles_abs_position := absf(block_particles.position.x)
		block_particles.position.x = -particles_abs_position if hit_left else particles_abs_position
		block_particles.restart()
	
	var attacker_attack_component: AttackComponent = Components.get_component(attacker, "AttackComponent")
	if attacker_attack_component != null:
		if attacker_attack_component.base_stamina_damage > 0.0:
			attacker_attack_component.deal_stamina_damage(owner)
		
		if attacker_attack_component.push_strength > 0.0:
			attacker_attack_component.push(owner, -hit_direction)
			attacker_attack_component.push(attacker, hit_direction)
	
	audio_stream_player_2d.play()
	
	if attacker is Projectile:
		attacker.destroy()
