class_name FearStatusEffect extends StatusEffect


func _physics_process(delta: float) -> void:
	super(delta)
	
	if is_queued_for_deletion():
		return
	
	
