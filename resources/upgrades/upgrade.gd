class_name Upgrade extends Resource

@export var upgrade_type: UpgradeDatabase.UPGRADE_TYPE
@export var upgrade_name: String
@export var upgrade_texture: Texture2D
@export var max_level := 3
@export var level_descriptions: Array[String]
@export var unlocked := false


func apply(_player: Player, _level: int) -> void:
	pass


func get_description(level: int) -> String:
	if level <= level_descriptions.size() and level > 0:
		return level_descriptions[level - 1]
	
	return "No description"


func get_level_text(level: int) -> String:
	if max_level > 0:
		return "Lv %d" % level
	
	return ""
