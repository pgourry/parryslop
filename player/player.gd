class_name Player extends CharacterBody2D

@export_subgroup("Stats")
@export var damage := 40
@export_subgroup("Parameters")
@export var block_cooldown := 0.2
@export var parry_time := 0.2
@export var max_parry_chain := 1
@export var damage_invincibility_time := 1.0

@onready var collision_shape_2d: CollisionShape2D = %CollisionShape2D
@onready var pickup_range: Area2D = %PickupRange
@onready var character_sprite: AnimatedSprite2D = %CharacterSprite
@onready var hitbox: Area2D = %Hitbox
@onready var block_particles: GPUParticles2D = %BlockParticles
@onready var block_audio_player: AudioStreamPlayer2D = %BlockAudioPlayer
@onready var attack_audio_player: AudioStreamPlayer2D = %AttackAudioPlayer
@onready var health_bar: ProgressBar = %HealthBar
@onready var stamina_bar: ProgressBar = %StaminaBar
@onready var health_component: HealthComponent = %HealthComponent
@onready var stamina_component: StaminaComponent = %StaminaComponent
@onready var experience_component: ExperienceComponent = %ExperienceComponent
@onready var velocity_component: VelocityComponent = %VelocityComponent
@onready var controllable_component: ControllableComponent = %ControllableComponent
@onready var state_machine: StateMachine = %StateMachine


signal parried(attacker: Node2D)
signal attacked(target: Node2D)

var _damage_invincibility_timer := Timer.new()

var parry_chain := 0
var current_parry_time := 0.0


func _ready() -> void:
	_setup_timers()
	
	pickup_range.area_entered.connect(func (area: Area2D) -> void:
		if area is Pickup:
			area.target = self
	)
	
	hitbox.body_entered.connect(func (body: Node2D) -> void:
		if body is Mob:
			body.take_damage(damage)
			attacked.emit(body)
		elif body is Orc:
			body.health_component.take_damage(damage, true)
			attacked.emit(body)
	)


func _setup_timers() -> void:
	_damage_invincibility_timer.one_shot = true
	_damage_invincibility_timer.wait_time = damage_invincibility_time
	add_child(_damage_invincibility_timer)


func handle_hit(attacker: Node2D, health_damage: int = 0, stamina_damage: float = 0.0, push_strength: float = 0.0) -> void:
	if state_machine.state.name == PlayerState.BLOCKING:
		var hit_direction := global_position.direction_to(attacker.global_position)
		var hit_left := hit_direction.x < 0
		character_sprite.flip_h = hit_left
		block_particles.position.x = -absf(block_particles.position.x) if hit_left else absf(block_particles.position.x)
		block_particles.restart()
		
		if current_parry_time <= parry_time and parry_chain < max_parry_chain:
			block_audio_player.stream = preload("uid://1g1w0rukjj1q")
			block_audio_player.play()
			parried.emit(attacker)
			if attacker is Projectile:
				attacker.deflect(self, false, true)
			else:
				state_machine.transition_to_state(PlayerState.RIPOSTE)
		else:
			block_audio_player.stream = preload("uid://chphb6hyo2twl")
			block_audio_player.play()
			stamina_component.take_damage(stamina_damage)
			velocity_component.add_velocity(push_strength * -hit_direction)
			var attacker_components = attacker.find_child("Components")
			if attacker is Projectile:
				attacker.destroy()
			elif attacker_components != null:
				var attacker_velocity = attacker_components.find_child("VelocityComponent")
				if attacker_velocity != null:
					(attacker_velocity as VelocityComponent).add_velocity(push_strength * hit_direction)
		
	elif _damage_invincibility_timer.is_stopped():
		if attacker is Projectile:
			attacker.destroy()
		health_component.take_damage(health_damage)
	
	else:
		print("Invincibility frames")
