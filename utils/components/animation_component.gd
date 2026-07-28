class_name AnimationComponent extends Node2D

@export var animation_player: AnimationPlayer = null
@export var animation_speed_modifier := 1.0: set = _set_animation_speed


func _ready() -> void:
	assert(animation_player != null, "AnimationComponent requires an associated AnimationPlayer")
	
	_set_animation_speed(animation_speed_modifier)


func _set_animation_speed(value: float) -> void:
	animation_speed_modifier = maxf(0.0, value)
	
	animation_player.speed_scale = animation_speed_modifier


func play(animation_name: String) -> void:
	animation_player.play(animation_name)
