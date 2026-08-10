extends Control

@onready var w_key: AnimatedSprite2D = %WKey
@onready var a_key: AnimatedSprite2D = %AKey
@onready var s_key: AnimatedSprite2D = %SKey
@onready var d_key: AnimatedSprite2D = %DKey
@onready var space_bar: AnimatedSprite2D = %SpaceBar


func _ready() -> void:
	w_key.play("default")
	a_key.play("default")
	s_key.play("default")
	d_key.play("default")
	space_bar.play("default")
