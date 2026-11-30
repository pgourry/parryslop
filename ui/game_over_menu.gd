class_name GameOverMenu extends PanelContainer

@export_range(-80.0, 24.0) var game_over_audio_db := 0.0: set = _set_game_over_db

@onready var _retry_button: Button = %RetryButton
@onready var _quit_button: Button = %QuitButton
@onready var _game_over_audio: AudioStreamPlayer = %GameOverAudio


func _ready() -> void:
	_retry_button.pressed.connect(retry_stage)
	_quit_button.pressed.connect(quit_to_menu)
	_set_game_over_db(game_over_audio_db)


func _set_game_over_db(value: float) -> void:
	game_over_audio_db = value
	
	if _game_over_audio != null:
		_game_over_audio.volume_db = game_over_audio_db


func retry_stage() -> void:
	GameManager.reset_level()


func quit_to_menu() -> void:
	GameManager.change_scene(GameManager.MAIN_MENU_SCENE)


func play_audio() -> void:
	_game_over_audio.play()
