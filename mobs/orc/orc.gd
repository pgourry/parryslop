class_name Orc extends CharacterBody2D

@export_subgroup("Stats")
@export var dash_strength := 300.0
@export_subgroup("Parameters")
@export var attack_range := 90.0

@onready var hitbox: Area2D = %Hitbox
@onready var attack_audio_player: AudioStreamPlayer2D = %AttackAudioPlayer
@onready var health_component: HealthComponent = %HealthComponent
@onready var velocity_component: VelocityComponent = %VelocityComponent
@onready var attack_component: AttackComponent = %AttackComponent
@onready var experience_component: ExperienceComponent = %ExperienceComponent
@onready var animation_component: AnimationComponent = %AnimationComponent
@onready var follow_component: FollowComponent = %FollowComponent
@onready var obstacle_avoidance_component: ObstacleAvoidanceComponent = %ObstacleAvoidanceComponent
@onready var pickup_drop_component: PickupDropComponent = %PickupDropComponent
@onready var state_machine: StateMachine = %StateMachine

var attack_cooldown_timer := Timer.new()

func _ready() -> void:
	if get_parent().get_node("Player") is Player:
		var player: Player = get_parent().get_node("Player")
		follow_component.target = player
		obstacle_avoidance_component.target = player
	
	health_component.was_hurt.connect(_on_hurt)
	health_component.died.connect(_on_dead)
	
	experience_component.leveled_up.connect(_on_level_up)
	
	attack_cooldown_timer.one_shot = true
	add_child(attack_cooldown_timer)


func _on_hurt() -> void:
	state_machine.transition_to_state(OrcState.HURT)


func _on_dead() -> void:
	state_machine.transition_to_state(OrcState.DEAD)


func _on_level_up() -> void:
	var level = experience_component.level
	
	attack_component.health_damage_multiplier += 0.1 * level
	
	health_component.max_health += 10 * level
	health_component.health += 10 * level
