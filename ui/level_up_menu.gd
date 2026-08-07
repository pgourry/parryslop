class_name LevelUpMenu extends PanelContainer

@export_range(-80.0, 24.0) var level_up_sound_db := 0.0: set = _set_sound_db

@onready var _upgrade_buttons_container: VBoxContainer = %UpgradeButtonsContainer
@onready var _level_up_audio: AudioStreamPlayer = %LevelUpAudio


func _ready() -> void:
	_set_sound_db(level_up_sound_db)


func _set_sound_db(value: float) -> void:
	level_up_sound_db = value
	
	if _level_up_audio != null:
		_level_up_audio.volume_db = level_up_sound_db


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


func play_audio() -> void:
	_level_up_audio.play()
