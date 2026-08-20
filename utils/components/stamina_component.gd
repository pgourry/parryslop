class_name StaminaComponent extends Node

@export var stamina_ui: ProgressBar = null
@export var max_stamina := 100.0: set = _set_max_stamina
@export var stamina_regen_per_second := 20
@export var stamina_regen_cooldown := 0.5: set = _set_stamina_regen_cooldown

signal stamina_changed(value: float)
signal max_stamina_changed(value: float)
signal depleted

var stamina := max_stamina: set = _set_stamina
var regen_cooldown_timer := Timer.new()


func _ready() -> void:
	regen_cooldown_timer.one_shot = true
	regen_cooldown_timer.wait_time = stamina_regen_cooldown
	add_child(regen_cooldown_timer)
	
	_set_max_stamina(max_stamina)
	_set_stamina(stamina)


func _set_max_stamina(value: float) -> void:
	max_stamina = value
	
	if stamina_ui != null:
		stamina_ui.max_value = max_stamina
	
	max_stamina_changed.emit(max_stamina)


func _set_stamina(value: float) -> void:
	stamina = clampf(value, 0.0, max_stamina)
	
	if stamina_ui != null:
		stamina_ui.value = stamina
		if stamina >= max_stamina:
			stamina_ui.visible = false
		else:
			stamina_ui.visible = true
	
	if stamina <= 0:
		regen_cooldown_timer.start()
	
	stamina_changed.emit(stamina)


func _set_stamina_regen_cooldown(value: float) -> void:
	stamina_regen_cooldown = value
	regen_cooldown_timer.wait_time = stamina_regen_cooldown


func process_stamina_regen(delta: float) -> void:
	if regen_cooldown_timer.is_stopped():
		stamina += stamina_regen_per_second * delta


func take_damage(amount: float) -> void:
	if amount <= 0.0:
		return
	
	stamina -= amount
	
	if stamina <= 0.0:
		depleted.emit()
