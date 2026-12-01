class_name PauseMenu extends Control

@onready var _continue_button: Button = %ContinueButton
@onready var _quit_button: Button = %QuitButton
@onready var _settings_button: Button = %SettingsButton
@onready var _pause_panel: PanelContainer = %PausePanel
@onready var _settings_screen: Control = %SettingsScreen


func _ready() -> void:
	_continue_button.pressed.connect(continue_game)
	_settings_button.pressed.connect(show_settings)
	_quit_button.pressed.connect(quit_to_menu)
	
	_settings_screen.back_pressed.connect(hide_settings)


func continue_game() -> void:
	GameManager.end_pause_menu()


func quit_to_menu() -> void:
	GameManager.change_scene(GameManager.MAIN_MENU_SCENE)


func show_settings() -> void:
	_pause_panel.visible = false
	_settings_screen.visible = true


func hide_settings() -> void:
	_settings_screen.visible = false
	_pause_panel.visible = true


func disable_buttons() -> void:
	_continue_button.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_quit_button.mouse_filter = Control.MOUSE_FILTER_IGNORE


func enable_buttons() -> void:
	_continue_button.mouse_filter = Control.MOUSE_FILTER_STOP
	_quit_button.mouse_filter = Control.MOUSE_FILTER_STOP
