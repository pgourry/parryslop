extends Node

const PLAYER_PHYSICS_LAYER := 1
const MOBS_PHYSICS_LAYER := 2
const WALLS_PHYSICS_LAYER := 3
const PICKUPS_PHYSICS_LAYER := 4

var _upgrade_probabilities: Dictionary[UpgradeDatabase.UPGRADE_TYPE, float] = {
	UpgradeDatabase.UPGRADE_TYPE.WEAPON: 0.45,
	UpgradeDatabase.UPGRADE_TYPE.ITEM: 0.45,
	UpgradeDatabase.UPGRADE_TYPE.STAT: 0.1
}
var _available_upgrades: Dictionary[UpgradeDatabase.UPGRADE_TYPE, Array] = {}

var _hitstop_active := false
var _upgrades_options_per_level := 4

var total_money := 0
var kill_count := 0: set = _set_kill_count
var in_game_money := 0: set = _set_in_game_money

var active_level: Level = null


func _set_in_game_money(value: int) -> void:
	in_game_money = value
	InGameUI.money = in_game_money


func _set_kill_count(value: int) -> void:
	kill_count = value
	InGameUI.kill_count = kill_count


func _generate_upgrade_list() -> Array[Upgrade]:
	var upgrades: Array[Upgrade] = []
	for index in range(_upgrades_options_per_level):
		var upgrade := UpgradeDatabase.pop_random_upgrade(_upgrade_probabilities, _available_upgrades)
		if upgrade != null:
			upgrades.append(upgrade)
	
	return upgrades


func reset_in_game_stats() -> void:
	_available_upgrades = UpgradeDatabase.get_all_available_upgrades()
	kill_count = 0
	in_game_money = 0


func reset_level() -> void:
	reset_in_game_stats()
	active_level.restart_level()


func pause_game(paused: bool) -> void:
	get_tree().paused = paused


func create_hitstop(duration: float, strength: float) -> void:
	if not _hitstop_active:
		get_tree().create_timer(duration, false, false, true).timeout.connect(func() -> void:
			Engine.time_scale = 1.0
			_hitstop_active = false
		)
		Engine.time_scale = 1.0 / strength
		_hitstop_active = true


func start_level_up() -> void:
	var upgrades := _generate_upgrade_list()
	if upgrades.size() > 0:
		pause_game(true)
		InGameUI.show_level_up_menu(upgrades)
	else:
		active_level.player.experience_component.level_up()


func process_level_up(selected_upgrade: Upgrade) -> void:
	active_level.player.apply_upgrade(selected_upgrade)
	InGameUI.hide_level_up_menu()
	pause_game(false)
	
	active_level.player.experience_component.level_up()
