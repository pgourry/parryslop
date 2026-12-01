class_name Player extends CharacterBody2D

@export_subgroup("Stats")
@export var max_skills := 6
@export var max_items := 6
@export_subgroup("Parameters")
@export var min_block_stamina := 10
@export var block_cooldown := 0.2
@export var parry_time := 0.2
@export var max_parry_chain := 1
@export var invincibility_time := 0.2

@onready var collision_shape_2d: CollisionShape2D = %CollisionShape2D
@onready var pickup_range: Area2D = %PickupRange
@onready var hitbox: Area2D = %Hitbox
@onready var block_particles: CPUParticles2D = %BlockParticles
@onready var attack_audio_player: AudioStreamPlayer2D = %AttackAudioPlayer
@onready var health_bar: ProgressBar = %HealthBar
@onready var stamina_bar: ProgressBar = %StaminaBar
@onready var health_component: HealthComponent = %HealthComponent
@onready var stamina_component: StaminaComponent = %StaminaComponent
@onready var attack_component: AttackComponent = %AttackComponent
@onready var animation_component: AnimationComponent = %AnimationComponent
@onready var experience_component: ExperienceComponent = %ExperienceComponent
@onready var velocity_component: VelocityComponent = %VelocityComponent
@onready var controllable_component: ControllableComponent = %ControllableComponent
@onready var block_component: BlockComponent = %BlockComponent
@onready var parry_component: ParryComponent = %ParryComponent
@onready var upgrades_component: UpgradesComponent = %UpgradesComponent
@onready var state_machine: StateMachine = %StateMachine

var _invincibility_timer: Timer = Timer.new()

var parry_chain := 0
var current_parry_time := 0.0


func _ready() -> void:
	_setup_invincibility_timer()
	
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


func _setup_invincibility_timer() -> void:
	_invincibility_timer.one_shot = true
	_invincibility_timer.wait_time = invincibility_time
	add_child(_invincibility_timer)


func handle_hit(attacker: Node2D, can_riposte: bool) -> void:
	if _invincibility_timer.is_stopped():
		var current_state: PlayerState = state_machine.state
		current_state.handle_hit(attacker, can_riposte)


func become_invincible() -> void:
	_invincibility_timer.start()
