class_name DamageIndicator extends Control

@onready var _label: Label = %Label
@onready var _animation_player: AnimationPlayer = %AnimationPlayer


func _ready() -> void:
	_animation_player.animation_finished.connect(func(_anim_name: String) -> void:
		queue_free()
	)


func display(damage: int) -> void:
	_label.text = str(damage)
	_animation_player.play("display")
