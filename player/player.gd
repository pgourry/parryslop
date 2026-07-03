class_name Player extends GameEntity

enum PlayerState {
	READY,
	BLOCKING,
	RIPOSTE,
	DEAD
}

@export_subgroup("Stats")
@export var max_block_stamina := 100.0: set = _set_max_block_stamina
@export var damage := 40
@export_subgroup("Parameters")
@export var block_stamina_regen := 0.5
@export var block_cooldown :=  0.2
@export var block_regen_cooldown :=  0.5
@export var parry_time := 0.2
@export var max_parry_chain := 1
@export var damage_invincibility_time := 1.0
@export var hitstop_time := 0.2

@onready var _collision_shape_2d: CollisionShape2D = %CollisionShape2D
@onready var _pickup_range: Area2D = %PickupRange
@onready var _character_sprite: AnimatedSprite2D = %CharacterSprite
@onready var _camera_2d: Camera2D = %Camera2D
@onready var _hitbox: Area2D = %Hitbox
@onready var _block_particles: GPUParticles2D = %BlockParticles
@onready var _block_audio_player: AudioStreamPlayer2D = %BlockAudioPlayer
@onready var _attack_audio_player: AudioStreamPlayer2D = %AttackAudioPlayer
@onready var _health_bar: ProgressBar = %HealthBar
@onready var _stamina_bar: ProgressBar = %StaminaBar

var _current_state: PlayerState = PlayerState.READY
var _level := 1: set = _set_level
var _required_experience := 100: set = _set_required_experience
var _current_parry_time := 0.0
var _parry_chain := 0
var _block_cooldown_timer := Timer.new()
var _block_regen_timer := Timer.new()
var _damage_invincibility_timer := Timer.new()
var _camera_tween: Tween = null

var experience := 0: set = _set_experience
var block_stamina := max_block_stamina: set = _set_block_stamina


func _ready() -> void:
	_setup_timers()
	
	_character_sprite.animation_finished.connect(_on_animation_finished)
	_character_sprite.frame_changed.connect(_on_frame_changed)
	
	_pickup_range.area_entered.connect(func (area: Area2D) -> void:
		if area is Pickup:
			area.target = self
	)
	
	_hitbox.body_entered.connect(func (body: Node2D) -> void:
		if body is Mob:
			body.take_damage(damage)
			GameManager.create_hitstop(hitstop_time, 3)
	)
	
	_set_level(_level)
	_set_required_experience(_required_experience)
	_set_experience(experience)
	_set_max_health(max_health)
	_set_health(max_health)
	_set_max_block_stamina(max_block_stamina)
	_set_block_stamina(max_block_stamina)
	
	_transition_to_state(_current_state)


func _physics_process(delta: float) -> void:
	match _current_state:
		PlayerState.READY:
			_process_ready_state(delta)
		PlayerState.BLOCKING:
			_process_blocking_state(delta)
		PlayerState.RIPOSTE:
			_process_riposte_state(delta)
		PlayerState.DEAD:
			_process_dead_state(delta)
	
	move_and_slide()


func _transition_to_state(new_state: PlayerState) -> void:
	if new_state == _current_state:
		return
	
	var previous_state := _current_state
	_current_state = new_state
	
	match previous_state:
		pass
	
	match _current_state:
		PlayerState.BLOCKING:
			if previous_state != PlayerState.RIPOSTE:
				_parry_chain = 0
			block()
		PlayerState.RIPOSTE:
			riposte()
		PlayerState.DEAD:
			die()


func _process_ready_state(delta: float) -> void:
	_process_movement(delta)
	
	if _block_regen_timer.is_stopped():
		block_stamina += block_stamina_regen
	
	if Input.is_action_pressed("block") and _block_cooldown_timer.is_stopped() and block_stamina > 0:
		_transition_to_state(PlayerState.BLOCKING)


func _process_blocking_state(delta: float) -> void:
	velocity = velocity.move_toward(Vector2.ZERO, deceleration * delta)
	_current_parry_time += delta
	
	if not Input.is_action_pressed("block") or block_stamina <= 0:
		_block_cooldown_timer.start()
		_transition_to_state(PlayerState.READY)


func _process_riposte_state(delta: float) -> void:
	velocity = velocity.move_toward(Vector2.ZERO, deceleration * delta)


func _process_dead_state(delta: float) -> void:
	velocity = velocity.move_toward(Vector2.ZERO, deceleration * delta)


func _process_movement(delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var desired_velocity := speed * direction
	
	var is_moving := direction.length() > 0.0
	if is_moving:
		velocity = velocity.move_toward(desired_velocity, acceleration * delta)
		_character_sprite.play("walk")
		_character_sprite.flip_h = direction.x < 0.0
	else:
		velocity = velocity.move_toward(Vector2.ZERO, deceleration * delta)
		_character_sprite.play("idle")


func _on_frame_changed() -> void:
	match _character_sprite.animation:
		"riposte":
			if _character_sprite.frame == 1:
				_attack_audio_player.play()


func _on_animation_finished() -> void:
	match _character_sprite.animation:
		"riposte":
			if Input.is_action_pressed("block"):
				_transition_to_state(PlayerState.BLOCKING)
			else:
				_transition_to_state(PlayerState.READY)


func _is_vulnerable() -> bool:
	return _damage_invincibility_timer.is_stopped() and _current_state != PlayerState.RIPOSTE


func _set_experience(value: int) -> void:
	if value >= _required_experience:
		experience = value - _required_experience
		_level += 1
	else:
		experience = maxi(0, value)
	
	InGameUI.experience = experience


func _set_required_experience(value: int) -> void:
	_required_experience = value
	InGameUI.experience_required = _required_experience


func _set_level(value: int) -> void:
	_level = value
	InGameUI.level = _level
	_required_experience = _calculate_required_experience(_level)


func _set_max_health(value: int) -> void:
	max_health = value
	_health_bar.max_value = max_health
	InGameUI.max_health = max_health


func _set_health(value: int) -> void:
	health = clampi(value, 0, max_health)
	_health_bar.value = health
	InGameUI.health = health
	
	if health <= 0:
		_transition_to_state(PlayerState.DEAD)


func _set_block_stamina(value: float) -> void:
	block_stamina = clampf(value, 0, max_block_stamina)
	_stamina_bar.value = block_stamina
	InGameUI.stamina = block_stamina
	
	if block_stamina >= max_block_stamina:
		_stamina_bar.visible = false
	else:
		_stamina_bar.visible = true
	
	if block_stamina <= 0:
		_block_regen_timer.start()


func _set_max_block_stamina(value: float) -> void:
	max_block_stamina = value
	_stamina_bar.max_value = max_block_stamina
	InGameUI.max_stamina = max_block_stamina


func _setup_timers() -> void:
	_block_cooldown_timer.one_shot = true
	_block_cooldown_timer.wait_time = block_cooldown
	add_child(_block_cooldown_timer)
	
	_block_regen_timer.one_shot = true
	_block_regen_timer.wait_time = block_regen_cooldown
	add_child(_block_regen_timer)
	
	_damage_invincibility_timer.one_shot = true
	_damage_invincibility_timer.wait_time = damage_invincibility_time
	add_child(_damage_invincibility_timer)


func _setup_ui() -> void:
	_health_bar.max_value = max_health
	_health_bar.value = health
	InGameUI.max_health = max_health
	InGameUI.health = health
	
	_stamina_bar.max_value = max_block_stamina
	_stamina_bar.value = block_stamina
	InGameUI.max_stamina = max_block_stamina
	InGameUI.stamina = block_stamina


func _calculate_required_experience(level: int) -> int:
	return 10 * level


func handle_hit(attacker: Node2D) -> void:
	if _current_state == PlayerState.BLOCKING:
		var hit_direction := global_position.direction_to(attacker.global_position)
		var hit_left := hit_direction.x < 0
		_character_sprite.flip_h = hit_left
		_block_particles.position.x = -absf(_block_particles.position.x) if hit_left else absf(_block_particles.position.x)
		_block_particles.restart()
		
		if _current_parry_time <= parry_time and _parry_chain < max_parry_chain:
			_block_audio_player.stream = preload("uid://1g1w0rukjj1q")
			_block_audio_player.play()
			if attacker is Mob:
				zoom_camera(1.05, 0.6)
				GameManager.create_hitstop(hitstop_time, 3)
				_transition_to_state(PlayerState.RIPOSTE)
			elif attacker is Projectile:
				attacker.deflect(self, false, true)
				zoom_camera(1.05, 0.3)
				GameManager.create_hitstop(hitstop_time, 3)
		else:
			_block_audio_player.stream = preload("uid://chphb6hyo2twl")
			_block_audio_player.play()
			var stamina_damage := 0.0
			var push_strength := 0.0
			if attacker is Mob:
				stamina_damage = attacker.block_damage
				push_strength = attacker.push_strength
			elif attacker is Projectile:
				stamina_damage = attacker.block_damage
				push_strength = attacker.push_strength
				attacker.destroy()
			block_stamina -= stamina_damage
			get_pushed(hit_direction, push_strength)
		
	elif _is_vulnerable():
		var damage_taken := 0
		if attacker is Mob:
			damage_taken = attacker.attack_damage
		elif attacker is Projectile:
			damage_taken = attacker.player_damage
			attacker.destroy()
		take_damage(damage_taken)
	
	else:
		print("Invincibility frames")


func block() -> void:
	_character_sprite.play("block")
	_current_parry_time = 0.0


func riposte() -> void:
	_character_sprite.play("riposte")
	_parry_chain += 1


func take_damage(amount: int) -> void:
	if amount == 0:
		return
	health -= amount
	_damage_invincibility_timer.start()
	print("Took damage")


func get_pushed(hit_direction: Vector2, strength: float) -> void:
	velocity -= hit_direction * strength


func die() -> void:
	_character_sprite.play("die")
	_collision_shape_2d.set_deferred("disabled", true)


func zoom_camera(zoom_value: float, zoom_duration: float) -> void:
	if _camera_tween != null:
		_camera_tween.kill()
	
	var step_duration := zoom_duration / 3.0
	_camera_tween = create_tween()
	_camera_tween.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART)
	_camera_tween.tween_property(_camera_2d, "zoom", Vector2(zoom_value, zoom_value), step_duration)
	_camera_tween.tween_interval(step_duration)
	_camera_tween.set_ease(Tween.EASE_IN)
	_camera_tween.tween_property(_camera_2d, "zoom", Vector2.ONE, step_duration)
