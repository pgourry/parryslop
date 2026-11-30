class_name PauseMenu extends PanelContainer

@onready var _continue_button: Button = %ContinueButton
@onready var _quit_button: Button = %QuitButton


func _ready() -> void:
	_continue_button.pressed.connect(continue_game)
	_quit_button.pressed.connect(quit_to_menu)


func continue_game() -> void:
	GameManager.end_pause_menu()


func quit_to_menu() -> void:
	GameManager.change_scene(GameManager.MAIN_MENU_SCENE)


func disable_buttons() -> void:
	_continue_button.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_quit_button.mouse_filter = Control.MOUSE_FILTER_IGNORE


func enable_buttons() -> void:
	_continue_button.mouse_filter = Control.MOUSE_FILTER_STOP
	_quit_button.mouse_filter = Control.MOUSE_FILTER_STOP
