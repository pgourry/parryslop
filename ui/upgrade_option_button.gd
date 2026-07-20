class_name UpgradeOptionButton extends Button

@onready var _upgrade_name_label: Label = %UpgradeNameLabel
@onready var _upgrade_level_label: Label = %UpgradeLevelLabel
@onready var _upgrade_texture: TextureRect = %UpgradeTexture
@onready var _upgrade_description_label: RichTextLabel = %UpgradeDescriptionLabel


func fill_button(upgrade: Upgrade, level: int) -> void:
	if upgrade.upgrade_texture != null:
		_upgrade_texture.texture = upgrade.upgrade_texture
	
	if upgrade.upgrade_name != null:
		_upgrade_name_label.text = upgrade.upgrade_name
	
	_upgrade_description_label.text = upgrade.get_description(level)
	_upgrade_level_label.text = upgrade.get_level_text(level)
	
