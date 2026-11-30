extends Control

@onready var _back_button: Button = %BackButton


func _ready() -> void:
	_back_button.pressed.connect(_on_back_button_pressed)


func _on_back_button_pressed() -> void:
	GameManager.change_scene(GameManager.MAIN_MENU_SCENE)
