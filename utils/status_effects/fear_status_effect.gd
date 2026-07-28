class_name FearStatusEffect extends StatusEffect

@export var speed_modifier := 0.5

var _previous_modulate: Color = Color("white")


func _ready() -> void:
	effect = EFFECTS.FEAR
	_previous_modulate = entity.modulate
	entity.modulate = Color("blue")
	
	var entity_animation_component: AnimationComponent = Components.get_component(entity, "AnimationComponent")
	if entity_animation_component != null:
		entity_animation_component.animation_speed_modifier -= speed_modifier
	
	var entity_velocity_component: VelocityComponent = Components.get_component(entity, "VelocityComponent")
	if entity_velocity_component != null:
		entity_velocity_component.speed_modifier -= speed_modifier


func remove_effect() -> void:
	entity.modulate = _previous_modulate
	
	var entity_animation_component: AnimationComponent = Components.get_component(entity, "AnimationComponent")
	if entity_animation_component != null:
		entity_animation_component.animation_speed_modifier += speed_modifier
	
	var entity_velocity_component: VelocityComponent = Components.get_component(entity, "VelocityComponent")
	if entity_velocity_component != null:
		entity_velocity_component.speed_modifier += speed_modifier
	
	super()
