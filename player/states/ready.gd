extends PlayerState

var block_cooldown_timer := Timer.new()


func _ready() -> void:
	super()
	
	block_cooldown_timer.one_shot = true
	add_child(block_cooldown_timer)


func enter(previous_state_path: String, _data := {}) -> void:
	if previous_state_path == BLOCKING:
		block_cooldown_timer.start(player.block_cooldown)


func physics_update(delta: float) -> void:
	player.controllable_component.process_movement(delta)
	player.stamina_component.process_stamina_regen(delta)
	
	player.velocity_component.move()
	
	if Input.is_action_pressed("block") and block_cooldown_timer.is_stopped() and player.stamina_component.stamina >= player.min_block_stamina:
		finished.emit(BLOCKING)


func handle_hit(attacker: Node2D, health_damage: int = 0, _stamina_damage: float = 0.0, _push_strength: float = 0.0) -> void:
	if player.health_component.invincibility_timer.is_stopped():
		if attacker is Projectile:
			attacker.destroy()
		player.health_component.take_damage(health_damage)
	else:
		print("Invincibility frames")
