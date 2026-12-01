extends Node

const PLAYER_PHYSICS_LAYER := 1
const MOBS_PHYSICS_LAYER := 2
const WALLS_PHYSICS_LAYER := 3
const PICKUPS_PHYSICS_LAYER := 4

var TEST_LEVEL_SCENE: PackedScene = load("uid://cvox3smxgk4yn")
var MAIN_MENU_SCENE: PackedScene = load("uid://dyi30ei6ga12w")
var SETTINGS_SCENE: PackedScene = load("uid://dyrsdckrg31lh")
var CREDITS_SCENE: PackedScene = load("uid://b3ofv7jwtcm2n")

var _available_upgrades_by_type: Dictionary[UpgradeDatabase.UPGRADE_TYPE, Array] = {}
var _new_upgrade_probability := 0.5

var _hitstop_active := false
var _upgrades_options_per_level := 4

var total_money := 0
var kill_count := 0: set = _set_kill_count
var in_game_money := 0: set = _set_in_game_money

var active_level: Level = null


func _set_in_game_money(value: int) -> void:
	in_game_money = value
	active_level.game_ui.money = in_game_money


func _set_kill_count(value: int) -> void:
	kill_count = value
	active_level.game_ui.kill_count = kill_count


func _fill_available_upgrades() -> void:
	_available_upgrades_by_type.clear()
	
	for upgrade_type in UpgradeDatabase.UPGRADE_TYPE.values():
		var upgrades_of_type: Array[Upgrade] = []
		_available_upgrades_by_type[upgrade_type] = upgrades_of_type
	
	for upgrade in UpgradeDatabase.get_available_upgrades():
		_available_upgrades_by_type[upgrade.upgrade_type].append(upgrade)


func _remove_upgrade_from_available(upgrade: Upgrade) -> void:
	_available_upgrades_by_type[upgrade.upgrade_type].erase(upgrade)


func _process_upgrade_selection(upgrade: Upgrade) -> void:
	if not active_level.player.upgrades_component.has_upgrade(upgrade.upgrade_name):
		active_level.player.upgrades_component.add_upgrade(upgrade)
		active_level.game_ui.add_upgrade(upgrade)
	else:
		active_level.player.upgrades_component.level_up_upgrade(upgrade)
	
	if upgrade.max_level > 0 and upgrade in _available_upgrades_by_type[upgrade.upgrade_type]:
		_remove_upgrade_from_available(upgrade)


func _get_random_upgrade_type(new_upgrades: Dictionary[UpgradeDatabase.UPGRADE_TYPE, Array]) -> UpgradeDatabase.UPGRADE_TYPE:
	var total_probability := 0.0
	for upgrade_type in UpgradeDatabase.upgrade_type_probabilities:
		if not new_upgrades[upgrade_type].is_empty():
			total_probability += UpgradeDatabase.upgrade_type_probabilities[upgrade_type]
	
	var random_type_result := randf() * total_probability
	var probability_sum := 0.0
	for upgrade_type in UpgradeDatabase.upgrade_type_probabilities:
		if not new_upgrades[upgrade_type].is_empty():
			probability_sum += UpgradeDatabase.upgrade_type_probabilities[upgrade_type]
			if random_type_result <= probability_sum:
				return upgrade_type
	
	return UpgradeDatabase.UPGRADE_TYPE.LEFTOVER


func _pop_random_new_upgrade(new_upgrades: Dictionary[UpgradeDatabase.UPGRADE_TYPE, Array]) -> Upgrade:
	var upgrade_type := _get_random_upgrade_type(new_upgrades)
	if upgrade_type == UpgradeDatabase.UPGRADE_TYPE.LEFTOVER:
		return null
	
	new_upgrades[upgrade_type].shuffle()
	return new_upgrades[upgrade_type].pop_front()


func _generate_upgrade_options() -> Dictionary[Upgrade, int]:
	var upgrade_options: Dictionary[Upgrade, int] = {}
	var new_upgrade_candidates: Dictionary[UpgradeDatabase.UPGRADE_TYPE, Array] = {}
	for upgrade_type in _available_upgrades_by_type:
		if upgrade_type != UpgradeDatabase.UPGRADE_TYPE.LEFTOVER:
			new_upgrade_candidates[upgrade_type] = _available_upgrades_by_type[upgrade_type].duplicate()
	var owned_upgrade_candidates: Array[Upgrade] = active_level.player.upgrades_component.get_non_maxed_upgrades()
	var leftover_upgrades: Array[Upgrade] = _available_upgrades_by_type[UpgradeDatabase.UPGRADE_TYPE.LEFTOVER].duplicate()
	
	for index in range(_upgrades_options_per_level):
		var new_upgrade_count := 0
		for upgrade_type in new_upgrade_candidates:
			new_upgrade_count += new_upgrade_candidates[upgrade_type].size()
		
		if new_upgrade_count == 0 and owned_upgrade_candidates.is_empty():
			leftover_upgrades.shuffle()
			var upgrade: Upgrade = leftover_upgrades.pop_front()
			if upgrade != null:
				upgrade_options[upgrade] = 1
		
		elif new_upgrade_count > 0 and owned_upgrade_candidates.is_empty():
			var upgrade := _pop_random_new_upgrade(new_upgrade_candidates)
			if upgrade != null:
				upgrade_options[upgrade] = 1
		
		elif new_upgrade_count == 0 and not owned_upgrade_candidates.is_empty():
			owned_upgrade_candidates.shuffle()
			var upgrade: Upgrade = owned_upgrade_candidates.pop_front()
			if upgrade != null:
				upgrade_options[upgrade] = active_level.player.upgrades_component.get_upgrade_level(upgrade) + 1
		
		else:
			var new_upgrade_random_result := randf()
			if new_upgrade_random_result <= _new_upgrade_probability:
				var upgrade := _pop_random_new_upgrade(new_upgrade_candidates)
				if upgrade != null:
					upgrade_options[upgrade] = 1
			else:
				owned_upgrade_candidates.shuffle()
				var upgrade: Upgrade = owned_upgrade_candidates.pop_front()
				if upgrade != null:
					upgrade_options[upgrade] = active_level.player.upgrades_component.get_upgrade_level(upgrade) + 1
	
	return upgrade_options


func reset_in_game_stats() -> void:
	kill_count = 0
	in_game_money = 0
	_fill_available_upgrades()


func reset_level() -> void:
	reset_in_game_stats()
	active_level.game_ui.reset_ui()
	active_level.restart_level()
	pause_gameplay(false)


func quit_game() -> void:
	get_tree().quit()


func pause_gameplay(paused: bool) -> void:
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
	var upgrades := _generate_upgrade_options()
	if upgrades.size() > 0:
		pause_gameplay(true)
		active_level.game_ui.show_level_up_menu(upgrades)


func process_level_up(selected_upgrade: Upgrade) -> void:
	_process_upgrade_selection(selected_upgrade)
	active_level.game_ui.hide_level_up_menu()
	pause_gameplay(false)
	active_level.player.become_invincible()


func start_game_over() -> void:
	await get_tree().create_timer(2.0).timeout
	active_level.pause_music()
	pause_gameplay(true)
	active_level.game_ui.show_game_over_menu()


func start_victory() -> void:
	active_level.pause_music()
	pause_gameplay(true)
	active_level.game_ui.show_victory_menu()


func start_pause_menu() -> void:
	pause_gameplay(true)
	active_level.game_ui.show_pause_menu()


func end_pause_menu() -> void:
	active_level.game_ui.hide_pause_menu()
	pause_gameplay(false)


func show_tutorial() -> void:
	active_level.game_ui.show_tutorial_window()
	if active_level != null:
		var tutorial_timer := Timer.new()
		tutorial_timer.wait_time = 5.0
		tutorial_timer.one_shot = true
		tutorial_timer.timeout.connect(active_level.game_ui.hide_tutorial_window)
		active_level.add_child(tutorial_timer)
		tutorial_timer.start()


func change_scene(new_scene: PackedScene) -> void:
	pause_gameplay(false)
	get_tree().change_scene_to_packed(new_scene)
