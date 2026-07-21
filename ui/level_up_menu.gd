class_name LevelUpMenu extends PanelContainer

@onready var _upgrade_buttons_container: VBoxContainer = %UpgradeButtonsContainer


func add_upgrade(upgrade: Upgrade, level: int) -> void:
	var upgrade_button: UpgradeOptionButton = preload("uid://cun3r4mx7dooh").instantiate()
	_upgrade_buttons_container.add_child(upgrade_button)
	upgrade_button.fill_button(upgrade, level)
	upgrade_button.mouse_filter = Control.MOUSE_FILTER_IGNORE
	upgrade_button.pressed.connect(func() -> void:
		GameManager.process_level_up(upgrade)
	)


func clear_upgrades() -> void:
	for upgrade_button in _upgrade_buttons_container.get_children():
		upgrade_button.queue_free()


func disable_buttons() -> void:
	for upgrade_button: Control in _upgrade_buttons_container.get_children():
		upgrade_button.mouse_filter = Control.MOUSE_FILTER_IGNORE


func enable_buttons() -> void:
	for upgrade_button: Control in _upgrade_buttons_container.get_children():
		upgrade_button.mouse_filter = Control.MOUSE_FILTER_STOP
