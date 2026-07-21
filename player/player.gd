class_name Player extends CharacterBody2D

@export_subgroup("Stats")
@export var max_weapons := 6
@export var max_items := 6
@export_subgroup("Parameters")
@export var min_block_stamina := 10
@export var block_cooldown := 0.2
@export var parry_time := 0.2
@export var max_parry_chain := 1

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
@onready var attack_component: AttackComponent = %AttackComponent
@onready var experience_component: ExperienceComponent = %ExperienceComponent
@onready var velocity_component: VelocityComponent = %VelocityComponent
@onready var controllable_component: ControllableComponent = %ControllableComponent
@onready var block_component: BlockComponent = %BlockComponent
@onready var parry_component: ParryComponent = %ParryComponent
@onready var upgrades_component: UpgradesComponent = %UpgradesComponent
@onready var state_machine: StateMachine = %StateMachine

var parry_chain := 0
var current_parry_time := 0.0


func _ready() -> void:
	health_component.died.connect(_on_dead)
	
	experience_component.leveled_up.connect(func() -> void:
		GameManager.start_level_up()
	)
	
	pickup_range.area_entered.connect(func (area: Area2D) -> void:
		if area is Pickup:
			area.target = self
	)
	
	hitbox.body_entered.connect(attack_component.deal_health_damage)


func _on_dead() -> void:
	state_machine.transition_to_state(PlayerState.DEAD)


func handle_hit(attacker: Node2D) -> void:
	var current_state: PlayerState = state_machine.state
	current_state.handle_hit(attacker)
