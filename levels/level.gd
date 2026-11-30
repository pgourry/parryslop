class_name Level extends Node2D

@export var level_script: LevelScript

@export_subgroup("BGM")
@export var background_music: AudioStream
@export_range(-80.0, 24.0) var bgm_db := 0.0: set = _set_bgm_db

@export_subgroup("Enemy Spawning")
@export var spawn_point_camera_offset := 32

@export_subgroup("Hit Effects")
@export var hitstop_time := 0.2
@export var camera_zoom_value := 1.05
@export var camera_zoom_duration := 0.6

@onready var _infinite_map: InfiniteMap = %InfiniteMap
@onready var _level_event_timer: LevelEventTimer
@onready var _camera_2d: Camera2D
@onready var _spawning_points: PathFollow2D
@onready var _background_music_player: AudioStreamPlayer

var _camera_tween: Tween = null

var game_ui: MainGameUI
var player: Player


func _ready() -> void:
	GameManager.active_level = self
	
	_setup_game_ui()
	_setup_player()
	_setup_camera()
	_setup_spawning_points()
	_setup_level_event_timer()
	_setup_music_player()
	
	GameManager.reset_in_game_stats()
	GameManager.show_tutorial()


func _physics_process(_delta: float) -> void:
	_infinite_map.check_and_shift_grid(player.global_position)


func _process(_delta: float) -> void:
	if Input.is_action_pressed("pause"):
		GameManager.start_pause_menu()
	


func _run_command(command: LevelCommand) -> void:
	if command is SpawnEnemyCommand:
		var enemy: PackedScene = EnemyDatabase.enemies[command.enemy]
		assert(enemy != null, "Enemy is missing packed scene")
		for index in range(command.amount):
			_spawn_enemy(enemy, command.enemy_level)
	
	elif command is EndLevelCommand:
		GameManager.start_victory()


func _spawn_enemy(enemy: PackedScene, enemy_level: int) -> void:
	_spawning_points.progress_ratio = randf()
	var new_enemy: Node2D = enemy.instantiate()
	new_enemy.global_position = _spawning_points.global_position
	get_tree().current_scene.add_child(new_enemy)
	
	var experience_component: ExperienceComponent = Components.get_component(new_enemy, "ExperienceComponent")
	if experience_component != null:
		experience_component.level = enemy_level


func _set_bgm_db(value: float) -> void:
	bgm_db = value
	
	if _background_music_player != null:
		_background_music_player.volume_db = bgm_db


func _setup_game_ui() -> void:
	game_ui = preload("uid://gxuayruongcq").instantiate()
	add_child(game_ui)
	
	game_ui.current_time = "00:00"


func _setup_player() -> void:
	player = preload("uid://bwfhkx7jgu752").instantiate()
	add_child(player)
	
	player.parry_component.parried.connect(func(attacker: Node2D) -> void:
		GameManager.create_hitstop(hitstop_time, 3)
		if attacker is Projectile:
			zoom_camera(camera_zoom_value, camera_zoom_duration / 2.0)
		else:
			zoom_camera(camera_zoom_value, camera_zoom_duration)
	)
	
	player.attack_component.attacked.connect(func(_target: Node2D) -> void:
		GameManager.create_hitstop(hitstop_time, 3)
	)
	
	player.health_component.died.connect(func() -> void:
		GameManager.start_game_over()
	)
	
	game_ui.max_health = player.health_component.max_health
	player.health_component.max_health_changed.connect(func(value: int) -> void:
		game_ui.max_health = value
	)
	
	game_ui.health = player.health_component.health
	player.health_component.health_changed.connect(func(value: int) -> void:
		game_ui.health = value
	)
	
	game_ui.max_stamina = player.stamina_component.max_stamina
	player.stamina_component.max_stamina_changed.connect(func(value: float) -> void:
		game_ui.max_stamina = value
	)
	
	game_ui.stamina = player.stamina_component.stamina
	player.stamina_component.stamina_changed.connect(func(value: float) -> void:
		game_ui.stamina = value
	)
	
	game_ui.experience_required = player.experience_component.experience_required
	player.experience_component.experience_required_changed.connect(func(value: int) -> void:
		game_ui.experience_required = value
	)
	
	game_ui.experience = player.experience_component.experience
	player.experience_component.experience_changed.connect(func(value: int) -> void:
		game_ui.experience = value
	)
	
	game_ui.level = player.experience_component.level
	player.experience_component.level_changed.connect(func(value: int) -> void:
		game_ui.level = value
	)


func _setup_camera() -> void:
	_camera_2d = Camera2D.new()
	player.add_child(_camera_2d)


func _setup_spawning_points() -> void:
	var path_2d = Path2D.new()
	var camera_dimensions := get_viewport_rect().size
	
	var path_curve = Curve2D.new()
	var offset = camera_dimensions / 2.0
	path_curve.add_point(Vector2(-offset.x - spawn_point_camera_offset, -offset.y - spawn_point_camera_offset))
	path_curve.add_point(Vector2(offset.x + spawn_point_camera_offset, -offset.y - spawn_point_camera_offset))
	path_curve.add_point(Vector2(offset.x + spawn_point_camera_offset, offset.y + spawn_point_camera_offset))
	path_curve.add_point(Vector2(-offset.x - spawn_point_camera_offset, offset.y + spawn_point_camera_offset))
	path_curve.add_point(Vector2(-offset.x - spawn_point_camera_offset, -offset.y - spawn_point_camera_offset))
	path_2d.curve = path_curve
	
	_spawning_points = PathFollow2D.new()
	player.add_child(path_2d)
	path_2d.add_child(_spawning_points)


func _setup_level_event_timer() -> void:
	assert(level_script != null, "Level is missing its LevelScript")
	_level_event_timer = LevelEventTimer.new()
	_level_event_timer.level_events = level_script.generate_level_events()
	
	_level_event_timer.time_updated.connect(func(time: String) -> void:
		game_ui.current_time = time
	)
	
	_level_event_timer.event_triggered.connect(func(commands: Array[LevelCommand]) -> void:
		for command in commands:
			_run_command(command)
	)
	
	add_child(_level_event_timer)
	
	_level_event_timer.start()


func _setup_music_player() -> void:
	_background_music_player = AudioStreamPlayer.new()
	_background_music_player.process_mode = Node.PROCESS_MODE_ALWAYS
	_background_music_player.autoplay = true
	_background_music_player.bus = "Music"
	_background_music_player.volume_db = bgm_db
	
	if background_music != null:
		_background_music_player.stream = background_music
	
	add_child(_background_music_player)


func zoom_camera(zoom_value: float, zoom_duration: float) -> void:
	if _camera_tween != null:
		_camera_tween.kill()
	
	var step_duration := zoom_duration / 3.0
	_camera_tween = create_tween()
	_camera_tween.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART)
	_camera_tween.tween_property(_camera_2d, "zoom", Vector2(zoom_value, zoom_value), step_duration)
	_camera_tween.tween_interval(step_duration)
	_camera_tween.set_ease(Tween.EASE_IN)
	_camera_tween.tween_property(_camera_2d, "zoom", Vector2.ONE, step_duration)


func restart_level() -> void:
	get_tree().reload_current_scene()


func pause_music() -> void:
	var music_tween := create_tween()
	music_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	music_tween.tween_property(_background_music_player, "volume_db", -80.0, 0.5)
	music_tween.tween_callback(_background_music_player.stop)
	music_tween.finished.connect(func() -> void:
		_background_music_player.volume_db = bgm_db
	)
