class_name VictoryMenu extends PanelContainer

@export_range(-80.0, 24.0) var victory_audio_db := 0.0: set = _set_victory_db

@onready var _retry_button: Button = %RetryButton
@onready var _quit_button: Button = %QuitButton
@onready var _kill_count_label: Label = %KillCountLabel
@onready var _money_label: Label = %MoneyLabel
@onready var _victory_audio: AudioStreamPlayer = %VictoryAudio


func _ready() -> void:
	_retry_button.pressed.connect(retry_stage)
	_quit_button.pressed.connect(quit_to_menu)
	_set_victory_db(victory_audio_db)


func _set_victory_db(value: float) -> void:
	victory_audio_db = value
	
	if _victory_audio != null:
		_victory_audio.volume_db = victory_audio_db


func retry_stage() -> void:
	GameManager.reset_level()


func quit_to_menu() -> void:
	GameManager.change_scene(GameManager.MAIN_MENU_SCENE)


func update_values(kill_count: int, money: int) -> void:
	_kill_count_label.text = "x%d" % kill_count
	_money_label.text = "$%d" % money


func play_audio() -> void:
	_victory_audio.play()
