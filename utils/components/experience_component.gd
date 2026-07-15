class_name ExperienceComponent extends Node

@export var level := 1: set = _set_level

var experience_required := 10: set = _set_experience_required
var experience := 0: set = _set_experience

signal leveled_up


func _ready() -> void:
	await owner.ready
	
	_set_level(level)
	_set_experience(experience)


func _set_experience_required(value: int) -> void:
	experience_required = maxi(1, value)
	
	if owner is Player:
		InGameUI.experience_required = experience_required


func _set_experience(value: int) -> void:
	experience = maxi(0, value)
	
	if experience >= experience_required:
		leveled_up.emit()
	
	if owner is Player:
		InGameUI.experience = experience


func _set_level(value: int) -> void:
	level = value
	experience_required = _calculate_required_experience()
	
	if owner is Player:
		InGameUI.level = level


func _calculate_required_experience() -> int:
	return roundi(pow(level, 1.8) + 4 * level)


func level_up() -> void:
	experience -= experience_required
	level += 1
