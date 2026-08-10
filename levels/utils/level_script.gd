class_name LevelScript extends Resource

@export var level_script: Array[String] = []

var _level_commands: Array[String] = [
	"spawn",
	"end"
]

var _enemies: Dictionary[String, EnemyDatabase.ENEMY] = {
	"orc": EnemyDatabase.ENEMY.ORC,
	"skeleton_archer": EnemyDatabase.ENEMY.SKELETON_ARCHER
}


func _process_spawn_command(level_event: LevelEvent, values: PackedStringArray, line_index: int) -> void:
	assert(values.size() > 1, "Invalid enemy spawn command, not enough parameters in LevelScript line %d" % line_index)
	var spawn_command := SpawnEnemyCommand.new()
	
	var enemy := values[0]
	assert(enemy in _enemies, "Invalid enemy in LevelScript line %d" % line_index)
	spawn_command.enemy = _enemies[enemy]
	
	assert(values[1].is_valid_int(), "Invalid amount parameter in enemy spawn command in LevelScript line %d" % line_index)
	var amount := values[1].to_int()
	spawn_command.amount = amount
	
	if values.size() > 2:
		assert(values[2].is_valid_int(), "Invalid enemy level parameter in enemy spawn command in LevelScript line %d" % line_index)
		var enemy_level := values[2].to_int()
		spawn_command.enemy_level = enemy_level
	
	level_event.commands.append(spawn_command)


func _process_end_command(level_event: LevelEvent) -> void:
	var end_command := EndLevelCommand.new()
	level_event.commands.append(end_command)


func generate_level_events() -> Array[LevelEvent]:
	var level_events: Dictionary[int, LevelEvent] = {}
	
	for index in level_script.size():
		var line_values := level_script[index].split(",", false)
		assert(line_values.size() >= 2, "Invalid amount of values in LevelScript line %d" % index)
		
		assert(line_values[0].is_valid_int(), "Invalid event time in LevelScript line %d" % index)
		var event_time := line_values[0].to_int()
		if not event_time in level_events:
			level_events[event_time] = LevelEvent.new()
			level_events[event_time].trigger_time = event_time
		
		var command := line_values[1]
		assert(command in _level_commands, "Invalid command in LevelScript line %d" % index)
		
		var parameters := line_values.slice(2)
		match command:
			"spawn":
				_process_spawn_command(level_events[event_time], parameters, index)
			
			"end":
				_process_end_command(level_events[event_time])
	
	return level_events.values()
