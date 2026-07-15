class_name LevelUpMenu extends PanelContainer

@onready var _upgrade_buttons_container: VBoxContainer = %UpgradeButtonsContainer


func fill_upgrades(upgrades: Array[Upgrade]) -> void:
	for upgrade in upgrades:
		var upgrade_button: UpgradeOptionButton = preload("uid://cun3r4mx7dooh").instantiate()
		_upgrade_buttons_container.add_child(upgrade_button)
		upgrade_button.upgrade = upgrade
		upgrade_button.pressed.connect(func() -> void:
			GameManager.process_level_up(upgrade)
		)


func clear_upgrades() -> void:
	for upgrade_button in _upgrade_buttons_container.get_children():
		upgrade_button.queue_free()
