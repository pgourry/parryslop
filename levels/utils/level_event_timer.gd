class_name LevelEventTimer extends Node

@export var level_events: Array[LevelEvent] = []

@onready var _timer: Timer = Timer.new()

signal event_triggered(commands: Array[LevelCommand])
signal time_updated(time: String)

var _start_time := 0.0
var _event_index := 0


func _ready() -> void:
	_setup_timer()


func _count() -> void:
	var current_time := roundi(Time.get_unix_time_from_system() - _start_time)
	time_updated.emit(_seconds_to_time(current_time))
	
	_check_trigger(current_time)


func _check_trigger(current_time: int) -> void:
	if _event_index < level_events.size() and level_events[_event_index].trigger_time <= current_time:
		event_triggered.emit(level_events[_event_index].commands)
		_event_index += 1
		_check_trigger(current_time)


func _seconds_to_time(total_seconds: int) -> String:
	var minutes_text := str(int(total_seconds / 60.0))
	if minutes_text.length() < 2:
		minutes_text = "0" + minutes_text
	var seconds_text := str(total_seconds % 60)
	if seconds_text.length() < 2:
		seconds_text = "0" + seconds_text
	return "%s:%s" % [minutes_text, seconds_text]


func _setup_timer() -> void:
	_timer.timeout.connect(_count)
	add_child(_timer)


func start() -> void:
	_start_time = Time.get_unix_time_from_system()
	_timer.start()
