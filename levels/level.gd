extends Node2D

@export var hitstop_time := 0.2
@export var camera_zoom_value := 1.05
@export var camera_zoom_duration := 0.6

@onready var _level_event_timer: LevelEventTimer = %LevelEventTimer
@onready var _player: Player = %Player
@onready var _camera_2d: Camera2D = %Camera2D

var _camera_tween: Tween = null


func _ready() -> void:
	InGameUI.current_time = "00:00"
	
	_player.parried.connect(func(attacker: Node2D) -> void:
		GameManager.create_hitstop(hitstop_time, 3)
		if attacker is Mob:
			zoom_camera(camera_zoom_value, camera_zoom_duration)
		elif attacker is Projectile:
			zoom_camera(camera_zoom_value, camera_zoom_duration / 2.0)
	)
	
	_player.attacked.connect(func(_target: Mob) -> void:
		GameManager.create_hitstop(hitstop_time, 3)
	)
	
	_level_event_timer.time_updated.connect(func(time: String) -> void:
		InGameUI.current_time = time
	)
	
	_level_event_timer.event_triggered.connect(func(commands: Array[LevelCommand]) -> void:
		for command in commands:
			_run_command(command)
	)
	
	_level_event_timer.start()


func _run_command(command: LevelCommand) -> void:
	pass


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
