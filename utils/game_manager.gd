extends Node

const PLAYER_PHYSICS_LAYER := 1
const MOBS_PHYSICS_LAYER := 2
const WALLS_PHYSICS_LAYER := 3
const PICKUPS_PHYSICS_LAYER := 4

var hitstop_active := false


func create_hitstop(duration: float, strength: float) -> void:
	if not hitstop_active:
		get_tree().create_timer(duration, false, false, true).timeout.connect(func() -> void:
			Engine.time_scale = 1.0
			hitstop_active = false
		)
		Engine.time_scale = 1.0 / strength
		hitstop_active = true
