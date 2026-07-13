class_name ExperienceComponent extends Node

@export var level := 1: set = _set_level

var experience_required := 100: set = _set_experience_required
var experience := 0: set = _set_experience

signal leveled_up


func _ready() -> void:
	await owner.ready
	
	_set_experience(experience)
	_set_level(level)


func _set_experience_required(value: int) -> void:
	experience_required = value
	
	if owner is Player:
		InGameUI.experience_required = experience_required


func _set_experience(value: int) -> void:
	if value >= experience_required:
		experience = value - experience_required
		level += 1
		leveled_up.emit()
	else:
		experience = maxi(0, value)
	
	if owner is Player:
		InGameUI.experience = experience


func _set_level(value: int) -> void:
	level = value
	experience_required = _calculate_required_experience()
	
	if owner is Player:
		InGameUI.level = level


func _calculate_required_experience() -> int:
	return 10 * level
