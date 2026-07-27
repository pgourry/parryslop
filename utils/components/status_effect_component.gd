class_name StatusEffectComponent extends Node2D

var applied_effects: Array[StatusEffect] = []


func apply_effect(effect: StatusEffect.EFFECTS, duration: float) -> void:
	var status_effect: StatusEffect = null
	for current_effect in applied_effects:
		if current_effect.effect == effect:
			status_effect = current_effect
			break
	
	if status_effect == null:
		match effect:
			StatusEffect.EFFECTS.FEAR:
				status_effect = FearStatusEffect.new()
		
		status_effect.entity = owner
		add_child(status_effect)
	
	status_effect.duration = duration
