class_name AttackUpgrade extends Upgrade

@export var damage_increase := 5


func apply(player: Player, _level: int) -> void:
	player.damage += damage_increase
