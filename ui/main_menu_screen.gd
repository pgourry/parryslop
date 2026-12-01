extends Control

@onready var _play_button: Button = %PlayButton
@onready var _settings_button: Button = %SettingsButton
@onready var _credits_button: Button = %CreditsButton
@onready var _quit_button: Button = %QuitButton


func _ready() -> void:
	_play_button.pressed.connect(_on_play_button_pressed)
	
	_settings_button.pressed.connect(_on_settings_button_pressed)
	
	_credits_button.pressed.connect(_on_credits_button_pressed)
	
	_quit_button.pressed.connect(_on_quit_button_pressed)


func _on_play_button_pressed() -> void:
	GameManager.change_scene(GameManager.TEST_LEVEL_SCENE)


func _on_settings_button_pressed() -> void:
	GameManager.change_scene(GameManager.SETTINGS_SCENE)


func _on_credits_button_pressed() -> void:
	GameManager.change_scene(GameManager.CREDITS_SCENE)


func _on_quit_button_pressed() -> void:
	GameManager.quit_game()
