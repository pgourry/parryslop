class_name RageOfTheDeities extends Area2D

@export var base_radius := 150.0
@export var push_time := 0.5
@export var base_damage := 15
@export_range(0.0, 1.0, 0.05) var base_activation_chance := 0.25

@onready var _collision_shape_2d: CollisionShape2D = %CollisionShape2D
@onready var _shockwave_particles: GPUParticles2D = %ShockwaveParticles
@onready var _activation_audio: AudioStreamPlayer2D = %ActivationAudio

@onready var level_component: LevelComponent = %LevelComponent

var _circle_shape: CircleShape2D = null
var _radius_multiplier := 1.0: set = _set_radius_multiplier
var _damage_multiplier := 1.0
var _activation_chance_modifier := 0.0


func _ready() -> void:
	_circle_shape = _collision_shape_2d.shape
	_set_radius_multiplier(_radius_multiplier)
	
	var parry_component: ParryComponent = Components.get_component(get_parent(), "ParryComponent")
	if parry_component != null:
		parry_component.parried.connect(roll_activation)
	
	level_component.level_changed.connect(_set_level_parameters)


func _set_radius_multiplier(value: float) -> void:
	_radius_multiplier = value
	
	_circle_shape.radius = _calculate_radius()
	_setup_shockwave_particles()


func _setup_shockwave_particles() -> void:
	_shockwave_particles.lifetime = push_time
	var process_material: ParticleProcessMaterial = _shockwave_particles.process_material
	var emission_velocity = _calculate_radius() / push_time
	process_material.initial_velocity_min = emission_velocity
	process_material.initial_velocity_max = emission_velocity


func _set_level_parameters() -> void:
	var new_damage_multiplier := 1.0
	var new_radius_multiplier := 1.0
	var new_activation_chance_modifier := 0.0
	
	if level_component.level >= 2:
		new_damage_multiplier += 0.2
	
	if level_component.level >= 3:
		new_radius_multiplier += 0.5
	
	if level_component.level >= 4:
		new_damage_multiplier += 0.2
	
	if level_component.level >= 5:
		new_activation_chance_modifier += 0.25
	
	_damage_multiplier = new_damage_multiplier
	_radius_multiplier = new_radius_multiplier
	_activation_chance_modifier = new_activation_chance_modifier


func _calculate_radius() -> float:
	return base_radius * _radius_multiplier


func _calculate_push_strength(distance: float, deceleration: float) -> float:
	var distance_factor := (_calculate_radius() - distance) / push_time
	var push_strength = distance_factor + (deceleration * push_time / 2.0)
	return push_strength


func _calculate_damage() -> int:
	return ceili(base_damage * _damage_multiplier)


func _calculate_activation_chance() -> float:
	return base_activation_chance + _activation_chance_modifier


func roll_activation(parried_target: Node2D) -> void:
	var random_chance = randf()
	if random_chance <= _calculate_activation_chance():
		activate(parried_target)


func activate(parried_target: Node2D) -> void:
	for body in get_overlapping_bodies():
		var velocity_component: VelocityComponent = Components.get_component(body, "VelocityComponent")
		if body != parried_target and velocity_component != null:
			var distance := global_position.distance_to(body.global_position)
			var push_vector := global_position.direction_to(body.global_position) * _calculate_push_strength(distance, velocity_component.deceleration)
			velocity_component.override_velocity(push_vector)
		
		var health_component: HealthComponent = Components.get_component(body, "HealthComponent")
		if health_component != null:
			health_component.take_damage(_calculate_damage())
	
	_shockwave_particles.restart()
	_activation_audio.play()
