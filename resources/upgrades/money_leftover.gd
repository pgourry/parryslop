class_name MoneyLeftover extends Upgrade

@export var money_amount := 100


func apply(_entity: Node2D, _level: int) -> void:
	GameManager.in_game_money += money_amount
