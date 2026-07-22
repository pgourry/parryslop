class_name BlockComponent extends Node2D

@export var character_sprite: AnimatedSprite2D = null
@export var block_particles: GPUParticles2D = null
@export var block_sound_effect: AudioStream = null: set = _set_block_sound

var audio_player := AudioStreamPlayer2D.new()


func _ready() -> void:
	await owner.ready
	
	_setup_audio()


func _setup_audio() -> void:
	audio_player.process_mode = Node.PROCESS_MODE_ALWAYS
	audio_player.bus = "SFX"
	add_child(audio_player)
	
	if block_sound_effect != null:
		audio_player.stream = block_sound_effect


func _set_block_sound(value: AudioStream) -> void:
	block_sound_effect = value
	audio_player.stream = block_sound_effect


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
	
	if block_sound_effect != null:
		audio_player.play()
	
	if attacker is Projectile:
		attacker.destroy()
