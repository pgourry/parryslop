class_name SkeletonArcher extends CharacterBody2D

@export var projectile: PackedScene = null

@export_subgroup("Parameters")
@export var attack_range := 200.0
@export var min_attack_cooldown := 3.0
@export var max_attack_cooldown := 5.0

@onready var animated_sprite_2d: AnimatedSprite2D = %AnimatedSprite2D
@onready var hurt_audio_player: AudioStreamPlayer2D = %HurtAudioPlayer
@onready var attack_audio_player: AudioStreamPlayer2D = %AttackAudioPlayer
@onready var health_component: HealthComponent = %HealthComponent
@onready var velocity_component: VelocityComponent = %VelocityComponent
@onready var follow_component: FollowComponent = %FollowComponent
@onready var obstacle_avoidance_component: ObstacleAvoidanceComponent = %ObstacleAvoidanceComponent
@onready var state_machine: StateMachine = %StateMachine


func _ready() -> void:
	if get_parent().get_node("Player") is Player:
		var player: Player = get_parent().get_node("Player")
		follow_component.target = player
		obstacle_avoidance_component.target = player
	
	health_component.was_hurt.connect(_on_hurt)
	health_component.died.connect(_on_dead)


func _on_hurt() -> void:
	state_machine.transition_to_state(OrcState.HURT)


func _on_dead() -> void:
	state_machine.transition_to_state(OrcState.DEAD)
