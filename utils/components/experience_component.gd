class_name ExperienceComponent extends Node

@export var level := 1: set = _set_level

var experience_required := 10: set = _set_experience_required
var experience := 0: set = _set_experience

signal experience_required_changed(value: int)
signal experience_changed(value: int)
signal level_changed(value: int)
signal leveled_up


func _ready() -> void:
	await owner.ready
	
	_set_level(level)
	_set_experience(experience)
	
	if not owner is Player:
		set_physics_process(false)


func _physics_process(_delta: float) -> void:
	check_level_up()


func _set_experience_required(value: int) -> void:
	experience_required = maxi(1, value)
	
	experience_required_changed.emit(experience_required)


func _set_experience(value: int) -> void:
	experience = maxi(0, value)
	
	experience_changed.emit(experience)


func _set_level(value: int) -> void:
	var previous_level := level
	level = value
	experience_required = _calculate_required_experience()
	
	level_changed.emit(level)
	
	if level > previous_level:
		leveled_up.emit()


func _calculate_required_experience() -> int:
	return roundi(pow(level, 1.8) + 4 * level)


func check_level_up() -> void:
	if experience >= experience_required:
		experience -= experience_required
		level += 1
