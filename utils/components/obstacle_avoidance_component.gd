class_name ObstacleAvoidanceComponent extends Node2D

@export var velocity_component: VelocityComponent
@export var target: Node2D
@export var avoidance_range := 50.0
@export_range(0, 180, 0.1, "radians") var avoidance_cone_angle := PI / 2.0
@export var avoidance_strength := 2000.0
@export var avoid_player := false
@export var avoid_enemies := true
@export var avoid_walls := true

var _avoidance_raycast_left := RayCast2D.new()
var _avoidance_raycast_right := RayCast2D.new()


func _ready() -> void:
	assert(velocity_component != null, "Avoidance Component needs a Velocity Component")
	_setup_raycasts()


func _setup_raycasts() -> void:
	_avoidance_raycast_left.target_position = Vector2(avoidance_range, 0.0)
	_avoidance_raycast_left.rotation = avoidance_cone_angle / 2.0
	_avoidance_raycast_left.set_collision_mask_value(GameManager.PLAYER_PHYSICS_LAYER, avoid_player)
	_avoidance_raycast_left.set_collision_mask_value(GameManager.MOBS_PHYSICS_LAYER, avoid_enemies)
	_avoidance_raycast_left.set_collision_mask_value(GameManager.WALLS_PHYSICS_LAYER, avoid_walls)
	
	_avoidance_raycast_right.target_position = Vector2(avoidance_range, 0.0)
	_avoidance_raycast_right.rotation = -avoidance_cone_angle / 2.0
	_avoidance_raycast_right.set_collision_mask_value(GameManager.PLAYER_PHYSICS_LAYER, avoid_player)
	_avoidance_raycast_right.set_collision_mask_value(GameManager.MOBS_PHYSICS_LAYER, avoid_enemies)
	_avoidance_raycast_right.set_collision_mask_value(GameManager.WALLS_PHYSICS_LAYER, avoid_walls)
	
	add_child(_avoidance_raycast_left)
	add_child(_avoidance_raycast_right)


func _calculate_avoidance_force(raycast: RayCast2D) -> Vector2:
	var avoidance_force := Vector2.ZERO
	
	if raycast.is_colliding():
		var collision_position := raycast.get_collision_point()
		var direction_away_from_obstacle := collision_position.direction_to(raycast.global_position)
		var ray_length := raycast.target_position.length()
		var intensity := 1.0 - exp(-collision_position.distance_to(raycast.global_position) / ray_length)
		var force := direction_away_from_obstacle * avoidance_strength * intensity
		avoidance_force = force
	
	return avoidance_force


func _get_total_avoidance_force() -> Vector2:
	var direction := velocity_component.velocity
	if target != null:
		direction = global_position.direction_to(target.global_position)
	
	_avoidance_raycast_left.rotation = direction.angle() - avoidance_cone_angle / 2.0
	_avoidance_raycast_right.rotation = direction.angle() + avoidance_cone_angle / 2.0
	_avoidance_raycast_left.force_raycast_update()
	_avoidance_raycast_right.force_raycast_update()
	
	return _calculate_avoidance_force(_avoidance_raycast_left) + _calculate_avoidance_force(_avoidance_raycast_right)


func add_avoidance(delta: float) -> void:
	velocity_component.add_velocity_restricted(_get_total_avoidance_force() * delta)
