class_name UpgradesContainer extends HBoxContainer

@onready var _upgrade_slots: Array[TextureRect] = [
	%FirstUpgradeTexture,
	%SecondUpgradeTexture,
	%ThirdUpgradeTexture,
	%FourthUpgradeTexture,
	%FifthUpgradeTexture,
	%SixthUpgradeTexture
]


func add_upgrade(upgrade: Upgrade) -> void:
	for upgrade_slot in _upgrade_slots:
		if upgrade_slot.texture == null:
			upgrade_slot.texture = upgrade.upgrade_texture
			return


func remove_upgrade(upgrade: Upgrade) -> void:
	var newly_emptied_slot: TextureRect = null
	for upgrade_slot in _upgrade_slots:
		if newly_emptied_slot != null:
			newly_emptied_slot.texture = upgrade_slot.texture
			upgrade_slot.texture = null
			newly_emptied_slot = upgrade_slot
		
		if upgrade_slot.texture == upgrade.upgrade_texture:
			upgrade_slot.texture = null
			newly_emptied_slot = upgrade_slot


func clear_upgrades() -> void:
	for upgrade_slot in _upgrade_slots:
		upgrade_slot.texture = null
