class_name Projectile extends Area2D

@export var player_damage := 10
@export var stamina_damage := 20
@export var enemy_damage := 40
@export var push_strength := 0.0
@export var speed := 300.0
@export var deflected_damage := 40
@export var deflected_speed_boost := 200.0
@export var max_range := 1000.0
@export var hurts_player := true: set = _set_hurts_player
@export var hurts_enemy := false: set = _set_hurts_enemy
@export var flying := true

var _traveled_distance := 0.0

var projectile_owner: Node2D = null

func _ready() -> void:
	_set_hurts_player(hurts_player)
	_set_hurts_enemy(hurts_enemy)
	
	body_entered.connect(collide)


func _physics_process(delta: float) -> void:
	var distance = speed * delta
	position += transform.x * distance
	_traveled_distance += distance
	
	if _traveled_distance >= max_range:
		destroy()


func _set_hurts_player(value: bool) -> void:
	hurts_player = value
	set_collision_mask_value(GameManager.PLAYER_PHYSICS_LAYER, hurts_player)


func _set_hurts_enemy(value: bool) -> void:
	hurts_enemy = value
	set_collision_mask_value(GameManager.MOBS_PHYSICS_LAYER, hurts_enemy)


func deflect(deflecter: Node2D, hurt_player: bool, hurt_enemy: bool) -> void:
	hurts_player = hurt_player
	hurts_enemy = hurt_enemy
	speed += deflected_speed_boost
	_traveled_distance = 0.0
	modulate = Color("red")
	
	if projectile_owner != null:
		look_at(projectile_owner.global_position)
	else:
		rotation += PI
	
	projectile_owner = deflecter


func collide(body: Node2D) -> void:
	if body is Player:
		body.handle_hit(self, player_damage, stamina_damage, push_strength)
	elif body is TileMap:
		destroy()
	else:
		var enemy_health_component: HealthComponent = Components.get_component(body, "HealthComponent")
		if enemy_health_component != null:
			enemy_health_component.take_damage(enemy_damage, true)
		destroy()


func destroy() -> void:
	queue_free()
