class_name StatusEffect extends Node2D

enum EFFECTS {
	FEAR
}

@export var duration := 10.0

var effect: EFFECTS
var entity: Node2D = null
var entity_visual: Node2D = null

func _physics_process(delta: float) -> void:
	duration -= delta
	
	if duration <= 0.0:
		remove_effect()


func remove_effect() -> void:
	queue_free()
