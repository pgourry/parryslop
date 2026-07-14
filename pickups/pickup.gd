class_name Pickup extends Area2D

@export var fly_speed := 300.0
@export var acceleration := 1000.0
@export var min_spawn_distance := 40.0
@export var max_spawn_distance := 80.0

var _velocity := Vector2.ZERO
var _tween: Tween = null

var target: Node2D = null: set = _set_target


func _ready() -> void:
	body_entered.connect(func (body: Node2D) -> void:
		if body is Player:
			_on_pickup(body)
	)
	
	var random_angle := randf_range(0.0, TAU)
	var jump_distance := randf_range(min_spawn_distance, max_spawn_distance)
	var target_global_position := Vector2.from_angle(random_angle) * jump_distance + global_position
	
	_tween = create_tween()
	_tween.set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	
	_tween.tween_property(self, "global_position", target_global_position, 0.5)


func _physics_process(delta: float) -> void:
	if target != null:
		var direction := global_position.direction_to(target.global_position)
		var desired_velocity := fly_speed * direction
		_velocity = _velocity.move_toward(desired_velocity, acceleration * delta)
		
	global_position += _velocity * delta


func _on_pickup(_player: Player) -> void:
	queue_free()


func _set_target(value: Node2D) -> void:
	target = value
	
	if _tween != null:
		_tween.kill()
