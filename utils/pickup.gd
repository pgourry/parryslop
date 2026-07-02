class_name Pickup extends Area2D

@export var fly_speed := 300.0
@export var acceleration := 1000.0

var _velocity := Vector2.ZERO

var target: Node2D = null


func _ready() -> void:
	body_entered.connect(func (body: Node2D) -> void:
		if body is Player:
			_on_pickup(body)
)


func _physics_process(delta: float) -> void:
	if target != null:
		var direction := global_position.direction_to(target.global_position)
		var desired_velocity := fly_speed * direction
		_velocity = _velocity.move_toward(desired_velocity, acceleration * delta)
		
	global_position += _velocity * delta


func _on_pickup(_player: Player) -> void:
	queue_free()
