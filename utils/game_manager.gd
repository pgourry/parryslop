extends Node

const PLAYER_PHYSICS_LAYER := 1
const MOBS_PHYSICS_LAYER := 2
const WALLS_PHYSICS_LAYER := 3
const PICKUPS_PHYSICS_LAYER := 4

var hitstop_active := false

var total_money := 0
var kill_count := 0: set = _set_kill_count
var in_game_money := 0: set = _set_in_game_money


func _set_in_game_money(value: int) -> void:
	in_game_money = value
	InGameUI.money = in_game_money


func _set_kill_count(value: int) -> void:
	kill_count = value
	InGameUI.kill_count = kill_count


func reset_game() -> void:
	kill_count = 0
	in_game_money = 0


func create_hitstop(duration: float, strength: float) -> void:
	if not hitstop_active:
		get_tree().create_timer(duration, false, false, true).timeout.connect(func() -> void:
			Engine.time_scale = 1.0
			hitstop_active = false
		)
		Engine.time_scale = 1.0 / strength
		hitstop_active = true
