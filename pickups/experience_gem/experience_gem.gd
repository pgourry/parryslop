class_name ExperienceGem extends Pickup

@onready var sprite_2d: Sprite2D = %Sprite2D

@export var experience := 8


func _ready() -> void:
	super()
	_set_experience(experience)


func _on_pickup(player: Player) -> void:
	player.experience_component.experience += experience
	super(player)


func _set_experience(value: int) -> void:
	experience = value
	if experience <= 10:
		sprite_2d.modulate = Color("white")
	elif experience <= 20:
		sprite_2d.modulate = Color("green")
	elif experience <= 30:
		sprite_2d.modulate = Color("red")
	else:
		sprite_2d.modulate = Color("purple")
