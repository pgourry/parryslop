class_name StatusEffectComponent extends Node2D

@export var entity_visual: Node2D = null


func apply_effect(effect: StatusEffect.EFFECTS, duration: float) -> void:
	var applied_effects := get_children()
	var status_effect: StatusEffect = null
	for current_effect in applied_effects:
		if current_effect is StatusEffect and current_effect.effect == effect:
			status_effect = current_effect
			break
	
	if status_effect == null:
		match effect:
			StatusEffect.EFFECTS.FEAR:
				status_effect = FearStatusEffect.new()
		
		status_effect.entity = owner
		if entity_visual != null:
			status_effect.entity_visual = entity_visual
		
		add_child(status_effect)
		applied_effects.append(status_effect)
	
	status_effect.duration = duration
