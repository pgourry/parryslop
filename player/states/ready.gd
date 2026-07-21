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


func handle_hit(attacker: Node2D) -> void:
	var attacker_attack_component: AttackComponent = Components.get_component(attacker, "AttackComponent")
	if player.health_component.invincibility_timer.is_stopped() and attacker_attack_component != null:
		attacker_attack_component.deal_health_damage(player)
		
		if attacker is Projectile:
			attacker.destroy()
	else:
		print("Invincibility frames")
