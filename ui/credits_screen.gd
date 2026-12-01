extends Control

@onready var _back_button: Button = %BackButton

signal back_pressed


func _ready() -> void:
	_back_button.pressed.connect(_on_back_button_pressed)


func _on_back_button_pressed() -> void:
	if back_pressed.has_connections():
		back_pressed.emit()
	else:
		GameManager.change_scene(GameManager.MAIN_MENU_SCENE)
