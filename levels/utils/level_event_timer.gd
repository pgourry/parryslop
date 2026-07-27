class_name LevelEventTimer extends Node

@export var level_events: Array[LevelEvent] = []

signal event_triggered(commands: Array[LevelCommand])
signal time_updated(time: String)

var _event_index := 0
var _elapsed_time := 0.0
var _counting := false


func _physics_process(delta: float) -> void:
	if not _counting:
		return
	
	_elapsed_time += delta
	var elapsed_time_seconds := roundi(_elapsed_time)
	
	time_updated.emit(_seconds_to_time(elapsed_time_seconds))
	
	_check_trigger(elapsed_time_seconds)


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


func start() -> void:
	_counting = true
