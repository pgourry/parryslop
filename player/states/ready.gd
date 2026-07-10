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
	
	if Input.is_action_pressed("block") and block_cooldown_timer.is_stopped() and player.stamina_component.stamina > 0:
		finished.emit(BLOCKING)
