extends OrcState

@export var health_damage := 10
@export var stamina_damage := 10.0
@export var push_strength := 300.0
@export var min_cooldown := 1.0
@export var max_cooldown := 2.0

var _dashing := false

func _handle_finished() -> void:
	finished.emit(IDLE)


func _handle_hitbox(body: Node2D) -> void:
	if body is Player:
		body.handle_hit(orc, true)


func _dash() -> void:
	var attack_direction := orc.global_position.direction_to(orc.follow_component.target.global_position)
	orc.velocity_component.add_velocity(orc.dash_strength * attack_direction)
	_dashing = true


func enter(_previous_state_path: String, _data := {}) -> void:
	orc.animation_component.play("dash_attack")
	orc.attack_cooldown_timer.start(randf_range(min_cooldown, max_cooldown))
	_dashing = false
	
	orc.hitbox.body_entered.connect(_handle_hitbox)


func exit() -> void:
	orc.hitbox.body_entered.disconnect(_handle_hitbox)
	_dashing = false


func physics_update(delta: float) -> void:
	if not _dashing:
		orc.follow_component.look_at_target()
	orc.velocity_component.decelerate(delta)
	orc.velocity_component.move()
