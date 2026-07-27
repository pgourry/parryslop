class_name Upgrade extends Resource

@export var upgrade_type: UpgradeDatabase.UPGRADE_TYPE
@export var upgrade_name: String
@export var upgrade_texture: Texture2D
@export var max_level := 3
@export var level_descriptions: Array[String]
@export var unlocked := false


func apply(_entity: Node2D, _level: int) -> void:
	pass


func get_description(level: int) -> String:
	if level_descriptions.size() == 0:
		return "No description"
	
	if level <= level_descriptions.size() and level > 0:
		return level_descriptions[level - 1]
	else:
		return level_descriptions.back()


func get_level_text(level: int) -> String:
	if max_level > 0 and max_level > level:
		return "Lv %d" % level
	elif level == max_level:
		return "Lv MAX"
	
	return ""
