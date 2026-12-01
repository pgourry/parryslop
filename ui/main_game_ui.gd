class_name MainGameUI extends CanvasLayer

@export var experience_update_speed := 5.0
@export var health_update_speed := 2.0
@export var stamina_update_speed := 2.0
@export var level_up_menu_slide_speed := 2000.0
@export var fade_speed := 10.0

@onready var _fade_panel: Panel = %FadePanel
@onready var _experience_bar: ProgressBar = %ExperienceBar
@onready var _level_label: Label = %LevelLabel
@onready var _health_bar: ProgressBar = %HealthBar
@onready var _health_label: Label = %HealthLabel
@onready var _max_health_label: Label = %MaxHealthLabel
@onready var _stamina_bar: ProgressBar = %StaminaBar
@onready var _stamina_label: Label = %StaminaLabel
@onready var _max_stamina_label: Label = %MaxStaminaLabel
@onready var _time_label: Label = %TimeLabel
@onready var _money_label: Label = %MoneyLabel
@onready var _kill_count_label: Label = %KillCountLabel
@onready var _level_up_menu: LevelUpMenu = %LevelUpMenu
@onready var _game_over_menu: GameOverMenu = %GameOverMenu
@onready var _victory_menu: VictoryMenu = %VictoryMenu
@onready var _pause_menu: PauseMenu = %PauseMenu
@onready var _tutorial_window: Control = %TutorialWindow
@onready var _skills_container: UpgradesContainer = %SkillsContainer
@onready var _items_container: UpgradesContainer = %ItemsContainer
@onready var _level_up_particles: CPUParticles2D = %LevelUpParticles
@onready var _level_up_particles_2: CPUParticles2D = %LevelUpParticles2

var _experience_tween: Tween = null
var _health_tween: Tween = null
var _stamina_tween: Tween = null
var _level_up_menu_tween: Tween = null
var _pause_menu_tween: Tween = null
var _fade_tween: Tween = null
var _leveled_up := false

var experience_required := 100: set = _set_experience_required
var experience := 0: set = _set_experience
var level := 1: set = _set_level
var max_health := 100: set = _set_max_health
var health := max_health: set = _set_health
var max_stamina := 100.0: set = _set_max_stamina
var stamina := max_stamina: set = _set_stamina
var current_time := "00:00": set = _set_time
var money := 0: set = _set_money
var kill_count := 0: set = _set_kill_count


func _set_experience(value: int) -> void:
	experience = clampi(value, 0, experience_required)
	
	if _experience_tween != null:
		_experience_tween.kill()
	_experience_tween = create_tween()
	_experience_tween.set_ignore_time_scale(true)
	
	var update_duration := 0.0
	if experience > _experience_bar.value:
		update_duration = (experience - _experience_bar.value) / (experience_update_speed * _experience_bar.max_value)
	
	_experience_tween.tween_property(_experience_bar, "value", experience, update_duration)


func _set_experience_required(value: int) -> void:
	experience_required = value
	_experience_bar.max_value = experience_required


func _set_level(value: int) -> void:
	level = value
	_level_label.text = "Lv %d" % level
	_leveled_up = true


func _set_health(value: int) -> void:
	health = clampi(value, 0, max_health)
	
	_health_label.text = str(health)
	
	if _health_tween != null:
		_health_tween.kill()
	_health_tween = create_tween()
	_health_tween.set_ignore_time_scale(true)
	var update_duration = absf(health - _health_bar.value) / (health_update_speed * _health_bar.max_value)
	_health_tween.tween_property(_health_bar, "value", health, update_duration)


func _set_max_health(value: int) -> void:
	max_health = value
	_health_bar.max_value = max_health
	_max_health_label.text = str(max_health)


func _set_stamina(value: float) -> void:
	stamina = clampf(value, 0.0, max_stamina)
	_stamina_label.text = str(int(stamina))
	
	if _stamina_tween != null:
		_stamina_tween.kill()
	_stamina_tween = create_tween()
	_stamina_tween.set_ignore_time_scale(true)
	var update_duration := absf(stamina - _stamina_bar.value) / (stamina_update_speed * _stamina_bar.max_value)
	_stamina_tween.tween_property(_stamina_bar, "value", stamina, update_duration)


func _set_max_stamina(value: float) -> void:
	max_stamina = value
	_stamina_bar.max_value = max_stamina
	_max_stamina_label.text = str(int(max_health))


func _set_time(value: String) -> void:
	current_time = value
	_time_label.text = value


func _set_money(value: int) -> void:
	money = value
	_money_label.text = "$" + str(money)


func _set_kill_count(value: int) -> void:
	kill_count = value
	_kill_count_label.text = "x" + str(kill_count)


func _emit_level_up_particles(active: bool) -> void:
	_level_up_particles.restart()
	_level_up_particles.emitting = active
	_level_up_particles_2.restart()
	_level_up_particles_2.emitting = active


func show_level_up_menu(upgrades: Dictionary[Upgrade, int]) -> void:
	if _level_up_menu_tween != null:
		_level_up_menu_tween.kill()
	
	fade_ui(true)
	
	_level_up_menu.clear_upgrades()
	for upgrade in upgrades:
		_level_up_menu.add_upgrade(upgrade, upgrades[upgrade])
	
	var center_position := (get_viewport().get_visible_rect().size.x - _level_up_menu.size.x) / 2.0
	var slide_duration := absf(_level_up_menu.position.x - center_position) / level_up_menu_slide_speed
	_level_up_menu.visible = true
	_level_up_menu_tween = create_tween()
	_level_up_menu_tween.set_ignore_time_scale(true)
	_level_up_menu_tween.finished.connect(func() -> void:
		_level_up_menu.enable_buttons()
	)
	_level_up_menu_tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_level_up_menu_tween.tween_property(_level_up_menu, "position:x", center_position, slide_duration)
	
	_level_up_menu.play_audio()
	_emit_level_up_particles(true)


func hide_level_up_menu() -> void:
	if _level_up_menu_tween != null:
		_level_up_menu_tween.kill()
	
	_level_up_menu.disable_buttons()
	
	_level_up_menu.visible = false
	
	var offscreen_position := get_viewport().get_visible_rect().size.x + _level_up_menu.size.x / 2.0
	_level_up_menu.position.x = offscreen_position
	
	_emit_level_up_particles(false)
	fade_ui(false)


func add_upgrade(upgrade: Upgrade) -> void:
	if upgrade.upgrade_type == UpgradeDatabase.UPGRADE_TYPE.SKILL:
		_skills_container.add_upgrade(upgrade)
	elif upgrade.upgrade_type == UpgradeDatabase.UPGRADE_TYPE.ITEM:
		_items_container.add_upgrade(upgrade)


func clear_upgrades() -> void:
	_skills_container.clear_upgrades()
	_items_container.clear_upgrades()


func show_game_over_menu() -> void:
	_game_over_menu.visible = true
	
	var tween := create_tween()
	tween.set_ignore_time_scale(true)
	tween.set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_IN)
	
	var duration := 1.0 / fade_speed
	tween.tween_property(_game_over_menu, "modulate:a", 1.0, duration)
	
	fade_ui(true)
	
	_game_over_menu.play_audio()


func hide_game_over_menu() -> void:
	_game_over_menu.visible = false
	_game_over_menu.modulate.a = 0.0
	
	fade_ui(false)


func show_victory_menu() -> void:
	_victory_menu.update_values(kill_count, money)
	_victory_menu.visible = true
	
	var tween := create_tween()
	tween.set_ignore_time_scale(true)
	tween.set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_IN)
	
	var duration := 1.0 / fade_speed
	tween.tween_property(_victory_menu, "modulate:a", 1.0, duration)
	
	fade_ui(true)
	
	_victory_menu.play_audio()


func hide_victory_menu() -> void:
	_victory_menu.visible = false
	_victory_menu.modulate.a = 0.0
	
	fade_ui(false)


func show_pause_menu() -> void:
	if _pause_menu_tween != null:
		_pause_menu_tween.kill()
	
	_pause_menu.visible = true
	
	_pause_menu_tween = create_tween()
	_pause_menu_tween.set_ignore_time_scale(true)
	_pause_menu_tween.set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_IN)
	
	_pause_menu_tween.finished.connect(func() -> void:
		_pause_menu.enable_buttons()
	)
	
	var duration := 1.0 / fade_speed
	_pause_menu_tween.tween_property(_pause_menu, "modulate:a", 1.0, duration)
	
	fade_ui(true)


func hide_pause_menu() -> void:
	if _pause_menu_tween != null:
		_pause_menu_tween.kill()
	
	_pause_menu.disable_buttons()
	
	_pause_menu.visible = false
	_pause_menu.modulate.a = 0.0
	
	fade_ui(false)


func show_tutorial_window() -> void:
	_tutorial_window.visible = true
	
	var tween := create_tween()
	tween.set_ignore_time_scale(true)
	tween.set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_IN)
	
	var duration := 1.0 / fade_speed
	tween.tween_property(_tutorial_window, "modulate:a", 1.0, duration)


func hide_tutorial_window() -> void:
	var tween := create_tween()
	tween.set_ignore_time_scale(true)
	tween.set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_IN)
	tween.finished.connect( func() -> void:
		_tutorial_window.visible = false
	)
	
	var duration := 1.0 / fade_speed
	tween.tween_property(_tutorial_window, "modulate:a", 0.0, duration)


func fade_ui(fade: bool) -> void:
	if _fade_tween != null:
		_fade_tween.kill()
	
	_fade_tween = create_tween()
	_fade_tween.set_ignore_time_scale(true)
	
	var target_alpha := 1.0 if fade else 0.0
	var duration := absf(_fade_panel.modulate.a - target_alpha) / fade_speed
	_fade_tween.tween_property(_fade_panel, "modulate:a", target_alpha, duration)


func reset_ui() -> void:
	hide_level_up_menu()
	hide_game_over_menu()
	hide_victory_menu()
	clear_upgrades()
