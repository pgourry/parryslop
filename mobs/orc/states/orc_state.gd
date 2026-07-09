class_name OrcState extends State

const IDLE = "Idle"
const FOLLOWING = "Following"
const DASHATTACK = "DashAttack"
const HURT = "Hurt"
const DEAD = "Dead"

var orc: Orc


func _ready() -> void:
	await owner.ready
	orc = owner as Orc
	assert(orc != null, "The OrcState state type must be used only in the orc scene. It needs the owner to be an Orc node.")
