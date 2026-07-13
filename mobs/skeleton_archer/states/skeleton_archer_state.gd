class_name SkeletonArcherState extends State

const IDLE = "Idle"
const FOLLOWING = "Following"
const SHOOTARROW = "ShootArrow"
const HURT = "Hurt"
const DEAD = "Dead"

var skeleton_archer: SkeletonArcher


func _ready() -> void:
	await owner.ready
	skeleton_archer = owner as SkeletonArcher
	assert(skeleton_archer != null, "The SkeletonArcherState state type must be used only in the Skeleton Archer scene. It needs the owner to be a SkeletonArcher node.")
