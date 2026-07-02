class_name Mob extends CharacterBody2D

enum MobState {
	IDLE,
	FOLLOWING,
	ATTACKING,
	HURT,
	DEAD
}

@export var max_health := 100
@export var speed := 70.0
@export var dropped_experience := 8
@export var acceleration := 700.0
@export var deceleration := 900.0
@export var attacking_max_radius := 90.0
@export var attacking_min_radius := 70.0
@export var min_attack_cooldown := 1.0
@export var max_attack_cooldown := 2.0
@export var attack_damage := 10
@export var block_damage := 10
@export var dash_strength := 300.0
@export var avoidance_range := 50.0
@export_range(0, 180, 0.1, "radians") var avoidance_cone_angle := PI / 2.0
@export var avoidance_strength := 10000.0

@onready var _animated_sprite_2d: AnimatedSprite2D = %AnimatedSprite2D
@onready var _hitbox: Area2D = %Hitbox
@onready var _attack_audio_player: AudioStreamPlayer2D = %AttackAudioPlayer
@onready var _hurt_audio_player: AudioStreamPlayer2D = %HurtAudioPlayer

const PLAYER_PHYSICS_LAYER := 1
const MOBS_PHYSICS_LAYER := 2
const WALLS_PHYSICS_LAYER := 3

var _health := max_health: set = _set_health
var _player: Player = null
var _current_state: MobState = MobState.IDLE
var _attack_timer := Timer.new()
var _attack_handled := false
var _avoidance_raycast_left := RayCast2D.new()
var _avoidance_raycast_right := RayCast2D.new()


func _ready() -> void:
	_setup_attack_timer()
	
	_setup_raycasts()
	
	_animated_sprite_2d.animation_finished.connect(_on_animation_finished)
	_animated_sprite_2d.frame_changed.connect(_on_frame_changed)
	
	if get_parent().get_node("Player") is Player:
		_player = get_parent().get_node("Player")
	
	_hitbox.body_entered.connect(func(body: Node2D) -> void:
		if body is Player and not _attack_handled:
			body.handle_hit(self)
			_attack_handled = true
	)
	
	_transition_to_state(_current_state)


func _physics_process(delta: float) -> void:
	match _current_state:
		MobState.IDLE:
			_process_idle_state(delta)
		MobState.FOLLOWING:
			_process_following_state(delta)
		MobState.ATTACKING:
			_process_attacking_state(delta)
		MobState.DEAD:
			_process_dead_state(delta)
	
	move_and_slide()


func _transition_to_state(new_state: MobState) -> void:
	var previous_state := _current_state
	_current_state = new_state
	
	match previous_state:
		pass
	
	match _current_state:
		MobState.IDLE:
			_animated_sprite_2d.play("idle")
		MobState.FOLLOWING:
			_animated_sprite_2d.play("walk")
		MobState.ATTACKING:
			_attack()
		MobState.HURT:
			_animated_sprite_2d.play("hurt")
		MobState.DEAD:
			_die()


func _process_idle_state(delta: float) -> void:
	if _player == null:
		return
	
	velocity = velocity.move_toward(Vector2.ZERO, deceleration * delta)
	var distance := global_position.distance_to(_player.global_position)
	if distance < attacking_min_radius or distance > attacking_max_radius:
		_transition_to_state(MobState.FOLLOWING)
	elif _attack_timer.is_stopped():
		_transition_to_state(MobState.ATTACKING)


func _process_following_state(delta: float) -> void:
	if _player == null:
		return
	
	var distance := global_position.distance_to(_player.global_position)
	var direction := global_position.direction_to(_player.global_position)
	_animated_sprite_2d.flip_h = direction.x < 0.0
	_avoidance_raycast_left.rotation = direction.angle() - avoidance_cone_angle / 2.0
	_avoidance_raycast_right.rotation = direction.angle() + avoidance_cone_angle / 2.0
	
	var avoidance_force := _calculate_avoidance_force(_avoidance_raycast_left) + _calculate_avoidance_force(_avoidance_raycast_right)
	var desired_velocity := speed * direction
	if distance < attacking_min_radius:
		velocity = velocity.move_toward(-desired_velocity + avoidance_force * delta, acceleration * delta)
	elif distance > attacking_max_radius:
		velocity = velocity.move_toward(desired_velocity + avoidance_force * delta, acceleration * delta)
	else:
		_transition_to_state(MobState.IDLE)


func _process_attacking_state(delta: float) -> void:
	var direction := global_position.direction_to(_player.global_position)
	_animated_sprite_2d.flip_h = direction.x < 0.0
	velocity = velocity.move_toward(Vector2.ZERO, deceleration * delta)


func _process_dead_state(delta: float) -> void:
	velocity = velocity.move_toward(Vector2.ZERO, deceleration * delta)


func _attack() -> void:
	_animated_sprite_2d.play("attack")
	_attack_handled = false
	_attack_timer.start(randf_range(min_attack_cooldown, max_attack_cooldown))


func _die() -> void:
	_animated_sprite_2d.play("die")
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_IN)
	tween.tween_property(_animated_sprite_2d, "modulate", Color(_animated_sprite_2d.modulate, 0.0), 0.5)
	
	var gem: ExperienceGem = preload("uid://bqcg87sjsvh83").instantiate()
	gem.experience = dropped_experience
	gem.global_position = global_position
	get_tree().current_scene.add_child(gem)


func _setup_attack_timer() -> void:
	_attack_timer.one_shot = true
	
	add_child(_attack_timer)


func _setup_raycasts() -> void:
	_avoidance_raycast_left.target_position = Vector2(avoidance_range, 0.0)
	_avoidance_raycast_left.rotation = avoidance_cone_angle / 2.0
	_avoidance_raycast_left.set_collision_mask_value(PLAYER_PHYSICS_LAYER, false)
	_avoidance_raycast_left.set_collision_mask_value(MOBS_PHYSICS_LAYER, true)
	_avoidance_raycast_left.set_collision_mask_value(WALLS_PHYSICS_LAYER, true)
	
	_avoidance_raycast_right.target_position = Vector2(avoidance_range, 0.0)
	_avoidance_raycast_right.rotation = -avoidance_cone_angle / 2.0
	_avoidance_raycast_right.set_collision_mask_value(PLAYER_PHYSICS_LAYER, false)
	_avoidance_raycast_right.set_collision_mask_value(MOBS_PHYSICS_LAYER, true)
	_avoidance_raycast_right.set_collision_mask_value(WALLS_PHYSICS_LAYER, true)
	
	add_child(_avoidance_raycast_left)
	add_child(_avoidance_raycast_right)


func _on_frame_changed() -> void:
	match _animated_sprite_2d.animation:
		"attack":
			if _animated_sprite_2d.frame == 3:
				_attack_audio_player.play()
				_dash()


func _on_animation_finished() -> void:
	match _animated_sprite_2d.animation:
		"attack":
			_transition_to_state(MobState.IDLE)
		"hurt":
			_transition_to_state(MobState.IDLE)
		"die":
			queue_free()


func _set_health(new_health: int) -> void:
	_health = clampi(new_health, 0, max_health)
	if _health <= 0:
		_transition_to_state(MobState.DEAD)


func _dash() -> void:
	var direction := global_position.direction_to(_player.global_position)
	velocity += dash_strength * direction


func _calculate_avoidance_force(raycast: RayCast2D) -> Vector2:
	var avoidance_force := Vector2.ZERO
	
	if raycast.is_colliding():
		var collision_position := raycast.get_collision_point()
		var direction_away_from_obstacle := collision_position.direction_to(raycast.global_position)
		var ray_length := raycast.target_position.length()
		var intensity := 1.0 - collision_position.distance_to(raycast.global_position) / ray_length
		var force := direction_away_from_obstacle * avoidance_strength * intensity
		avoidance_force = force
	
	return avoidance_force


func take_damage(amount: int) -> void:
	_health -= amount
	_hurt_audio_player.play()
	if _health > 0:
		_transition_to_state(MobState.HURT)
