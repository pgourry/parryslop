class_name UpgradeOptionButton extends Button

@export var upgrade: Upgrade = null: set = _set_upgrade
@export var level := 1

@onready var _upgrade_name_label: Label = %UpgradeNameLabel
@onready var _upgrade_level_label: Label = %UpgradeLevelLabel
@onready var _upgrade_texture: TextureRect = %UpgradeTexture
@onready var _upgrade_description_label: RichTextLabel = %UpgradeDescriptionLabel



func _ready() -> void:
	if upgrade != null:
		_set_upgrade(upgrade)


func _set_upgrade(value: Upgrade) -> void:
	upgrade = value
	
	if upgrade.upgrade_texture != null:
		_upgrade_texture.texture = upgrade.upgrade_texture
	
	if upgrade.upgrade_name != null:
		_upgrade_name_label.text = upgrade.upgrade_name
	
	_upgrade_level_label.text = "Lv %d" % level
	
	var description = "No description"
	if level > 0 and level <= upgrade.level_descriptions.size():
		description = upgrade.level_descriptions[level - 1]
	_upgrade_description_label.text = description
	
