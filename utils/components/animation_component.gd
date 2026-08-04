class_name AnimationComponent extends Node2D

@export var entity_sprite: AnimatedSprite2D = null
@export var animation_player: AnimationPlayer = null
@export var animation_speed_modifier := 1.0: set = _set_animation_speed

var _effect_tween: Tween = null


func _ready() -> void:
	assert(animation_player != null, "AnimationComponent requires an associated AnimationPlayer")
	
	_set_animation_speed(animation_speed_modifier)


func _set_animation_speed(value: float) -> void:
	animation_speed_modifier = maxf(0.0, value)
	
	animation_player.speed_scale = animation_speed_modifier


func play(animation_name: String) -> void:
	animation_player.play(animation_name)


func add_fading_effect() -> void:
	if entity_sprite == null:
		return
	
	print("Add")
	if _effect_tween != null:
		_effect_tween.kill()
	
	_effect_tween = create_tween().set_loops().set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_IN)
	_effect_tween.tween_property(entity_sprite, "modulate:a", 0.3, 0.2)
	_effect_tween.tween_property(entity_sprite, "modulate:a", 0.8, 0.2)


func remove_fading_effect() -> void:
	if _effect_tween != null:
		print("Remove")
		_effect_tween.kill()
		entity_sprite.modulate.a = 1.0
