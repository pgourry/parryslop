class_name HealthComponent extends Node2D

@export var health_ui: ProgressBar = null
@export var damage_sound: AudioStream = null: set = _set_damage_sound
@export_range(-80.0, 24.0) var damage_volume_db := 0.0
@export var max_health := 100: set = _set_max_health
@export var invincibility_time := 0.0
@export var shows_damage_numbers := true

signal health_changed(value: int)
signal max_health_changed(value: int)
signal was_hurt
signal died

var _animation_component: AnimationComponent = null

var health := max_health: set = _set_health
var invincibility_timer := Timer.new()
var audio_player := AudioStreamPlayer2D.new()


func _ready() -> void:
	await owner.ready
	
	_setup_animation_component()
	_setup_timer()
	_setup_audio()
	_set_max_health(max_health)
	_set_health(health)


func _set_max_health(value: int) -> void:
	max_health = value
	
	if health_ui != null:
		health_ui.max_value = max_health
	
	max_health_changed.emit(max_health)


func _set_health(value: int) -> void:
	health = clampi(value, 0, max_health)
	
	if health <= 0:
		died.emit()
	
	if health_ui != null:
		health_ui.value = health
	
	health_changed.emit(health)


func _set_damage_sound(value: AudioStream) -> void:
	damage_sound = value
	audio_player.stream = damage_sound


func _setup_animation_component() -> void:
	var animation_component: AnimationComponent = Components.get_component(owner, "AnimationComponent")
	if animation_component != null:
		_animation_component = animation_component


func _setup_timer() -> void:
	invincibility_timer.one_shot = true
	
	if _animation_component != null:
		invincibility_timer.timeout.connect(_animation_component.remove_fading_effect)
	
	add_child(invincibility_timer)


func _setup_audio() -> void:
	audio_player.process_mode = Node.PROCESS_MODE_ALWAYS
	audio_player.bus = "SFX"
	audio_player.volume_db = damage_volume_db
	add_child(audio_player)
	
	if damage_sound != null:
		audio_player.stream = damage_sound


func take_damage(amount: int, react: bool = true) -> void:
	if amount <= 0 or not invincibility_timer.is_stopped():
		return
	
	if invincibility_time > 0.0:
		invincibility_timer.start(invincibility_time)
		if _animation_component != null:
			_animation_component.add_fading_effect()
	
	if shows_damage_numbers:
		var damage_indicator: DamageIndicator = preload("uid://2i0x1nj6lcx8").instantiate()
		owner.add_child(damage_indicator)
		damage_indicator.display(amount)
	
	if react and damage_sound != null:
		audio_player.play()
	
	health -= amount
	
	if health > 0 and react:
		was_hurt.emit()
