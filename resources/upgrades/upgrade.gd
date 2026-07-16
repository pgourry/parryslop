class_name Upgrade extends Resource

@export var upgrade_name: String
@export var upgrade_texture: Texture2D
@export var level_descriptions: Array[String]
@export var unlocked := false


func apply(_player: Player) -> void:
	pass
