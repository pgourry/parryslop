extends Control

@onready var _play_button: Button = %PlayButton
@onready var _upgrades_button: Button = %UpgradesButton
@onready var _settings_button: Button = %SettingsButton
@onready var _credits_button: Button = %CreditsButton
@onready var _quit_button: Button = %QuitButton

var _character_select_scene := preload("uid://h3vlqlm3yssm")


func _ready() -> void:
	_play_button.pressed.connect(_on_play_button_pressed)
	
	_upgrades_button.pressed.connect(_on_upgrades_button_pressed)
	
	_settings_button.pressed.connect(_on_settings_button_pressed)
	
	_credits_button.pressed.connect(_on_credits_button_pressed)
	
	_quit_button.pressed.connect(_on_quit_button_pressed)


func _on_play_button_pressed() -> void:
	get_tree().change_scene_to_packed(_character_select_scene)


func _on_upgrades_button_pressed() -> void:
	pass


func _on_settings_button_pressed() -> void:
	pass


func _on_credits_button_pressed() -> void:
	pass


func _on_quit_button_pressed() -> void:
	GameManager.quit_game()
