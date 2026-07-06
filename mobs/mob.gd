class_name Mob extends GameEntity

enum MobState {
	IDLE,
	FOLLOWING,
	ATTACKING,
	HURT,
	DEAD
}

@export var _animated_sprite_2d: AnimatedSprite2D = null
@export var _take_damage_audio_player: AudioStreamPlayer2D = null
@export_subgroup("Stats")
@export var attack_damage := 10
@export var block_damage := 10
@export var push_strength := 300.0
@export var dropped_experience := 8
@export_subgroup("Parameters")
@export var attacking_max_radius := 90.0
@export var attacking_min_radius := 70.0
@export var min_attack_cooldown := 1.0
@export var max_attack_cooldown := 2.0
@export var avoidance_range := 50.0
@export_range(0, 180, 0.1, "radians") var avoidance_cone_angle := PI / 2.0
@export var avoidance_strength := 10000.0

var _player: Player = null
var _current_state: MobState = MobState.IDLE
var _attack_timer := Timer.new()
var _avoidance_raycast_left := RayCast2D.new()
var _avoidance_raycast_right := RayCast2D.new()


func _ready() -> void:
	_setup_attack_timer()
	
	_setup_raycasts()
	
	assert(_animated_sprite_2d != null, "No AnimatedSprite2D is defined for Mob")
	_animated_sprite_2d.animation_finished.connect(_on_animation_finished)
	_animated_sprite_2d.frame_changed.connect(_on_frame_changed)
	
	if get_parent().get_node("Player") is Player:
		_player = get_parent().get_node("Player")
	
	_transition_to_state(_current_state)


func _physics_process(delta: float) -> void:
	match _current_state:
		MobState.IDLE:
			_process_idle_state(delta)
		MobState.FOLLOWING:
			_process_following_state(delta)
		MobState.ATTACKING:
			_process_attacking_state(delta)
		MobState.HURT:
			_process_hurt_state(delta)
		MobState.DEAD:
			_process_dead_state(delta)
	
	move_and_slide()


func _transition_to_state(new_state: MobState) -> void:
	var previous_state := _current_state
	_current_state = new_state
	
	match previous_state:
		MobState.IDLE:
			_on_idle_state_exited()
		MobState.FOLLOWING:
			_on_following_state_exited()
		MobState.ATTACKING:
			_on_attacking_state_exited()
		MobState.HURT:
			_on_hurt_state_exited()
		MobState.DEAD:
			_on_dead_state_exited()
	
	match _current_state:
		MobState.IDLE:
			_on_idle_state_entered()
		MobState.FOLLOWING:
			_on_following_state_entered()
		MobState.ATTACKING:
			_on_attacking_state_entered()
		MobState.HURT:
			_on_hurt_state_entered()
		MobState.DEAD:
			_on_dead_state_entered()


func _process_idle_state(delta: float) -> void:
	velocity = velocity.move_toward(Vector2.ZERO, deceleration * delta)
	
	if _player == null:
		return
		
	var distance := global_position.distance_to(_player.global_position)
	if distance < attacking_min_radius or distance > attacking_max_radius:
		_transition_to_state(MobState.FOLLOWING)
	elif _attack_timer.is_stopped():
		_transition_to_state(MobState.ATTACKING)


func _process_following_state(delta: float) -> void:
	if _player == null:
		return
	
	var desired_velocity := _calculate_desired_velocity()
	var avoidance_force := _get_total_avoidance_force()
	
	var distance := global_position.distance_to(_player.global_position)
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


func _process_hurt_state(delta: float) -> void:
	velocity = velocity.move_toward(Vector2.ZERO, deceleration * delta)


func _process_dead_state(delta: float) -> void:
	velocity = velocity.move_toward(Vector2.ZERO, deceleration * delta)


func _on_idle_state_entered() -> void:
	pass


func _on_idle_state_exited() -> void:
	pass


func _on_following_state_entered() -> void:
	pass


func _on_following_state_exited() -> void:
	pass


func _on_attacking_state_entered() -> void:
	_attack_timer.start(randf_range(min_attack_cooldown, max_attack_cooldown))


func _on_attacking_state_exited() -> void:
	pass


func _on_hurt_state_entered() -> void:
	pass


func _on_hurt_state_exited() -> void:
	pass


func _on_dead_state_entered() -> void:
	_drop_experience()
	queue_free()


func _on_dead_state_exited() -> void:
	pass



func _calculate_desired_velocity() -> Vector2:
	var direction := global_position.direction_to(_player.global_position)
	_animated_sprite_2d.flip_h = direction.x < 0.0
	_avoidance_raycast_left.rotation = direction.angle() - avoidance_cone_angle / 2.0
	_avoidance_raycast_right.rotation = direction.angle() + avoidance_cone_angle / 2.0
	
	return speed * direction
	


func _drop_experience() -> void:
	var gem: ExperienceGem = preload("uid://bqcg87sjsvh83").instantiate()
	gem.experience = dropped_experience
	gem.global_position = global_position
	get_tree().current_scene.add_child.call_deferred(gem)


func _setup_attack_timer() -> void:
	_attack_timer.one_shot = true
	add_child(_attack_timer)


func _setup_raycasts() -> void:
	_avoidance_raycast_left.target_position = Vector2(avoidance_range, 0.0)
	_avoidance_raycast_left.rotation = avoidance_cone_angle / 2.0
	_avoidance_raycast_left.set_collision_mask_value(GameManager.PLAYER_PHYSICS_LAYER, false)
	_avoidance_raycast_left.set_collision_mask_value(GameManager.MOBS_PHYSICS_LAYER, true)
	_avoidance_raycast_left.set_collision_mask_value(GameManager.WALLS_PHYSICS_LAYER, true)
	
	_avoidance_raycast_right.target_position = Vector2(avoidance_range, 0.0)
	_avoidance_raycast_right.rotation = -avoidance_cone_angle / 2.0
	_avoidance_raycast_right.set_collision_mask_value(GameManager.PLAYER_PHYSICS_LAYER, false)
	_avoidance_raycast_right.set_collision_mask_value(GameManager.MOBS_PHYSICS_LAYER, true)
	_avoidance_raycast_right.set_collision_mask_value(GameManager.WALLS_PHYSICS_LAYER, true)
	
	add_child(_avoidance_raycast_left)
	add_child(_avoidance_raycast_right)


func _on_frame_changed() -> void:
	pass


func _on_animation_finished() -> void:
	pass


func _set_health(new_health: int) -> void:
	health = clampi(new_health, 0, max_health)
	if health <= 0:
		_transition_to_state(MobState.DEAD)


func _get_total_avoidance_force() -> Vector2:
	return _calculate_avoidance_force(_avoidance_raycast_left) + _calculate_avoidance_force(_avoidance_raycast_right)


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
	health -= amount
	
	var damage_indicator: DamageIndicator = preload("uid://2i0x1nj6lcx8").instantiate()
	add_child(damage_indicator)
	damage_indicator.display(amount)
	
	if _take_damage_audio_player != null:
		_take_damage_audio_player.play()
	if health > 0:
		_transition_to_state(MobState.HURT)
