class_name PlayerState extends State

const READY = "Ready"
const BLOCKING = "Blocking"
const RIPOSTE = "Riposte"
const DEAD = "Dead"

var player: Player


func _ready() -> void:
	await owner.ready
	player = owner as Player
	assert(player != null, "The PlayerState state type must be used only in the Player scene. It needs the owner to be an Player node.")


func handle_hit(_attacker: Node2D, _health_damage: int = 0, _stamina_damage: float = 0.0, _push_strength: float = 0.0) -> void:
	pass
