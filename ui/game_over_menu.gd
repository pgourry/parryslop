class_name GameOverMenu extends PanelContainer

@onready var retry_button: Button = %RetryButton
@onready var quit_button: Button = %QuitButton


func _ready() -> void:
	retry_button.pressed.connect(retry_stage)
	quit_button.pressed.connect(quit_game)


func retry_stage() -> void:
	GameManager.reset_level()


func quit_game() -> void:
	GameManager.quit_game()
